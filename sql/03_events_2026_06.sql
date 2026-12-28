-- 03_events_2026_06.sql: one month of raw events, slim, for the bot-behaviour pilot (docs/bot-features).
-- Grain: one row per public GitHub event in June 2026 (UTC).
-- Source: GH Archive day tables 2026-06-01 to 2026-06-30. Four columns, never payload.
-- Hand-run, once, after a dry run (cost in docs/cost-log.md). Lives in cadence_dev and expires after 7 days,
-- so new features can be tried without reading GH Archive again.
create or replace table cadence_dev.events_2026_06
cluster by actor_id
options (
  expiration_timestamp = timestamp_add(current_timestamp(), interval 7 day),
  description = 'One row per public GitHub event in June 2026: type, account, repo, time. Temporary, for the bot-behaviour pilot.'
)
as
select
  type as event_type,
  actor.id as actor_id,
  repo.id as repo_id,
  created_at
from `githubarchive.day.2026*`
where _TABLE_SUFFIX between '0601' and '0630'
  and actor.id is not null;
