-- 02_daily_metrics.sql
-- Grain: one row per UTC day.
-- DAU = distinct users active that day.
-- WAU = distinct users active in the 7 days ending that day (rolling).
-- MAU = distinct users active in the 28 days ending that day (rolling).
-- Stickiness = DAU / MAU.
--
-- How the rolling distinct counts stay cheap and exact:
-- an active day "switches a user on" for the next N days. If the same user is active again
-- before those N days end, the next active day takes over. So each user-day row contributes
-- +1 on its date and -1 on min(date + N, next active date). A running sum of those deltas
-- over the calendar is exactly the number of distinct users active in the trailing N days,
-- without expanding every row into N rows.
create or replace table cadence.daily_metrics
options (description = 'Daily DAU, rolling WAU (7d) and MAU (28d), stickiness. Windows that reach before the first loaded day are null.')
as
with

bounds as (
  select min(activity_date) as first_day, max(activity_date) as last_day
  from cadence.user_day
),

user_days as (
  select
    actor_id,
    activity_date,
    lead(activity_date) over (partition by actor_id order by activity_date) as next_active_date
  from cadence.user_day
),

deltas as (
  select activity_date as metric_date, 1 as wau_delta, 1 as mau_delta from user_days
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
  from cadence.user_day
  group by activity_date
)

select
  dau.metric_date,
  dau.dau,
  -- a rolling window is only complete once it no longer reaches before the first loaded day
  if(dau.metric_date >= date_add(bounds.first_day, interval 6 day), rolling.wau, null) as wau,
  if(dau.metric_date >= date_add(bounds.first_day, interval 27 day), rolling.mau, null) as mau,
  if(dau.metric_date >= date_add(bounds.first_day, interval 27 day), safe_divide(dau.dau, rolling.mau), null) as stickiness
from dau
join rolling using (metric_date)
cross join bounds
order by metric_date;
