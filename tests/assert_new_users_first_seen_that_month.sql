-- Business rule: a "new" user's first public event ever falls in that month, and nobody is new twice.
select lifecycle.user_id, lifecycle.month, users.first_seen_date
from {{ ref('fct_user_lifecycle_monthly') }} as lifecycle
join {{ ref('dim_users') }} as users using (user_id)
where lifecycle.lifecycle_state = 'new'
  and date_trunc(users.first_seen_date, month) != lifecycle.month
