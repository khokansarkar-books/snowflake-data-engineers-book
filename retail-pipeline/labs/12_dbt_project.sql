-- ==========================================================================
-- Lab 12.5 - The retail dbt project (SQL side)
-- Book: "Snowflake for Data Engineers", section 12.5
-- ==========================================================================
-- The dbt project itself is retail_dbt/. Create a Snowsight workspace from it
-- (Projects > Workspaces, or connect this Git repository), then run these statements.

-- ---------------------------------------------------------------------------
-- Step 1: Prepare a target schema
-- ---------------------------------------------------------------------------
USE ROLE RETAIL_ENGINEER;
CREATE SCHEMA IF NOT EXISTS RETAIL_DB.DBT_MARTS;

-- ---------------------------------------------------------------------------
-- Step 3: Build and inspect in the workspace
-- ---------------------------------------------------------------------------
-- Run `dbt build` in the workspace, then:
SELECT * FROM RETAIL_DB.DBT_MARTS.DAILY_SALES ORDER BY order_date;

-- ---------------------------------------------------------------------------
-- Step 4: Break a test on purpose
-- ---------------------------------------------------------------------------
INSERT INTO RETAIL_DB.SILVER.CUSTOMERS VALUES ('C001', 'Asha Rao', 'Mumbai', 'Gold');
-- Rerun `dbt build`: the unique test on dim_customer fails and daily_sales is skipped. Then:
DELETE FROM RETAIL_DB.SILVER.CUSTOMERS WHERE customer_id = 'C001' AND city = 'Mumbai';

-- ---------------------------------------------------------------------------
-- Step 5: Deploy and schedule
-- ---------------------------------------------------------------------------
-- Deploy the workspace as RETAIL_DB.GOLD.RETAIL_DBT, then:
EXECUTE DBT PROJECT RETAIL_DB.GOLD.RETAIL_DBT ARGS = 'build';

-- Nightly schedule (section 12.3). It builds the prod target.
-- COMPANION FIX (ERRATA #3): the profile printed in 12.5 has only a dev target; retail_dbt/profiles.yml
-- in this repo adds prod, which writes to RETAIL_DB.DBT_PROD.
CREATE SCHEMA IF NOT EXISTS RETAIL_DB.DBT_PROD;

CREATE OR REPLACE TASK RETAIL_DB.GOLD.RETAIL_DBT_NIGHTLY
  WAREHOUSE = TRANSFORM_WH
  SCHEDULE  = 'USING CRON 30 4 * * * Asia/Kolkata'
AS
  EXECUTE DBT PROJECT RETAIL_DB.GOLD.RETAIL_DBT ARGS = 'build --target prod';
ALTER TASK RETAIL_DB.GOLD.RETAIL_DBT_NIGHTLY RESUME;

-- When you finish the lab:
ALTER TASK RETAIL_DB.GOLD.RETAIL_DBT_NIGHTLY SUSPEND;
