-- Grain: one row per user per UTC active day (all accounts, bots included).
-- Staging is a 1:1 cleanup of the raw model: rename to the project's vocabulary (actor -> user), no logic.
-- A view: it stores nothing, and BigQuery pushes a reader's activity_date filter down to
-- base_user_day's partitions (which require one).
select
  activity_date,
  actor_id as user_id,
  login,
  event_count,
  event_types
from {{ ref('base_user_day') }}
