-- 02_user_first_seen.sql: one-time all-years backfill of each account's first public event.
-- Grain: one row per GitHub account (actor_id) with at least one public event before 2025-11-01.
-- Source: GH Archive year tables 2011 to 2024 plus month tables Jan to Oct 2025. From Nov 2025 on,
-- dim_users takes first activity from base_user_day (the incremental dbt model), so the two never overlap.
--
-- This is the most expensive query in the project, so it runs once, by hand, after a dry run
-- (cost estimate in docs/cost-log.md). It reads only two columns: actor.id and created_at.
-- [bot] accounts are kept: dim_users decides who is a bot, not ingest.
create or replace table cadence.user_first_seen
cluster by actor_id
options (description = 'One row per GitHub account with a public event before 2025-11-01: the date of its first event (all years since 2011).')
as
with

events as (
  select actor.id as actor_id, created_at
  from `githubarchive.year.*`
  where _TABLE_SUFFIX between '2011' and '2024'
  union all
  select actor.id as actor_id, created_at
  from `githubarchive.month.2025*`
  where _TABLE_SUFFIX between '01' and '10'
)

select
  actor_id,
  date(min(created_at)) as first_seen_date
from events
where actor_id is not null
group by actor_id;
