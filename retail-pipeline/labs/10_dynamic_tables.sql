-- ==========================================================================
-- Lab 10.6 - Rebuild the retail pipeline with dynamic tables
-- Book: "Snowflake for Data Engineers", section 10.6
-- ==========================================================================
-- Same result as Lab 9.5, declared instead of orchestrated.
-- New data: data/app_orders_2026_11_18.json (order 2005).

-- ---------------------------------------------------------------------------
-- Step 1: Make sure the task graph is off
-- ---------------------------------------------------------------------------
USE ROLE RETAIL_ENGINEER;
USE WAREHOUSE TRANSFORM_WH;
ALTER TASK RETAIL_DB.BRONZE.ORDERS_ROOT_TASK SUSPEND;

-- ---------------------------------------------------------------------------
-- Step 2: Silver orders (intermediate)
-- ---------------------------------------------------------------------------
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

-- ---------------------------------------------------------------------------
-- Step 3: Silver order lines (intermediate)
-- ---------------------------------------------------------------------------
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

-- ---------------------------------------------------------------------------
-- Step 4: Gold daily sales (the leaf sets the lag)
-- ---------------------------------------------------------------------------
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

SELECT * FROM RETAIL_DB.GOLD.DAILY_SALES_DT ORDER BY sale_date, city;
SHOW DYNAMIC TABLES IN DATABASE RETAIL_DB;

-- ---------------------------------------------------------------------------
-- Step 5: Send new data and watch it flow
-- ---------------------------------------------------------------------------
-- From a terminal in retail-pipeline/data:
-- snow sql -q "PUT file://app_orders_2026_11_18.json @RETAIL_DB.BRONZE.RAW_STAGE/app_orders/ AUTO_COMPRESS=TRUE"

USE ROLE RETAIL_ENGINEER;
USE WAREHOUSE LOAD_WH;

COPY INTO RETAIL_DB.BRONZE.ORDERS_JSON_RAW (raw, source_file)
FROM (SELECT $1, METADATA$FILENAME FROM @RETAIL_DB.BRONZE.RAW_STAGE/app_orders/)
FILE_FORMAT = (FORMAT_NAME = 'RETAIL_DB.BRONZE.JSON_FF');

ALTER DYNAMIC TABLE RETAIL_DB.GOLD.DAILY_SALES_DT REFRESH;

SELECT name, refresh_action, state, refresh_end_time
FROM TABLE(RETAIL_DB.INFORMATION_SCHEMA.DYNAMIC_TABLE_REFRESH_HISTORY())
ORDER BY refresh_end_time DESC
LIMIT 10;

-- ---------------------------------------------------------------------------
-- Step 6: Compare and clean up
-- ---------------------------------------------------------------------------
ALTER DYNAMIC TABLE RETAIL_DB.GOLD.DAILY_SALES_DT SUSPEND;
