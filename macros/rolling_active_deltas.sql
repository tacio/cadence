{#-
  Exact rolling distinct-user counts without a row explosion (used by mart_kpi_daily).

  An active day "switches a user on" for the next `days` days. If the same user is active again
  before those days end, the next active day takes over. So each user-day contributes +1 on its date
  and -1 on min(date + days, next active date). A running sum of those deltas over the calendar is
  exactly the number of distinct users active in the trailing `days` days.

  `relation` must have one row per user per active day with `activity_date` and `next_active_date`
  (the user's next active day in the same relation, null if none). Emits (metric_date, metric, delta).
-#}
{% macro rolling_active_deltas(relation, days, metric) %}
  select activity_date as metric_date, '{{ metric }}' as metric, 1 as delta
  from {{ relation }}

  union all

  select
    least(date_add(activity_date, interval {{ days }} day), coalesce(next_active_date, date '9999-12-31')),
    '{{ metric }}',
    -1
  from {{ relation }}
{% endmacro %}
