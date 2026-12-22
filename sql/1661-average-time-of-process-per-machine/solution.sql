WITH machine_process AS (Select 
  a.machine_id,
  a.process_id,
  a.activity_type as type_a,
  a.timestamp as time_a,
  b.activity_type as type_b,
  b.timestamp as time_b
from activity a
Join activity b ON 
  a.machine_id = b.machine_id AND
  a.process_id = b.process_id AND
  a.activity_type != b.activity_type
), machine_mean_time AS(
Select 
  machine_id,
  process_id,
  abs(time_a - time_b) as processing_time
from machine_process
GROUP BY machine_id, process_id, processing_time
)
Select 
  machine_id,
  round((sum(processing_time)/count(*))::numeric, 3) as processing_time
from machine_mean_time
Group by machine_id