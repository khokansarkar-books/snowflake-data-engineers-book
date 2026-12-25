-- ==========================================================================
-- Lab 11.6 - A Python feature pipeline (SQL side)
-- Book: "Snowflake for Data Engineers", section 11.6
-- ==========================================================================
-- The Python side is python/customer_features.py. Run Step 1 here, then the Python file,
-- then Steps 4 and 5 here.

-- ---------------------------------------------------------------------------
-- Step 1: Prepare a stage for code
-- ---------------------------------------------------------------------------
USE ROLE RETAIL_ENGINEER;
CREATE STAGE IF NOT EXISTS RETAIL_DB.SILVER.CODE_STAGE;

-- ---------------------------------------------------------------------------
-- Step 2-3: Connect, register the UDF, build the features
-- ---------------------------------------------------------------------------
-- Run: python python/customer_features.py   (see python/README.md)

SELECT RETAIL_DB.SILVER.NORMALIZE_CITY('Bangalore, KA');   -- Bengaluru

-- ---------------------------------------------------------------------------
-- Step 4: Register it as a stored procedure, then call it
-- ---------------------------------------------------------------------------
CALL RETAIL_DB.GOLD.BUILD_CUSTOMER_FEATURES();
SELECT * FROM RETAIL_DB.GOLD.CUSTOMER_FEATURES ORDER BY customer_id;

-- ---------------------------------------------------------------------------
-- Step 5: Schedule it
-- ---------------------------------------------------------------------------
CREATE OR REPLACE TASK RETAIL_DB.GOLD.CUSTOMER_FEATURES_TASK
  WAREHOUSE = TRANSFORM_WH
  SCHEDULE  = 'USING CRON 0 3 * * * Asia/Kolkata'   -- 03:00 every day
AS
  CALL RETAIL_DB.GOLD.BUILD_CUSTOMER_FEATURES();

ALTER TASK RETAIL_DB.GOLD.CUSTOMER_FEATURES_TASK RESUME;

-- When you finish the lab:
ALTER TASK RETAIL_DB.GOLD.CUSTOMER_FEATURES_TASK SUSPEND;
