-- One-off v1 exit check: the dbt marts must equal the v0 tables row for row.
-- Compile with `dbt compile --select reconcile_v0 --target prod` and run the SQL in target/compiled.
-- Each block is a symmetric difference (rows in one table but not the other); every count must be 0.
-- Floats are rounded to 9 decimals because averages can differ in the last bits with summation order.
{% set v0 = target.project ~ '.cadence' %}

with

v0_daily as (
  select metric_date, dau, wau, mau, round(stickiness, 9) as stickiness
  from `{{ v0 }}.daily_metrics`
),
v1_daily as (
  select metric_date, dau, wau, mau, round(stickiness, 9) as stickiness
  from {{ ref('mart_kpi_daily') }}
),

v0_lifecycle as (
  select month, lifecycle_state, users from `{{ v0 }}.monthly_lifecycle`
),
v1_lifecycle as (
  select month, lifecycle_state, users from {{ ref('mart_lifecycle_monthly') }}
),

v0_kpi as (
  select
    month, monthly_active_users, avg_dau, mau_28d_month_end, round(avg_stickiness, 9) as avg_stickiness,
    new_users, retained_users, resurrected_users, churned_users, round(quick_ratio, 9) as quick_ratio
  from `{{ v0 }}.kpi_monthly`
),
v1_kpi as (
  select
    month, monthly_active_users, avg_dau, mau_28d_month_end, round(avg_stickiness, 9) as avg_stickiness,
    new_users, retained_users, resurrected_users, churned_users, round(quick_ratio, 9) as quick_ratio
  from {{ ref('mart_kpi_monthly') }}
)

select 'daily: v0 not in v1' as check_name, count(*) as mismatched_rows
from (select * from v0_daily except distinct select * from v1_daily)
union all
select 'daily: v1 not in v0', count(*) from (select * from v1_daily except distinct select * from v0_daily)
union all
select 'lifecycle: v0 not in v1', count(*) from (select * from v0_lifecycle except distinct select * from v1_lifecycle)
union all
select 'lifecycle: v1 not in v0', count(*) from (select * from v1_lifecycle except distinct select * from v0_lifecycle)
union all
select 'kpi: v0 not in v1', count(*) from (select * from v0_kpi except distinct select * from v1_kpi)
union all
select 'kpi: v1 not in v0', count(*) from (select * from v1_kpi except distinct select * from v0_kpi)
union all
select 'row counts (v0 total - v1 total)',
  (select count(*) from v0_daily) + (select count(*) from v0_lifecycle) + (select count(*) from v0_kpi)
  - (select count(*) from v1_daily) - (select count(*) from v1_lifecycle) - (select count(*) from v1_kpi)
