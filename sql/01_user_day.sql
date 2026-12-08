-- 01_user_day.sql
-- Grain: one row per GitHub account (actor_id) per UTC day with at least one public event.
-- Source: public GH Archive daily shards. Window: 2026-03-01 to 2026-06-30.
--
-- Cost rules applied here (see docs/cost-log.md for measured bytes):
--   * column pruning: only actor.id, actor.login and created_at are read (never payload or other)
--   * shard pruning: _TABLE_SUFFIX bounds the wildcard to 122 daily tables
--   * aggregate at the edge: we store user-days, not raw events (~20x fewer rows)
--
-- Why Mar to Jun: GH Archive volume drops ~97% between Aug and Nov 2026 (3.6M events/day -> ~120k/day),
-- and from ~2026-07-09 the mix shifts: accounts with >100 events/day go from ~2k to ~12k and take 66% of
-- events while distinct actors fall ~40%. Both look like collection artifacts, not user behaviour.
create or replace table cadence.user_day
partition by activity_date
cluster by actor_id
options (description = 'One row per GitHub account per UTC day with >= 1 public event. Bots ([bot] logins) removed.')
as
select
  date(created_at) as activity_date,
  actor.id as actor_id,
  any_value(actor.login having max created_at) as login,  -- the login used last that day
  count(*) as event_count
from `githubarchive.day.2026*`
where _TABLE_SUFFIX between '0301' and '0630'
  and actor.login not like '%[bot]'
group by activity_date, actor_id;
