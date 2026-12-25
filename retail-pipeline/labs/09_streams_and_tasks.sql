-- ==========================================================================
-- Lab 9.5 - An incremental bronze-to-silver pipeline
-- Book: "Snowflake for Data Engineers", section 9.5
-- ==========================================================================
-- Two streams on ORDERS_JSON_RAW feed a three-task graph that upserts SILVER.
-- New data: data/app_orders_2026_11_17.json (new order 2004, corrected order 2002).

-- ---------------------------------------------------------------------------
-- Step 1: Grant task privileges (administrator)
-- ---------------------------------------------------------------------------
USE ROLE ACCOUNTADMIN;
GRANT EXECUTE TASK, EXECUTE MANAGED TASK ON ACCOUNT TO ROLE RETAIL_ENGINEER;

-- ---------------------------------------------------------------------------
-- Step 2: Create one stream per consumer
-- ---------------------------------------------------------------------------
USE ROLE RETAIL_ENGINEER;
USE WAREHOUSE TRANSFORM_WH;

CREATE OR REPLACE STREAM RETAIL_DB.BRONZE.ORDERS_STREAM_FOR_ORDERS
  ON TABLE RETAIL_DB.BRONZE.ORDERS_JSON_RAW APPEND_ONLY = TRUE;
CREATE OR REPLACE STREAM RETAIL_DB.BRONZE.ORDERS_STREAM_FOR_LINES
  ON TABLE RETAIL_DB.BRONZE.ORDERS_JSON_RAW APPEND_ONLY = TRUE;

-- ---------------------------------------------------------------------------
-- Step 3: Create the task graph
-- ---------------------------------------------------------------------------
-- Root: serverless, checks every 5 minutes, skips when there is nothing new
CREATE OR REPLACE TASK RETAIL_DB.BRONZE.ORDERS_ROOT_TASK
  SCHEDULE = '5 MINUTE'
  USER_TASK_MANAGED_INITIAL_WAREHOUSE_SIZE = 'XSMALL'
  WHEN SYSTEM$STREAM_HAS_DATA('RETAIL_DB.BRONZE.ORDERS_STREAM_FOR_ORDERS')
AS
  SELECT 1;

-- Child 1: upsert orders
CREATE OR REPLACE TASK RETAIL_DB.BRONZE.SILVER_ORDERS_TASK
  WAREHOUSE = TRANSFORM_WH
  AFTER RETAIL_DB.BRONZE.ORDERS_ROOT_TASK
AS
MERGE INTO RETAIL_DB.SILVER.ORDERS t
USING (
  SELECT raw:order_id::NUMBER               AS order_id,
         raw:placed_at::TIMESTAMP_TZ        AS placed_at,
         raw:customer.id::VARCHAR           AS customer_id,
         raw:customer.address.city::VARCHAR AS city,
         raw:channel::VARCHAR               AS channel,
         ARRAY_SIZE(raw:items)              AS item_count,
         OBJECT_DELETE(raw, 'order_id', 'placed_at', 'customer', 'items', 'channel') AS extra_attributes,
         loaded_at
  FROM RETAIL_DB.BRONZE.ORDERS_STREAM_FOR_ORDERS
  QUALIFY ROW_NUMBER() OVER (PARTITION BY raw:order_id ORDER BY loaded_at DESC) = 1
) s
ON t.order_id = s.order_id
WHEN MATCHED THEN UPDATE SET
  placed_at = s.placed_at, customer_id = s.customer_id, city = s.city, channel = s.channel,
  item_count = s.item_count, extra_attributes = s.extra_attributes, loaded_at = s.loaded_at
WHEN NOT MATCHED THEN INSERT
  (order_id, placed_at, customer_id, city, channel, item_count, extra_attributes, loaded_at)
  VALUES (s.order_id, s.placed_at, s.customer_id, s.city, s.channel, s.item_count, s.extra_attributes, s.loaded_at);

