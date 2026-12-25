CREATE OR REPLACE TABLE RETAIL_DB.GOLD.FACT_SALES AS
SELECT
  TO_NUMBER(TO_CHAR(o.placed_at::DATE, 'YYYYMMDD')) AS date_key,
  c.customer_key,
  l.order_id,
  l.line_number,
  l.sku,
  l.qty                AS quantity,
  l.line_amount        AS sales_amount
FROM RETAIL_DB.SILVER.ORDER_LINES l
JOIN RETAIL_DB.SILVER.ORDERS o USING (order_id)
LEFT JOIN RETAIL_DB.GOLD.DIM_CUSTOMER c
  ON  c.customer_id = o.customer_id
  AND o.placed_at >= c.valid_from
  AND (o.placed_at < c.valid_to OR c.valid_to IS NULL);
