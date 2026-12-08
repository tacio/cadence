-- Grain: one row per user per month, including the month a user churns in.
-- For each month M, every user who was active in M or in M-1 has exactly one state:
--   new         active in M, never seen before M (within the loaded history)
--   retained    active in M and in M-1
--   resurrected active in M, not in M-1, but seen before
--   churned     active in M-1, not in M
-- Storing churn as its own row means every mart on top is a plain group by.
-- "New" means "new since the window start"; v2 replaces that with a full-history first_seen_date.
{{
  config(
    partition_by={'field': 'month', 'data_type': 'date', 'granularity': 'month'},
    cluster_by=['lifecycle_state', 'user_id']
  )
}}

with

sequenced as (
  select
    user_id,
    activity_month,
    lag(activity_month) over by_user as prev_active_month,
    lead(activity_month) over by_user as next_active_month
  from {{ ref('int_user_activity_monthly') }}
  window by_user as (partition by user_id order by activity_month)
),

active_states as (
  select
    user_id,
    activity_month as month,
    case
      when prev_active_month is null then 'new'
      when prev_active_month = date_sub(activity_month, interval 1 month) then 'retained'
      else 'resurrected'
    end as lifecycle_state,
    prev_active_month
  from sequenced
),

churn_states as (
  -- a churn row lands in the month after an active month that is not followed by activity
  select
    user_id,
    date_add(activity_month, interval 1 month) as month,
    'churned' as lifecycle_state,
    activity_month as prev_active_month
  from sequenced
  where next_active_month is null
     or next_active_month > date_add(activity_month, interval 1 month)
),

all_states as (
  select user_id, month, lifecycle_state, prev_active_month from active_states
  union all
  select user_id, month, lifecycle_state, prev_active_month from churn_states
)

select
  user_id,
  month,
  lifecycle_state,
  lifecycle_state != 'churned' as is_active,
  prev_active_month,
  month = date_trunc(date '{{ var("window_start") }}', month) as is_warm_up_month
from all_states
-- churn rows after the last loaded month are not knowable yet
where month <= date_trunc(date '{{ var("window_end") }}', month)
