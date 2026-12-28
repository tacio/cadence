-- 04_account_features_2026_06.sql: how each account behaves in June 2026, for the bot-behaviour pilot.
-- Grain: one row per account with 10 to 100,000 events in the month.
--   Under 10 events there is no rhythm to measure (the star list in sql/05 covers those accounts); over 100,000
--   volume alone settles it, and sorting such an account's events would strain a single worker.
-- Reads cadence_dev.events_2026_06 and cadence.dim_users, never GH Archive.
--
-- Bot labels (is_likely_bot, bot_reason) travel with the row to check the result. They are not features.
with

accounts as (
  select actor_id
  from cadence_dev.events_2026_06
  group by actor_id
  having count(*) between 10 and 100000
),

events as (
  select
    event.actor_id,
    event.event_type,
    event.repo_id,
    event.created_at,
    timestamp_diff(
      event.created_at,
      lag(event.created_at) over (partition by event.actor_id order by event.created_at),
      second
    ) as gap_seconds
  from cadence_dev.events_2026_06 as event
  inner join accounts using (actor_id)
),

sessions as (
  -- a session ends when the account is silent for 5 hours, the shortest plausible night
  select
    *,
    countif(gap_seconds >= 5 * 3600) over (
      partition by actor_id order by created_at
      rows between unbounded preceding and current row
    ) as session_number
  from events
),

longest_session as (
  select actor_id, max(session_hours) as longest_session_hours
  from (
    select
      actor_id,
      session_number,
      timestamp_diff(max(created_at), min(created_at), second) / 3600 as session_hours
    from sessions
    group by actor_id, session_number
  )
  group by actor_id
),

repo_counts as (
  select actor_id, count(*) as repos, max(events) as top_repo_events
  from (
    select actor_id, repo_id, count(*) as events
    from events
    group by actor_id, repo_id
  )
  group by actor_id
),

behaviour as (
  select
    actor_id,
    count(*) as events,

    -- density
    count(distinct date(created_at)) as active_days,
    count(distinct timestamp_trunc(created_at, hour)) as active_hours,
    count(distinct timestamp_trunc(created_at, minute)) as active_minutes,

    -- timing
    countif(extract(dayofweek from created_at) in (1, 7)) as weekend_events,
    countif(extract(hour from created_at) = 0) as h00,
    countif(extract(hour from created_at) = 1) as h01,
    countif(extract(hour from created_at) = 2) as h02,
    countif(extract(hour from created_at) = 3) as h03,
    countif(extract(hour from created_at) = 4) as h04,
    countif(extract(hour from created_at) = 5) as h05,
    countif(extract(hour from created_at) = 6) as h06,
    countif(extract(hour from created_at) = 7) as h07,
    countif(extract(hour from created_at) = 8) as h08,
    countif(extract(hour from created_at) = 9) as h09,
    countif(extract(hour from created_at) = 10) as h10,
    countif(extract(hour from created_at) = 11) as h11,
    countif(extract(hour from created_at) = 12) as h12,
    countif(extract(hour from created_at) = 13) as h13,
    countif(extract(hour from created_at) = 14) as h14,
    countif(extract(hour from created_at) = 15) as h15,
    countif(extract(hour from created_at) = 16) as h16,
    countif(extract(hour from created_at) = 17) as h17,
    countif(extract(hour from created_at) = 18) as h18,
    countif(extract(hour from created_at) = 19) as h19,
    countif(extract(hour from created_at) = 20) as h20,
    countif(extract(hour from created_at) = 21) as h21,
    countif(extract(hour from created_at) = 22) as h22,
    countif(extract(hour from created_at) = 23) as h23,

    -- regularity: gaps between consecutive events, and how often the same clock minute or gap comes back
    countif(gap_seconds <= 1) as gaps_within_1s,
    countif(gap_seconds >= 60) as gaps_over_1min,
    approx_quantiles(gap_seconds, 4)[offset(1)] as gap_p25,
    approx_quantiles(gap_seconds, 4)[offset(2)] as gap_p50,
    approx_quantiles(gap_seconds, 4)[offset(3)] as gap_p75,
    avg(gap_seconds) as gap_mean,
    stddev(gap_seconds) as gap_stddev,
    approx_top_count(if(gap_seconds >= 60, div(gap_seconds, 10), null), 2) as common_gaps,
    approx_top_count(extract(minute from created_at), 1)[offset(0)].count as top_minute_events,

    -- event mix
    countif(event_type = 'PushEvent') as pushes,
    countif(event_type = 'PullRequestEvent') as pull_requests,
    countif(event_type in ('PullRequestReviewEvent', 'PullRequestReviewCommentEvent')) as reviews,
    countif(event_type = 'IssuesEvent') as issues,
    countif(event_type in ('IssueCommentEvent', 'CommitCommentEvent')) as comments,
    countif(event_type = 'CreateEvent') as creates,
    countif(event_type = 'DeleteEvent') as deletes,
    countif(event_type = 'WatchEvent') as stars,
    countif(event_type = 'ForkEvent') as forks,
    countif(event_type = 'ReleaseEvent') as releases,
    count(distinct event_type) as event_types
  from sessions
  group by actor_id
)

select
  behaviour.* except (common_gaps),
  -- approx_top_count also counts nulls, so take the first bucket that is a real gap
  (select max(gap.count) from unnest(behaviour.common_gaps) as gap where gap.value is not null) as top_gap_events,
  longest_session.longest_session_hours,
  repo_counts.repos,
  repo_counts.top_repo_events,
  users.latest_login,
  users.first_seen_date,
  users.is_likely_bot,
  users.bot_reason
from behaviour
inner join longest_session using (actor_id)
inner join repo_counts using (actor_id)
left join cadence.dim_users as users on users.user_id = behaviour.actor_id;
