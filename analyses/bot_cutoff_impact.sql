-- One-off analysis: what would each bot cutoff change?
-- Grain: one row per candidate cutoff (events in one UTC day).
-- accounts_flagged counts accounts over the cutoff on any day of the window, beyond those already named as bots.
-- The april_ columns describe April 2025 with those accounts and the named bots removed.
-- Reads int_user_activity_daily (April only) and dim_users, never GH Archive.
with

cutoffs as (
  select cutoff
  from unnest([150, 200, 250, 300, 400, 500, 750, 1000]) as cutoff
),

unnamed_accounts as (
  select user_id, max_daily_event_count
  from {{ ref('dim_users') }}
  where not coalesce(bot_reason in ('[bot] login', 'known bot list', 'bot-like login'), false)
),

april_users as (
  select
    user_id,
    count(*) as active_days,
    sum(event_count) as events,
    max(activity_date) >= '2025-04-03' as active_last_28_days
  from {{ ref('int_user_activity_daily') }}
  where activity_date between '2025-04-01' and '2025-04-30'
  group by user_id
),

accounts as (
  select
    unnamed_accounts.max_daily_event_count,
    count(*) as accounts,
    sum(coalesce(april_users.active_days, 0)) as april_user_days,
    countif(coalesce(april_users.active_last_28_days, false)) as april_mau,
    sum(coalesce(april_users.events, 0)) as april_events
  from unnamed_accounts
  left join april_users using (user_id)
  group by unnamed_accounts.max_daily_event_count
)

select
  cutoffs.cutoff,
  sum(if(accounts.max_daily_event_count > cutoffs.cutoff, accounts.accounts, 0)) as accounts_flagged,
  sum(if(accounts.max_daily_event_count <= cutoffs.cutoff, accounts.april_user_days, 0)) / 30 as april_avg_dau,
  sum(if(accounts.max_daily_event_count <= cutoffs.cutoff, accounts.april_mau, 0)) as april_mau_28d,
  sum(if(accounts.max_daily_event_count <= cutoffs.cutoff, accounts.april_events, 0)) as april_events_left
from cutoffs
cross join accounts
group by cutoffs.cutoff
order by cutoffs.cutoff
