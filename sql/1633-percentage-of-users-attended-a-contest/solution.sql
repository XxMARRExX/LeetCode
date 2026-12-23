WITH total_users AS (SELECT 
  count(users.user_id) as total_users_count
from users
)
SELECT
  contest_id,
  round((count(register.user_id)/total_users_count::numeric) * 100, 2) as percentage
from total_users
cross join register
group by contest_id, total_users_count
order by percentage desc, contest_id