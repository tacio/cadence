-- checks.sql: the one check dbt cannot own, because it reads GH Archive directly.
-- All other checks (lifecycle identity, DAU <= WAU <= MAU, keys) are dbt tests: run `dbt build`.
--
-- Hand check of DAU on two days, counted straight from GH Archive (dry run first: ~0.2 GiB).
-- Both numbers for each day must match.
select 'raw' as src, date(created_at) as d, count(distinct actor.id) as dau
from `githubarchive.day.2026*`
where _TABLE_SUFFIX in ('0415', '0617') and actor.login not like '%[bot]'
group by d
union all
select 'mart_kpi_daily', metric_date, dau
from cadence.mart_kpi_daily
where metric_date in ('2026-04-15', '2026-06-17')
order by d, src;
