-- checks.sql: run after the build. Every query should return zero rows,
-- except the DAU hand check, which prints both numbers side by side.

-- 1. Lifecycle identity: active(M) = active(M-1) + new + resurrected - churned
with active as (
  select date_trunc(activity_date, month) as month, count(distinct actor_id) as users
  from cadence.user_day group by month
)
select k.month, a.users as active_now, p.users as active_prev,
       k.new_users, k.resurrected_users, k.churned_users
from cadence.kpi_monthly k
join active a on a.month = k.month
join active p on p.month = date_sub(k.month, interval 1 month)
where a.users != p.users + k.new_users + k.resurrected_users - k.churned_users;

-- 2. DAU <= WAU <= MAU and 0 < stickiness <= 1 on every day where they are defined
select * from cadence.daily_metrics
where (wau is not null and dau > wau)
   or (mau is not null and wau > mau)
   or (stickiness is not null and (stickiness <= 0 or stickiness > 1));

-- 3. Hand check of DAU on two days, counted straight from GH Archive (dry run first: ~0.2 GiB)
select 'raw' as src, date(created_at) as d, count(distinct actor.id) as dau
from `githubarchive.day.2026*`
where _TABLE_SUFFIX in ('0415', '0617') and actor.login not like '%[bot]'
group by d
union all
select 'daily_metrics', metric_date, dau
from cadence.daily_metrics
where metric_date in ('2026-04-15', '2026-06-17')
order by d, src;
