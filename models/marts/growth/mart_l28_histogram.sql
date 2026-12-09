-- Grain: one row per UTC day per L28 bucket (1 to 28). Human users only.
-- L28 = on how many of the last 28 days (ending that day) a user was active. The histogram shows how
-- deep the engagement of the MAU is: a "smile" (many 1s and many 28s) means a loyal core plus tourists.
-- Summed over the 28 buckets, users equals MAU for that day (tested in assert_l28_sums_to_mau).
--
-- Same trick as the rolling MAU, one level deeper. A user's L28 changes only on the day an active day
-- enters their window (+1) or leaves it 28 days later (-1). At each such change point we know the user's
-- level before and after, so the user moves from bucket `before` (-1) to bucket `after` (+1).
-- A running sum of those moves per bucket gives every day's histogram, without materialising
-- users x 28 days (~4.6B rows) the direct way would need.
with

user_days as (
  select user_id, activity_date
  from {{ ref('int_human_activity_daily') }}
),

level_changes as (
  select user_id, activity_date as change_date, 1 as delta from user_days
  union all
  select user_id, date_add(activity_date, interval 28 day), -1 from user_days
),

net_changes as (
  -- several changes can land on one day for the same user (one day in, one day out): net them
  select user_id, change_date, sum(delta) as net_delta
  from level_changes
  where change_date <= '{{ var("window_end") }}'
  group by user_id, change_date
),

levels as (
  select
    change_date,
    sum(net_delta) over by_user as l28_after,
    sum(net_delta) over by_user - net_delta as l28_before
  from net_changes
  where net_delta != 0
  window by_user as (partition by user_id order by change_date)
),

bucket_moves as (
  select change_date as metric_date, l28_after as l28_days, 1 as delta from levels where l28_after > 0
  union all
  select change_date, l28_before, -1 from levels where l28_before > 0
),

daily_moves as (
  select metric_date, l28_days, sum(delta) as delta
  from bucket_moves
  group by metric_date, l28_days
),

grid as (
  select calendar.date_day as metric_date, calendar.is_month_end, l28_days
  from {{ ref('dim_date') }} as calendar
  cross join unnest(generate_array(1, 28)) as l28_days
),

histogram as (
  select
    grid.metric_date,
    grid.is_month_end,
    grid.l28_days,
    sum(coalesce(daily_moves.delta, 0)) over (partition by grid.l28_days order by grid.metric_date) as users
  from grid
  left join daily_moves using (metric_date, l28_days)
)

select
  metric_date,
  is_month_end,
  l28_days,
  users,
  safe_divide(users, sum(users) over (partition by metric_date)) as share_of_mau
from histogram
-- the first 27 days have an incomplete 28-day window
where metric_date >= date_add(date '{{ var("window_start") }}', interval 27 day)
