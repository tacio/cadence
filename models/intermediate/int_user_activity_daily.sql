-- Grain: one row per user per UTC active day (all accounts, bots included; dim_users flags them).
-- Splits each day's events into the two activity tiers from the event_type_tiers seed:
--   contributor  pushes, pull requests, reviews, issues, comments, releases ...
--   light        stars, forks, wiki edits, branch deletes ...
-- Event types missing from the seed count as `other_event_count`, so a new GitHub event type shows up
-- in a test instead of silently vanishing.
--
-- Incremental like base_user_day: a run rebuilds only the day partitions that base_user_day just loaded.
{{
  config(
    materialized='incremental',
    incremental_strategy='insert_overwrite',
    partition_by={'field': 'activity_date', 'data_type': 'date', 'granularity': 'day'},
    cluster_by=['user_id'],
    require_partition_filter=true,
    on_schema_change='fail'
  )
}}

{%- set load = incremental_load_range() %}

with

user_day_types as (
  select
    user_day.activity_date,
    user_day.user_id,
    user_day.login,
    user_day.event_count,
    event_type.event_type,
    event_type.event_count as type_event_count
  from {{ ref('stg_gharchive__user_day') }} as user_day
  cross join unnest(user_day.event_types) as event_type
  where user_day.activity_date between '{{ load.start }}' and '{{ load.end }}'
)

select
  user_day_types.activity_date,
  user_day_types.user_id,
  any_value(user_day_types.login) as login,
  any_value(user_day_types.event_count) as event_count,
  coalesce(sum(if(tiers.activity_tier = 'contributor', user_day_types.type_event_count, null)), 0) as contributor_event_count,
  coalesce(sum(if(tiers.activity_tier = 'light', user_day_types.type_event_count, null)), 0) as light_event_count,
  coalesce(sum(if(tiers.activity_tier is null, user_day_types.type_event_count, null)), 0) as other_event_count
from user_day_types
left join {{ ref('event_type_tiers') }} as tiers using (event_type)
group by user_day_types.activity_date, user_day_types.user_id
