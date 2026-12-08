-- Grain: one row per calendar month (warm-up month excluded). Feeds the KPI tiles.
-- Quick ratio = (new + resurrected) / churned: above 1 the user base grows, below 1 it shrinks.
with

monthly_active as (
  select activity_month as month, count(*) as monthly_active_users
  from {{ ref('int_user_activity_monthly') }}
  group by month
),

daily as (
  select
    date_trunc(metric_date, month) as month,
    avg(dau) as avg_dau,
    avg(stickiness) as avg_stickiness,
    array_agg(mau order by metric_date desc limit 1)[offset(0)] as mau_28d_month_end
  from {{ ref('mart_kpi_daily') }}
  group by month
),

lifecycle as (
  select
    month,
    countif(lifecycle_state = 'new') as new_users,
    countif(lifecycle_state = 'retained') as retained_users,
    countif(lifecycle_state = 'resurrected') as resurrected_users,
    countif(lifecycle_state = 'churned') as churned_users
  from {{ ref('fct_user_lifecycle_monthly') }}
  where month > date_trunc(date '{{ var("window_start") }}', month)  -- partition filter, skips the warm-up month
  group by month
)

select
  lifecycle.month,
  monthly_active.monthly_active_users,
  round(daily.avg_dau) as avg_dau,
  daily.mau_28d_month_end,
  daily.avg_stickiness,
  lifecycle.new_users,
  lifecycle.retained_users,
  lifecycle.resurrected_users,
  lifecycle.churned_users,
  safe_divide(lifecycle.new_users + lifecycle.resurrected_users, lifecycle.churned_users) as quick_ratio
from lifecycle
join monthly_active using (month)
join daily using (month)
