-- checks.sql: the one check dbt cannot own, because it reads GH Archive directly.
-- All other checks (lifecycle identity, DAU <= WAU <= MAU, L28 = MAU, keys) are dbt tests: run `dbt build`.
--
-- Hand check on two days, counted straight from GH Archive (dry run first: ~0.3 GiB).
-- For each day, the three `accounts` numbers must match: GH Archive's distinct actors, base_user_day's
-- rows (the incremental load lost or duplicated nobody), and dim-joined accounts (nobody fell out of dim_users).
select 'gharchive' as src, date(created_at) as d, count(distinct actor.id) as accounts
from `githubarchive.day.20*`
where _TABLE_SUFFIX in ('260415', '260617')
  and date(created_at) in ('2026-04-15', '2026-06-17')
group by d
union all
select 'base_user_day', activity_date, count(*)
from cadence.base_user_day
where activity_date in ('2026-04-15', '2026-06-17')
group by activity_date
union all
select 'int_user_activity_daily x dim_users', activity.activity_date, count(*)
from cadence.int_user_activity_daily as activity
join cadence.dim_users as users using (user_id)
where activity.activity_date in ('2026-04-15', '2026-06-17')
group by activity.activity_date
order by d, src;
