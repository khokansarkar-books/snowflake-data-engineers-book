CREATE OR REPLACE TABLE RETAIL_DB.SILVER.ORDER_LINES AS
SELECT
  o.raw:order_id::NUMBER          AS order_id,
  i.index + 1                     AS line_number,
  i.value:sku::VARCHAR            AS sku,
  i.value:qty::NUMBER             AS qty,
  i.value:price::NUMBER(10,2)     AS unit_price,
  i.value:qty::NUMBER * i.value:price::NUMBER(10,2) AS line_amount
FROM RETAIL_DB.BRONZE.ORDERS_JSON_RAW o,
     LATERAL FLATTEN(INPUT => o.raw:items) i
QUALIFY ROW_NUMBER() OVER (PARTITION BY o.raw:order_id, i.index ORDER BY o.loaded_at DESC) = 1;

SELECT * FROM RETAIL_DB.SILVER.ORDER_LINES ORDER BY order_id, line_number;  -- 3 rows
