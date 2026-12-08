-- Business rule: on every day, the L28 histogram adds up to the rolling 28-day MAU.
-- Two different algorithms (per-bucket moves vs per-user switches) must agree to the user.
select hist.metric_date, hist.users_in_histogram, kpi.mau
from (
  select metric_date, sum(users) as users_in_histogram
  from {{ ref('mart_l28_histogram') }}
  group by metric_date
) as hist
join {{ ref('mart_kpi_daily') }} as kpi using (metric_date)
where hist.users_in_histogram != kpi.mau
