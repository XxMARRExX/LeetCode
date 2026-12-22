WITH data AS (Select 
  id as date_id,
  recorddate as date,
  CAST(recorddate - interval '1 day' AS DATE) as previous_date,
  temperature as date_temperature
from weather
)
SELECT
  date_id as id
from weather
right join data on
  data.previous_date = weather.recorddate
where weather.temperature < data.date_temperature
