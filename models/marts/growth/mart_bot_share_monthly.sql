-- Grain: one row per calendar month per account type (human, or the rule that flagged a bot).
-- How much of GH Archive's activity is automation, and which rule caught it. Read by the dashboard.
-- Reads every account, bots included, so it is the one mart that does not start from int_human_activity_daily.
with

monthly as (
  select
    date_trunc(activity.activity_date, month) as month,
    coalesce(users.bot_reason, 'human') as account_type,
    users.is_likely_bot,
    count(distinct activity.user_id) as accounts,
    sum(activity.event_count) as events
  from {{ ref('int_user_activity_daily') }} as activity
  join {{ ref('dim_users') }} as users using (user_id)
  where activity.activity_date > last_day(date '{{ var("window_start") }}', month)  -- skips the warm-up month
    and activity.activity_date <= '{{ var("window_end") }}'
  group by month, account_type, is_likely_bot
)

select
  month,
  account_type,
  is_likely_bot,
  accounts,
  events,
  safe_divide(events, sum(events) over (partition by month)) as share_of_events,
  safe_divide(accounts, sum(accounts) over (partition by month)) as share_of_accounts
from monthly
