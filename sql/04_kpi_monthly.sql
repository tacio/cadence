-- 04_kpi_monthly.sql
-- Grain: one row per calendar month. Feeds the dashboard KPI tiles and month-over-month change.
create or replace table cadence.kpi_monthly
options (description = 'Monthly KPI summary for dashboard tiles. Warm-up month excluded.')
as
with

calendar_active as (
  select date_trunc(activity_date, month) as month, count(distinct actor_id) as monthly_active_users
  from cadence.user_day
  group by month
),

daily as (
  select
    date_trunc(metric_date, month) as month,
    avg(dau) as avg_dau,
    avg(stickiness) as avg_stickiness,
    array_agg(mau order by metric_date desc limit 1)[offset(0)] as mau_28d_month_end
  from cadence.daily_metrics
  group by month
),

lifecycle as (
  select
    month,
    sum(if(lifecycle_state = 'new', users, 0)) as new_users,
    sum(if(lifecycle_state = 'retained', users, 0)) as retained_users,
    sum(if(lifecycle_state = 'resurrected', users, 0)) as resurrected_users,
    -sum(if(lifecycle_state = 'churned', users, 0)) as churned_users
  from cadence.monthly_lifecycle
  group by month
)

select
  lifecycle.month,
  calendar_active.monthly_active_users,
  round(daily.avg_dau) as avg_dau,
  daily.mau_28d_month_end,
  daily.avg_stickiness,
  lifecycle.new_users,
  lifecycle.retained_users,
  lifecycle.resurrected_users,
  lifecycle.churned_users,
  safe_divide(lifecycle.new_users + lifecycle.resurrected_users, lifecycle.churned_users) as quick_ratio
from lifecycle
join calendar_active using (month)
join daily using (month)
order by month;
