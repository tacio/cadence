-- Business rule: a cohort is 100% active in its own first month.
select cohort_month, retention_rate
from {{ ref('mart_cohort_retention') }}
where months_since_first = 0
  and retention_rate != 1
