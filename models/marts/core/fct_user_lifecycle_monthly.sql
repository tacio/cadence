-- Grain: one row per user per month, including the month a user churns in.
-- For each month M, every human user who was active in M or in M-1 has exactly one state:
--   new         active in M, and M is the month of their first public event ever (dim_users.first_active_month)
--   retained    active in M and in M-1
--   resurrected active in M, not in M-1, first seen before M (in the window or in the all-years history)
--   churned     active in M-1, not in M
-- Storing churn as its own row means every mart on top is a plain group by.
-- Since v2, "new" uses the all-years first_seen_date, so a 2014 account returning in March is resurrected, not new.
{{
  config(
    partition_by={'field': 'month', 'data_type': 'date', 'granularity': 'month'},
    cluster_by=['lifecycle_state', 'user_id']
  )
}}

with

sequenced as (
  select
    activity.user_id,
    activity.activity_month,
    users.first_active_month,
    lag(activity.activity_month) over by_user as prev_active_month,
    lead(activity.activity_month) over by_user as next_active_month
  from {{ ref('int_user_activity_monthly') }} as activity
  join {{ ref('dim_users') }} as users using (user_id)
  window by_user as (partition by activity.user_id order by activity.activity_month)
),

active_states as (
  select
    user_id,
    activity_month as month,
    case
      when prev_active_month = date_sub(activity_month, interval 1 month) then 'retained'
      when first_active_month = activity_month then 'new'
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
