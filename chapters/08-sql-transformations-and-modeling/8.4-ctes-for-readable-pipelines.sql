WITH lines AS (
  SELECT order_id, SUM(line_amount) AS order_total
  FROM RETAIL_DB.SILVER.ORDER_LINES
  GROUP BY order_id
),
orders AS (
  SELECT o.order_id, o.customer_id, o.placed_at::DATE AS order_date, l.order_total
  FROM RETAIL_DB.SILVER.ORDERS o
  JOIN lines l USING (order_id)
)
SELECT order_date, COUNT(*) AS orders, SUM(order_total) AS revenue
FROM orders
GROUP BY order_date;
