CREATE OR REPLACE DYNAMIC TABLE RETAIL_DB.GOLD.DAILY_SALES_DT
  TARGET_LAG   = '10 minutes'
  WAREHOUSE    = TRANSFORM_WH
  REFRESH_MODE = INCREMENTAL
AS
SELECT o.placed_at::DATE            AS sale_date,
       o.city,
       COUNT(DISTINCT o.order_id)   AS orders,
       SUM(l.qty)                   AS units,
       SUM(l.line_amount)           AS revenue
FROM RETAIL_DB.SILVER.ORDERS_DT o
JOIN RETAIL_DB.SILVER.ORDER_LINES_DT l USING (order_id)
GROUP BY ALL;
