-- Grain: one row per calendar day in the loaded window (vars window_start to window_end).
-- A date spine: every day exists here even if no data arrived, so gaps show up instead of vanishing.
with

days as (
  select date_day
  from unnest(generate_date_array(
    date '{{ var("window_start") }}',
    date '{{ var("window_end") }}'
  )) as date_day
)

select
  date_day,
  date_trunc(date_day, isoweek) as week_start,
  date_trunc(date_day, month) as month_start,
  format_date('%A', date_day) as day_name,
  extract(dayofweek from date_day) in (1, 7) as is_weekend,
  date_day = last_day(date_day, month) as is_month_end,
  date_trunc(date_day, month) = date_trunc(date '{{ var("window_start") }}', month) as is_warm_up_month
from days
