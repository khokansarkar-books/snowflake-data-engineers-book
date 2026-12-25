USE WAREHOUSE TRANSFORM_WH;

CREATE OR REPLACE TABLE RETAIL_DB.SILVER.ORDERS AS
SELECT
  raw:order_id::NUMBER                  AS order_id,
  raw:placed_at::TIMESTAMP_TZ           AS placed_at,
  raw:customer.id::VARCHAR              AS customer_id,
  raw:customer.address.city::VARCHAR    AS city,
  raw:channel::VARCHAR                  AS channel,
  ARRAY_SIZE(raw:items)                 AS item_count,
  OBJECT_DELETE(raw, 'order_id', 'placed_at', 'customer', 'items', 'channel') AS extra_attributes,
  loaded_at
FROM RETAIL_DB.BRONZE.ORDERS_JSON_RAW
QUALIFY ROW_NUMBER() OVER (PARTITION BY raw:order_id ORDER BY loaded_at DESC) = 1;

SELECT * FROM RETAIL_DB.SILVER.ORDERS ORDER BY order_id;  -- 3 rows; 2003 keeps its coupon in extra_attributes
