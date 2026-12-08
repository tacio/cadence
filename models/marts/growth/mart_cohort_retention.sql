-- Grain: one row per cohort month per months-since-first-activity.
-- A cohort is every user whose first active month (since the window start) is that month.
-- retention_rate = share of the cohort active N months later. Month 0 is always 100%.
-- The warm-up month is not a cohort: its "first month" mixes truly new and long-time users.
with

first_month as (
  select user_id, min(activity_month) as cohort_month
  from {{ ref('int_user_activity_monthly') }}
  group by user_id
),

cohort_activity as (
  select
    first_month.cohort_month,
    date_diff(activity.activity_month, first_month.cohort_month, month) as months_since_first,
    count(*) as active_users
  from {{ ref('int_user_activity_monthly') }} as activity
  join first_month using (user_id)
  where first_month.cohort_month > date_trunc(date '{{ var("window_start") }}', month)
  group by cohort_month, months_since_first
)

select
  cohort_month,
  months_since_first,
  active_users,
  first_value(active_users) over by_cohort as cohort_size,
  safe_divide(active_users, first_value(active_users) over by_cohort) as retention_rate
from cohort_activity
window by_cohort as (partition by cohort_month order by months_since_first)
