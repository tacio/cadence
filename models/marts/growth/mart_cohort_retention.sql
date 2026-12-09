-- Grain: one row per cohort month per months-since-first-activity.
-- A cohort is every human user whose first public event ever (dim_users.first_active_month) falls in
-- that month: truly new GitHub users, not "first seen in our window".
-- retention_rate = share of the cohort active N months later. Month 0 is always 100%.
-- The warm-up month is not shown, to match the other growth charts.
with

cohort_activity as (
  select
    users.first_active_month as cohort_month,
    date_diff(activity.activity_month, users.first_active_month, month) as months_since_first,
    count(*) as active_users
  from {{ ref('int_user_activity_monthly') }} as activity
  join {{ ref('dim_users') }} as users using (user_id)
  where users.first_active_month > date_trunc(date '{{ var("window_start") }}', month)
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
