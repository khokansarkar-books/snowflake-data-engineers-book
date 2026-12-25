-- ==========================================================================
-- Lab 4.6 - Load retail orders into BRONZE
-- Book: "Snowflake for Data Engineers", section 4.6
-- ==========================================================================
-- Sample file: data/orders_2026_11_16.csv (5 rows; order 1004 has a bad amount on purpose).
-- Upload it first with scripts/upload_sample_data.sh, or the PUT command below from a terminal.

-- ---------------------------------------------------------------------------
-- Step 1: Create the sample file
-- ---------------------------------------------------------------------------
-- Already in the repo: retail-pipeline/data/orders_2026_11_16.csv

-- ---------------------------------------------------------------------------
-- Step 2: Create the target table
-- ---------------------------------------------------------------------------
USE ROLE RETAIL_ENGINEER;
USE WAREHOUSE LOAD_WH;

CREATE OR REPLACE TABLE RETAIL_DB.BRONZE.ORDERS_RAW (
  order_id     NUMBER,
  customer_id  VARCHAR,
  order_ts     TIMESTAMP_NTZ,
  amount       NUMBER(12,2),
  city         VARCHAR,
  source_file  VARCHAR,
  loaded_at    TIMESTAMP_LTZ
);

-- ---------------------------------------------------------------------------
-- Step 3: Upload the file
-- ---------------------------------------------------------------------------
-- From a terminal in retail-pipeline/data (PUT does not run in a Snowsight worksheet):
-- snow sql -q "PUT file://orders_2026_11_16.csv @RETAIL_DB.BRONZE.RAW_STAGE/orders/ AUTO_COMPRESS=TRUE"
LIST @RETAIL_DB.BRONZE.RAW_STAGE/orders/;

-- ---------------------------------------------------------------------------
-- Step 4: Dry run to find errors
-- ---------------------------------------------------------------------------
COPY INTO RETAIL_DB.BRONZE.ORDERS_RAW (order_id, customer_id, order_ts, amount, city)
FROM @RETAIL_DB.BRONZE.RAW_STAGE/orders/
FILE_FORMAT = (FORMAT_NAME = 'RETAIL_DB.BRONZE.CSV_FF')
VALIDATION_MODE = 'RETURN_ERRORS';
-- Expect one error: order 1004, amount "not_a_number"

-- ---------------------------------------------------------------------------
-- Step 5: Load, skipping bad rows
-- ---------------------------------------------------------------------------
COPY INTO RETAIL_DB.BRONZE.ORDERS_RAW (order_id, customer_id, order_ts, amount, city, source_file, loaded_at)
FROM (
  SELECT $1, $2, $3, $4, $5, METADATA$FILENAME, CURRENT_TIMESTAMP()
  FROM @RETAIL_DB.BRONZE.RAW_STAGE/orders/
)
FILE_FORMAT = (FORMAT_NAME = 'RETAIL_DB.BRONZE.CSV_FF')
ON_ERROR = 'CONTINUE';
-- Expect: 5 rows parsed, 4 loaded

-- ---------------------------------------------------------------------------
-- Step 6: Inspect and rerun
-- ---------------------------------------------------------------------------
SELECT * FROM RETAIL_DB.BRONZE.ORDERS_RAW ORDER BY order_id;

-- Run the Step 5 COPY again: it returns "0 files processed", so no duplicates

-- ---------------------------------------------------------------------------
-- Step 7: Keep the rejected row in an error table
-- ---------------------------------------------------------------------------
ALTER TABLE RETAIL_DB.BRONZE.ORDERS_RAW SET ERROR_LOGGING = TRUE;
TRUNCATE TABLE RETAIL_DB.BRONZE.ORDERS_RAW;

-- Run the Step 5 COPY again, then:
COPY INTO RETAIL_DB.BRONZE.ORDERS_RAW (order_id, customer_id, order_ts, amount, city, source_file, loaded_at)
FROM (
  SELECT $1, $2, $3, $4, $5, METADATA$FILENAME, CURRENT_TIMESTAMP()
  FROM @RETAIL_DB.BRONZE.RAW_STAGE/orders/
)
FILE_FORMAT = (FORMAT_NAME = 'RETAIL_DB.BRONZE.CSV_FF')
ON_ERROR = 'CONTINUE';

SELECT error_metadata:error_message::STRING AS error_message,
       error_data AS source_record
FROM ERROR_TABLE(RETAIL_DB.BRONZE.ORDERS_RAW)
WHERE error_metadata:service = 'copy';
