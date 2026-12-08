-- 03_monthly_lifecycle.sql
-- Grain: one row per calendar month per lifecycle state.
-- For each month M, every user is in exactly one state:
--   new         active in M, never seen before M (within the loaded history)
--   retained    active in M and in M-1
--   resurrected active in M, not in M-1, but seen before
--   churned     active in M-1, not in M (stored as a negative number for the stacked bar)
-- Identity checked in sql/checks.sql:
--   active(M) = active(M-1) + new + resurrected - churned
--
-- The first loaded month (March) is a warm-up: everyone looks "new" there, so it is excluded.
-- "New" still means "new since March 2026"; v2 fixes that with a full-history first_seen_date.
create or replace table cadence.monthly_lifecycle
options (description = 'Monthly user lifecycle: new, retained, resurrected, churned (negative). Warm-up month excluded.')
as
with

user_month as (
  select distinct actor_id, date_trunc(activity_date, month) as activity_month
  from cadence.user_day
),

bounds as (
  select min(activity_month) as first_month, max(activity_month) as last_month
  from user_month
),

sequenced as (
  select
    actor_id,
    activity_month,
    lag(activity_month) over by_user as prev_active_month,
    lead(activity_month) over by_user as next_active_month
  from user_month
  window by_user as (partition by actor_id order by activity_month)
),

states as (
  select
    activity_month as month,
    case
      when prev_active_month is null then 'new'
      when prev_active_month = date_sub(activity_month, interval 1 month) then 'retained'
      else 'resurrected'
    end as lifecycle_state,
    actor_id
  from sequenced

  union all

  -- a churn row lands in the month after an active month that is not followed by activity
  select
    date_add(activity_month, interval 1 month) as month,
    'churned' as lifecycle_state,
    actor_id
  from sequenced
  where next_active_month is null
     or next_active_month > date_add(activity_month, interval 1 month)
)

select
  states.month,
  states.lifecycle_state,
  count(*) * if(states.lifecycle_state = 'churned', -1, 1) as users
from states
cross join bounds
where states.month > bounds.first_month   -- hide the warm-up month
  and states.month <= bounds.last_month   -- drop churn rows that fall after the loaded window
group by states.month, states.lifecycle_state
order by states.month, states.lifecycle_state;
