-- Grain: one row per day, Nov 2025 to Jun 2026: events by type group. Reads base_user_day, never GH Archive.
select activity_date, sum(if(t.event_type = 'PushEvent', t.event_count, 0)) as pushes,
  sum(if(t.event_type = 'WatchEvent', t.event_count, 0)) as stars,
  sum(if(t.event_type like 'PullRequest%', t.event_count, 0)) as prs,
  sum(if(t.event_type in ('IssuesEvent', 'IssueCommentEvent'), t.event_count, 0)) as issues,
  sum(t.event_count) as events
from cadence.base_user_day, unnest(event_types) as t
where activity_date between '2025-11-01' and '2026-06-30'
group by activity_date order by activity_date
