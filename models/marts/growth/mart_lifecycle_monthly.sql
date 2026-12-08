-- Grain: one row per month per lifecycle state. Feeds the stacked lifecycle bar.
-- Churned is stored as a negative number so it draws below zero. Warm-up month excluded.
select
  month,
  lifecycle_state,
  count(*) * if(lifecycle_state = 'churned', -1, 1) as users
from {{ ref('fct_user_lifecycle_monthly') }}
-- filter on the partition column (not the is_warm_up_month flag) so BigQuery skips the warm-up partition
where month > date_trunc(date '{{ var("window_start") }}', month)
group by month, lifecycle_state
