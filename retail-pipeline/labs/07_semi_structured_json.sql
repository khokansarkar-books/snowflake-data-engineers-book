-- ==========================================================================
-- Lab 7.6 - Load and flatten nested order JSON
-- Book: "Snowflake for Data Engineers", section 7.6
-- ==========================================================================
-- Sample file: data/app_orders_2026_11_16.json (4 rows; order 2002 is sent twice on purpose).
-- Builds SILVER.ORDERS (one row per order) and SILVER.ORDER_LINES (one row per item).

-- ---------------------------------------------------------------------------
-- Step 0: Bronze table and JSON file format (sections 7.1 and 4.3)
-- ---------------------------------------------------------------------------
USE ROLE RETAIL_ENGINEER;
USE WAREHOUSE LOAD_WH;

CREATE OR REPLACE TABLE RETAIL_DB.BRONZE.ORDERS_JSON_RAW (
  raw          VARIANT,
  source_file  VARCHAR,
  loaded_at    TIMESTAMP_LTZ DEFAULT CURRENT_TIMESTAMP()
);

CREATE OR REPLACE FILE FORMAT RETAIL_DB.BRONZE.JSON_FF
  TYPE = JSON
  STRIP_OUTER_ARRAY = TRUE;   -- one row per element of a top-level array

CREATE OR REPLACE FILE FORMAT RETAIL_DB.BRONZE.PARQUET_FF
  TYPE = PARQUET;

-- ---------------------------------------------------------------------------
-- Step 1: Create the sample file
-- ---------------------------------------------------------------------------
-- Already in the repo: retail-pipeline/data/app_orders_2026_11_16.json

-- ---------------------------------------------------------------------------
-- Step 2: Create the bronze table and load
-- ---------------------------------------------------------------------------
-- From a terminal in retail-pipeline/data:
-- snow sql -q "PUT file://app_orders_2026_11_16.json @RETAIL_DB.BRONZE.RAW_STAGE/app_orders/ AUTO_COMPRESS=TRUE"
USE ROLE RETAIL_ENGINEER;
USE WAREHOUSE LOAD_WH;

COPY INTO RETAIL_DB.BRONZE.ORDERS_JSON_RAW (raw, source_file)
FROM (SELECT $1, METADATA$FILENAME FROM @RETAIL_DB.BRONZE.RAW_STAGE/app_orders/)
FILE_FORMAT = (FORMAT_NAME = 'RETAIL_DB.BRONZE.JSON_FF');

SELECT COUNT(*) FROM RETAIL_DB.BRONZE.ORDERS_JSON_RAW;   -- 4 rows, including the duplicate

-- ---------------------------------------------------------------------------
-- Step 3: Build SILVER.ORDERS: one row per order
-- ---------------------------------------------------------------------------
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

-- ---------------------------------------------------------------------------
-- Step 4: Build SILVER.ORDER_LINES: one row per item
-- ---------------------------------------------------------------------------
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
