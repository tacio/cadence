-- Grain: one row per UTC day of the loaded window. Human users only (bots removed in dim_users).
-- DAU = distinct users active that day.
-- WAU = distinct users active in the 7 days ending that day (rolling).
-- MAU = distinct users active in the 28 days ending that day (rolling).
-- Stickiness = DAU / MAU.
-- Contributor DAU / MAU count only days with a contributor action (push, PR, review, issue, comment ...),
-- so "MAU vs contributor MAU" separates reach from depth.
--
-- Rolling counts use the +1/-1 running-sum method from v0 (see macros/rolling_active_deltas.sql):
-- exact, and linear in the number of user-days.
{%- set metrics = [
  {'name': 'wau', 'days': 7, 'source': 'all_days'},
  {'name': 'mau', 'days': 28, 'source': 'all_days'},
  {'name': 'contributor_mau', 'days': 28, 'source': 'contributor_days'},
] %}

with

calendar as (
  select date_day as metric_date
  from {{ ref('dim_date') }}
),

all_days as (
  select
    user_id,
    activity_date,
    lead(activity_date) over (partition by user_id order by activity_date) as next_active_date
  from {{ ref('int_human_activity_daily') }}
),

contributor_days as (
  select
    user_id,
    activity_date,
    lead(activity_date) over (partition by user_id order by activity_date) as next_active_date
  from {{ ref('int_human_activity_daily') }}
  where is_contributor_day
),

deltas as (
  {%- for metric in metrics %}
  {{ rolling_active_deltas(metric.source, metric.days, metric.name) }}
  {{ 'union all' if not loop.last }}
  {%- endfor %}
),

rolling as (
  select
    metric_date
    {%- for metric in metrics %},
    sum(sum(if(metric = '{{ metric.name }}', delta, 0))) over (order by metric_date) as {{ metric.name }}
    {%- endfor %}
  from deltas
  group by metric_date
),

daily as (
  select
    activity_date as metric_date,
    count(*) as dau,
    countif(is_contributor_day) as contributor_dau
  from {{ ref('int_human_activity_daily') }}
  group by activity_date
)

select
  calendar.metric_date,
  daily.dau,
  daily.contributor_dau,
  -- a rolling window is only complete once it no longer reaches before the first loaded day
  {%- for metric in metrics %}
  if(calendar.metric_date >= date_add(date '{{ var("window_start") }}', interval {{ metric.days - 1 }} day), rolling.{{ metric.name }}, null) as {{ metric.name }},
  {%- endfor %}
  if(
    calendar.metric_date >= date_add(date '{{ var("window_start") }}', interval 27 day),
    safe_divide(daily.dau, rolling.mau),
    null
  ) as stickiness
from calendar
left join daily using (metric_date)
left join rolling using (metric_date)
