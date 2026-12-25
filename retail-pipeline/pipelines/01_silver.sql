-- pipelines/01_silver.sql
-- Rebuild SILVER from BRONZE (lab 7.6). Safe to rerun.
-- The CI workflow (ci/ci.yml) runs this against a clone, replacing RETAIL_DB. with the clone's name.

USE ROLE RETAIL_ENGINEER;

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
