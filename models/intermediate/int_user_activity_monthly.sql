-- Grain: one row per human user per calendar month with at least one active day.
-- A reusable building block: lifecycle, monthly active users and cohorts all start from it,
-- so the user-day table is read once here instead of once per mart.
{{
  config(
    partition_by={'field': 'activity_month', 'data_type': 'date', 'granularity': 'month'},
    cluster_by=['user_id']
  )
}}

select
  user_id,
  date_trunc(activity_date, month) as activity_month,
  count(*) as active_days,
  countif(is_contributor_day) as contributor_days,
  sum(event_count) as event_count,
  sum(contributor_event_count) as contributor_event_count
from {{ ref('int_human_activity_daily') }}
group by user_id, activity_month
