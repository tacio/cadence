-- Grain: one row per GitHub account (actor_id) per UTC day with at least one public event.
-- The only model that reads GH Archive. Raw on purpose: every account is kept (bots included,
-- dim_users decides who is a bot) and event types are kept as-is (the event_type_tiers seed decides
-- what "contributor" means). Business rules can then change without reloading from GH Archive.
--
-- Incremental with insert_overwrite: each run rebuilds whole day partitions for the days returned by
-- incremental_load_range(), and BigQuery swaps them in. Compared to `merge`, it never reads the
-- existing table to match keys, so a daily run costs one GH Archive day (~140 MiB) and nothing more.
--
-- Cost rules: four columns (type, actor.id, actor.login, created_at), never payload; the day tables are
-- bounded by literal _TABLE_SUFFIX values so BigQuery reads only the days being loaded.
{{
  config(
    materialized='incremental',
    incremental_strategy='insert_overwrite',
    partition_by={'field': 'activity_date', 'data_type': 'date', 'granularity': 'day'},
    cluster_by=['actor_id'],
    require_partition_filter=true,
    on_schema_change='fail'
  )
}}

{%- set load = incremental_load_range() %}

with

events as (
  select
    date(created_at) as activity_date,
    actor.id as actor_id,
    actor.login as login,
    type as event_type,
    created_at
  from {{ source('githubarchive', 'day') }}
  where _TABLE_SUFFIX between '{{ gharchive_day_suffix(load.start) }}' and '{{ gharchive_day_suffix(load.end) }}'
    and actor.id is not null
    -- a day table can hold a few events stamped on a neighbouring day; without this filter,
    -- insert_overwrite would replace that neighbour's whole partition with just those stragglers
    and date(created_at) between '{{ load.start }}' and '{{ load.end }}'
),

by_type as (
  -- one row per account, day and event type
  select
    activity_date,
    actor_id,
    event_type,
    count(*) as event_count,
    max(created_at) as last_event_at,
    any_value(login having max created_at) as last_login
  from events
  group by activity_date, actor_id, event_type
)

select
  activity_date,
  actor_id,
  any_value(last_login having max last_event_at) as login,  -- the login used last that day
  sum(event_count) as event_count,
  array_agg(struct(event_type, event_count) order by event_type) as event_types
from by_type
group by activity_date, actor_id
