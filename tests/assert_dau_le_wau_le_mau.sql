-- Business rule: on every day where they are defined, DAU <= WAU <= MAU.
select metric_date, dau, wau, mau
from {{ ref('mart_kpi_daily') }}
where (wau is not null and dau > wau)
   or (mau is not null and wau > mau)
