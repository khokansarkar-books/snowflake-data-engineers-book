CREATE OR REPLACE DYNAMIC TABLE RETAIL_DB.SILVER.ORDER_LINES_DT
  TARGET_LAG   = DOWNSTREAM
  WAREHOUSE    = TRANSFORM_WH
  REFRESH_MODE = INCREMENTAL
AS
SELECT o.raw:order_id::NUMBER        AS order_id,
       i.index + 1                   AS line_number,
       i.value:sku::VARCHAR          AS sku,
       i.value:qty::NUMBER           AS qty,
       i.value:qty::NUMBER * i.value:price::NUMBER(10,2) AS line_amount,
       o.loaded_at
FROM RETAIL_DB.BRONZE.ORDERS_JSON_RAW o,
     LATERAL FLATTEN(INPUT => o.raw:items) i
QUALIFY ROW_NUMBER() OVER (PARTITION BY o.raw:order_id, i.index ORDER BY o.loaded_at DESC) = 1;
