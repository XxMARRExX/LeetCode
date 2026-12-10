Select customer_id, count(customer_id) as count_no_trans
from visits
left join transactions on
  visits.visit_id = transactions.visit_id
where transaction_id is null
Group by customer_id