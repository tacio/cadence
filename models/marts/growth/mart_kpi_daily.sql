-- Grain: one row per UTC day of the loaded window.
-- DAU = distinct users active that day.
-- WAU = distinct users active in the 7 days ending that day (rolling).
-- MAU = distinct users active in the 28 days ending that day (rolling).
-- Stickiness = DAU / MAU.
--
-- How the rolling distinct counts stay cheap and exact:
-- an active day "switches a user on" for the next N days. If the same user is active again
-- before those N days end, the next active day takes over. So each user-day contributes
-- +1 on its date and -1 on min(date + N, next active date). A running sum of those deltas
-- over the calendar is exactly the number of distinct users active in the trailing N days,
-- without expanding 82M user-days into 2.3B rows.
with

calendar as (
  select date_day as metric_date
  from {{ ref('dim_date') }}
),

user_days as (
  select
    user_id,
    activity_date,
    lead(activity_date) over (partition by user_id order by activity_date) as next_active_date
  from {{ ref('stg_gharchive__user_day') }}
),

deltas as (
  select activity_date as metric_date, 1 as wau_delta, 1 as mau_delta
  from user_days

  union all

  select least(date_add(activity_date, interval 7 day), coalesce(next_active_date, date '9999-12-31')), -1, 0
  from user_days

  union all

  select least(date_add(activity_date, interval 28 day), coalesce(next_active_date, date '9999-12-31')), 0, -1
  from user_days
),

rolling as (
  select
    metric_date,
    sum(sum(wau_delta)) over (order by metric_date) as wau,
    sum(sum(mau_delta)) over (order by metric_date) as mau
  from deltas
  group by metric_date
),

dau as (
  select activity_date as metric_date, count(*) as dau
  from {{ ref('stg_gharchive__user_day') }}
  group by activity_date
)

select
  calendar.metric_date,
  dau.dau,
  -- a rolling window is only complete once it no longer reaches before the first loaded day
  if(calendar.metric_date >= date_add(date '{{ var("window_start") }}', interval 6 day), rolling.wau, null) as wau,
  if(calendar.metric_date >= date_add(date '{{ var("window_start") }}', interval 27 day), rolling.mau, null) as mau,
  if(
    calendar.metric_date >= date_add(date '{{ var("window_start") }}', interval 27 day),
    safe_divide(dau.dau, rolling.mau),
    null
  ) as stickiness
from calendar
left join dau using (metric_date)
left join rolling using (metric_date)
