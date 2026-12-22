WITH reports_counts AS (
  SELECT
    managerid,
    count(managerId) as num_reports
  from employee
  group by managerid
)
Select
  name
from reports_counts
right join employee on
  employee.id = reports_counts.managerid
where num_reports >= 5