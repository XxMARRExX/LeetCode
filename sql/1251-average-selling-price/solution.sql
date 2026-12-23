SELECT
  prices.product_id,
  COALESCE(round(sum(units * price) / NULLIF(sum(units)::numeric, 0), 2), 0) AS average_price
FROM prices
LEFT JOIN unitssold ON
  unitssold.product_id = prices.product_id
  AND purchase_date BETWEEN start_date AND end_date
GROUP BY prices.product_id