-- Child 2: upsert order lines
CREATE OR REPLACE TASK RETAIL_DB.BRONZE.SILVER_LINES_TASK
  WAREHOUSE = TRANSFORM_WH
  AFTER RETAIL_DB.BRONZE.ORDERS_ROOT_TASK
AS
MERGE INTO RETAIL_DB.SILVER.ORDER_LINES t
USING (
  SELECT o.raw:order_id::NUMBER       AS order_id,
         i.index + 1                  AS line_number,
         i.value:sku::VARCHAR         AS sku,
         i.value:qty::NUMBER          AS qty,
         i.value:price::NUMBER(10,2)  AS unit_price,
         i.value:qty::NUMBER * i.value:price::NUMBER(10,2) AS line_amount
  FROM RETAIL_DB.BRONZE.ORDERS_STREAM_FOR_LINES o,
       LATERAL FLATTEN(INPUT => o.raw:items) i
  QUALIFY ROW_NUMBER() OVER (PARTITION BY o.raw:order_id, i.index ORDER BY o.loaded_at DESC) = 1
) s
ON t.order_id = s.order_id AND t.line_number = s.line_number
WHEN MATCHED THEN UPDATE SET sku = s.sku, qty = s.qty, unit_price = s.unit_price, line_amount = s.line_amount
WHEN NOT MATCHED THEN INSERT (order_id, line_number, sku, qty, unit_price, line_amount)
  VALUES (s.order_id, s.line_number, s.sku, s.qty, s.unit_price, s.line_amount);

-- Turn the whole graph on
SELECT SYSTEM$TASK_DEPENDENTS_ENABLE('RETAIL_DB.BRONZE.ORDERS_ROOT_TASK');

-- ---------------------------------------------------------------------------
-- Step 4: Send new data
-- ---------------------------------------------------------------------------
-- From a terminal in retail-pipeline/data:
-- snow sql -q "PUT file://app_orders_2026_11_17.json @RETAIL_DB.BRONZE.RAW_STAGE/app_orders/ AUTO_COMPRESS=TRUE"

USE ROLE RETAIL_ENGINEER;
USE WAREHOUSE LOAD_WH;

COPY INTO RETAIL_DB.BRONZE.ORDERS_JSON_RAW (raw, source_file)
FROM (SELECT $1, METADATA$FILENAME FROM @RETAIL_DB.BRONZE.RAW_STAGE/app_orders/)
FILE_FORMAT = (FORMAT_NAME = 'RETAIL_DB.BRONZE.JSON_FF');

SELECT COUNT(*) FROM RETAIL_DB.BRONZE.ORDERS_JSON_RAW;   -- 6 rows now

SELECT raw:order_id, METADATA$ACTION FROM RETAIL_DB.BRONZE.ORDERS_STREAM_FOR_ORDERS;  -- 2 rows

-- ---------------------------------------------------------------------------
-- Step 5: Run the graph and check the result
-- ---------------------------------------------------------------------------
EXECUTE TASK RETAIL_DB.BRONZE.ORDERS_ROOT_TASK;

-- After a minute or so
SELECT name, state, error_message, completed_time
FROM TABLE(RETAIL_DB.INFORMATION_SCHEMA.TASK_HISTORY(
  SCHEDULED_TIME_RANGE_START => DATEADD(HOUR, -1, CURRENT_TIMESTAMP())))
ORDER BY completed_time DESC;

SELECT * FROM RETAIL_DB.SILVER.ORDERS ORDER BY order_id;            -- 2004 added
SELECT * FROM RETAIL_DB.SILVER.ORDER_LINES WHERE order_id = 2002;   -- qty is now 4
SELECT COUNT(*) FROM RETAIL_DB.BRONZE.ORDERS_STREAM_FOR_ORDERS;      -- 0: consumed

-- ---------------------------------------------------------------------------
-- Step 6: Suspend when finished
-- ---------------------------------------------------------------------------
ALTER TASK RETAIL_DB.BRONZE.ORDERS_ROOT_TASK SUSPEND;
