-- 05_stars_2026_06.sql: who starred what in June 2026, for the paid-star half of the bot-behaviour pilot.
-- Grain: one row per account and starred repo (first star in the month).
-- Reads cadence_dev.events_2026_06 and cadence.dim_users, never GH Archive.
-- GH Archive records the star, never the unstar, and keeps stars of accounts deleted later.
with

stars as (
  select actor_id, repo_id, min(created_at) as starred_at
  from cadence_dev.events_2026_06
  where event_type = 'WatchEvent'
  group by actor_id, repo_id
),

accounts as (
  select
    actor_id,
    count(*) as events,
    countif(event_type = 'WatchEvent') as star_events,
    countif(event_type = 'ForkEvent') as fork_events,
    count(distinct date(created_at)) as active_days
  from cadence_dev.events_2026_06
  group by actor_id
)

select
  stars.actor_id,
  stars.repo_id,
  stars.starred_at,
  accounts.events,
  accounts.star_events,
  accounts.fork_events,
  accounts.active_days,
  users.first_seen_date,
  users.is_likely_bot
from stars
inner join accounts using (actor_id)
left join cadence.dim_users as users on users.user_id = stars.actor_id;
