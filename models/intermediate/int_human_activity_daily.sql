{{ config(materialized='view') }}

-- Grain: one row per human user per UTC active day, within the loaded window.
-- The input to every user metric: int_user_activity_daily minus the accounts dim_users flags as bots.
-- A view, so the bot rule lives in one place (dim_users) and changing it needs no reload.
-- The window filter on activity_date also satisfies int_user_activity_daily's require_partition_filter.
select
  activity.activity_date,
  activity.user_id,
  activity.event_count,
  activity.contributor_event_count,
  activity.light_event_count,
  activity.contributor_event_count > 0 as is_contributor_day
from {{ ref('int_user_activity_daily') }} as activity
join {{ ref('dim_users') }} as users using (user_id)
where activity.activity_date between '{{ var("window_start") }}' and '{{ var("window_end") }}'
  and not users.is_likely_bot
