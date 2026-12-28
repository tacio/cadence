-- Grain: one row per GitHub account active at least once in the loaded window (bots included, flagged).
-- The user dimension (Kimball): who the user is, as opposed to what they did (the facts).
--
-- first_seen_date is the account's first public event in all of GH Archive (since 2011): the earlier of
-- the one-time history backfill (sql/02_user_first_seen.sql, events before 2025-11-01) and the first
-- active day in the window. It is what makes "new user" mean new to GitHub, not new to our window.
--
-- is_likely_bot: GH Archive has no "is this a human" field, so four rules, strongest first:
--   1. a login ending in [bot] (GitHub Apps)          3. a login that looks like automation (-bot, _bot)
--   2. a login on the known_bots seed list             4. more than var('bot_daily_event_threshold') events in one day
{{ config(cluster_by=['user_id']) }}

with

activity as (
  select
    user_id,
    any_value(login having max activity_date) as latest_login,
    min(activity_date) as first_window_date,
    max(activity_date) as last_seen_date,
    count(*) as active_days,
    sum(event_count) as event_count,
    max(event_count) as max_daily_event_count,
    logical_or(ends_with(login, '[bot]')) as has_bot_suffix
  from {{ ref('int_user_activity_daily') }}
  where activity_date between '{{ var("window_start") }}' and '{{ var("window_end") }}'
  group by user_id
),

known_bots as (
  select lower(login) as login_lower, reason
  from {{ ref('known_bots') }}
),

flagged as (
  select
    activity.*,
    case
      when activity.has_bot_suffix then '[bot] login'
      when known_bots.login_lower is not null then 'known bot list'
      when regexp_contains(lower(activity.latest_login), r'[-_]bot$') then 'bot-like login'
      when activity.max_daily_event_count > {{ var('bot_daily_event_threshold') }}
        then 'over {{ var("bot_daily_event_threshold") }} events in a day'
    end as bot_reason
  from activity
  left join known_bots on known_bots.login_lower = lower(activity.latest_login)
)

select
  flagged.user_id,
  flagged.latest_login,
  least(coalesce(history.first_seen_date, flagged.first_window_date), flagged.first_window_date) as first_seen_date,
  coalesce(history.first_seen_date < date '{{ var("window_start") }}', false) as seen_before_window,
  date_trunc(
    least(coalesce(history.first_seen_date, flagged.first_window_date), flagged.first_window_date), month
  ) as first_active_month,
  flagged.first_window_date,
  flagged.last_seen_date,
  flagged.active_days,
  flagged.event_count,
  flagged.max_daily_event_count,
  flagged.bot_reason is not null as is_likely_bot,
  flagged.bot_reason
from flagged
left join {{ source('cadence', 'user_first_seen') }} as history
  on history.actor_id = flagged.user_id
