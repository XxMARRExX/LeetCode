WITH confirmations AS (SELECT
  confirmations.user_id,
  avg(CASE WHEN action = 'confirmed' 
    THEN 1 
    ELSE 0 
    END) AS confirmation_rate
from confirmations
group by confirmations.user_id
)
SELECT 
  signups.user_id,
  ROUND(COALESCE(confirmation_rate, 0), 2) as confirmation_rate
from signups
left join confirmations on 
  signups.user_id = confirmations.user_id
