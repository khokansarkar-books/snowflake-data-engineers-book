-- Each customer's first order and running total
SELECT customer_id, order_id, placed_at,
       ROW_NUMBER() OVER (PARTITION BY customer_id ORDER BY placed_at)      AS order_seq,
       SUM(order_total) OVER (PARTITION BY customer_id ORDER BY placed_at)  AS running_total
FROM orders_with_totals   -- one row per order, e.g. the orders CTE above
QUALIFY order_seq = 1;
