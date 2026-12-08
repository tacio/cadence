-- Grain: one row per user per UTC active day.
-- Staging is a 1:1 cleanup of the source: rename to the project's vocabulary (actor -> user), no logic.
-- Materialized as a view, so it stores nothing and costs nothing until a downstream model reads it.
select
  activity_date,
  actor_id as user_id,
  login,
  event_count
from {{ source('gharchive', 'user_day') }}
