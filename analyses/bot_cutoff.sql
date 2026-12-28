-- One-off analysis: where does human activity end and automation begin?
-- Histograms of events per user, on a log scale, for the visible window (warm-up month skipped).
-- Reads int_user_activity_daily (every account, bots included), never GH Archive.
--
-- Grain: one row per histogram, month, bin, named_bot and over_daily_threshold.
--   histogram   user_month    events per account per calendar month
--               user_day      events per account per active day
--               account_peak  each account's busiest month, once per account (month is null)
--   bin         floor(20 * log10(events)), so 20 bins per power of ten; a bin starts at 10^(bin / 20) events
--   named_bot   flagged by its login or the known_bots seed, so known to be a bot without looking at volume
--
-- Three signals that do not depend on volume, to tell people from machines in each bin:
-- the share of named bots, the share of events on weekends (people rest, 2/7 = 29% means no rest),
-- and the active days per month.
with

activity as (
  select
    activity_date,
    date_trunc(activity_date, month) as month,
    user_id,
    event_count,
    contributor_event_count,
    if(extract(dayofweek from activity_date) in (1, 7), event_count, 0) as weekend_event_count
  from {{ ref('int_user_activity_daily') }}
  where activity_date > last_day(date '{{ var("window_start") }}', month)
    and activity_date <= '{{ var("window_end") }}'
),

accounts as (
  select
    user_id,
    coalesce(bot_reason in ('[bot] login', 'known bot list', 'bot-like login'), false) as named_bot,
    max_daily_event_count > {{ var('bot_daily_event_threshold') }} as over_daily_threshold
  from {{ ref('dim_users') }}
),

user_months as (
  select
    user_id,
    month,
    count(*) as active_days,
    sum(event_count) as event_count,
    sum(contributor_event_count) as contributor_event_count,
    sum(weekend_event_count) as weekend_event_count
  from activity
  group by user_id, month
),

account_peaks as (
  select
    user_id,
    max(event_count) as peak_month_event_count,
    sum(active_days) as active_days,
    sum(event_count) as event_count,
    sum(contributor_event_count) as contributor_event_count,
    sum(weekend_event_count) as weekend_event_count
  from user_months
  group by user_id
),

units as (
  select
    'user_month' as histogram, month, user_id, event_count as binned_count,
    active_days, event_count, contributor_event_count, weekend_event_count
  from user_months

  union all

  select
    'user_day', month, user_id, event_count,
    1, event_count, contributor_event_count, weekend_event_count
  from activity

  union all

  select
    'account_peak', cast(null as date), user_id, peak_month_event_count,
    active_days, event_count, contributor_event_count, weekend_event_count
  from account_peaks
)

select
  units.histogram,
  units.month,
  -- the small constant keeps exact powers of ten (10, 100 ...) from rounding down into the bin below
  cast(floor(20 * log10(units.binned_count) + 1e-9) as int64) as bin,
  accounts.named_bot,
  accounts.over_daily_threshold,
  count(*) as units,
  sum(units.event_count) as events,
  sum(units.contributor_event_count) as contributor_events,
  sum(units.weekend_event_count) as weekend_events,
  sum(units.active_days) as active_days,
  countif(units.active_days >= 28) as units_active_28_days
from units
join accounts using (user_id)
group by histogram, month, bin, named_bot, over_daily_threshold
order by histogram, month, bin, named_bot, over_daily_threshold
