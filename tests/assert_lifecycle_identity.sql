-- Business rule: active(M) = active(M-1) + new + resurrected - churned, for every visible month.
-- A singular test passes when it returns zero rows.
with

active as (
  select activity_month as month, count(*) as users
  from {{ ref('int_user_activity_monthly') }}
  group by month
)

select
  kpi.month,
  active_now.users as active_now,
  active_prev.users as active_prev,
  kpi.new_users,
  kpi.resurrected_users,
  kpi.churned_users
from {{ ref('mart_kpi_monthly') }} as kpi
join active as active_now on active_now.month = kpi.month
join active as active_prev on active_prev.month = date_sub(kpi.month, interval 1 month)
where active_now.users != active_prev.users + kpi.new_users + kpi.resurrected_users - kpi.churned_users
