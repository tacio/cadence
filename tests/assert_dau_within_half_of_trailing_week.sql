-- Data quality: DAU stays within +-50% of its trailing 7-day mean.
-- GH Archive has collection gaps (a near-empty day in Oct 2025, a ~97% drop from Aug 2026); this test
-- stops such a day from reaching the dashboard as a fake growth story.
with

trailing as (
  select
    metric_date,
    dau,
    avg(dau) over (order by metric_date rows between 7 preceding and 1 preceding) as trailing_7d_mean,
    count(dau) over (order by metric_date rows between 7 preceding and 1 preceding) as trailing_days
  from {{ ref('mart_kpi_daily') }}
)

select metric_date, dau, trailing_7d_mean
from trailing
where trailing_days = 7
  and abs(dau - trailing_7d_mean) > 0.5 * trailing_7d_mean
