CREATE OR REPLACE DYNAMIC TABLE RETAIL_DB.SILVER.ORDERS_DT
  TARGET_LAG   = DOWNSTREAM
  WAREHOUSE    = TRANSFORM_WH
  REFRESH_MODE = INCREMENTAL
AS
SELECT raw:order_id::NUMBER               AS order_id,
       raw:placed_at::TIMESTAMP_TZ        AS placed_at,
       raw:customer.id::VARCHAR           AS customer_id,
       raw:customer.address.city::VARCHAR AS city,
       raw:channel::VARCHAR               AS channel,
       loaded_at
FROM RETAIL_DB.BRONZE.ORDERS_JSON_RAW
QUALIFY ROW_NUMBER() OVER (PARTITION BY raw:order_id ORDER BY loaded_at DESC) = 1;
