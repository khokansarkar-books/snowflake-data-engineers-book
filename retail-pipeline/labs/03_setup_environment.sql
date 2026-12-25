-- ==========================================================================
-- Lab 3.4 - Set up the book's project environment
-- Book: "Snowflake for Data Engineers", section 3.4
-- ==========================================================================
-- Run once, as an administrator. Replace <your_user> with your Snowflake user name.
-- Creates roles, warehouses, RETAIL_DB with BRONZE / SILVER / GOLD, a CSV file format and a stage.

-- ---------------------------------------------------------------------------
-- Step 1: Create the project roles
-- ---------------------------------------------------------------------------
USE ROLE USERADMIN;
CREATE ROLE IF NOT EXISTS RETAIL_ENGINEER COMMENT = 'Builds and runs retail pipelines';
CREATE ROLE IF NOT EXISTS RETAIL_ANALYST  COMMENT = 'Reads curated retail data';

USE ROLE SECURITYADMIN;
GRANT ROLE RETAIL_ANALYST  TO ROLE RETAIL_ENGINEER;  -- engineers can do what analysts can
GRANT ROLE RETAIL_ENGINEER TO ROLE SYSADMIN;         -- keep the admin hierarchy intact
GRANT ROLE RETAIL_ENGINEER TO USER <your_user>;

-- ---------------------------------------------------------------------------
-- Step 2: Create one warehouse per workload
-- ---------------------------------------------------------------------------
USE ROLE SYSADMIN;
CREATE WAREHOUSE IF NOT EXISTS LOAD_WH
  WAREHOUSE_SIZE = 'XSMALL' AUTO_SUSPEND = 60  AUTO_RESUME = TRUE INITIALLY_SUSPENDED = TRUE;
CREATE WAREHOUSE IF NOT EXISTS TRANSFORM_WH
  WAREHOUSE_SIZE = 'XSMALL' AUTO_SUSPEND = 60  AUTO_RESUME = TRUE INITIALLY_SUSPENDED = TRUE;
CREATE WAREHOUSE IF NOT EXISTS BI_WH
  WAREHOUSE_SIZE = 'XSMALL' AUTO_SUSPEND = 300 AUTO_RESUME = TRUE INITIALLY_SUSPENDED = TRUE;

-- ---------------------------------------------------------------------------
-- Step 3: Create the database and layers
-- ---------------------------------------------------------------------------
CREATE DATABASE IF NOT EXISTS RETAIL_DB;
CREATE TRANSIENT SCHEMA IF NOT EXISTS RETAIL_DB.BRONZE;  -- raw data we can reload
CREATE SCHEMA IF NOT EXISTS RETAIL_DB.SILVER;            -- cleaned, conformed data
CREATE SCHEMA IF NOT EXISTS RETAIL_DB.GOLD;              -- business-ready models

-- ---------------------------------------------------------------------------
-- Step 4: Add a file format and a stage
-- ---------------------------------------------------------------------------
CREATE FILE FORMAT IF NOT EXISTS RETAIL_DB.BRONZE.CSV_FF
  TYPE = CSV  SKIP_HEADER = 1  FIELD_OPTIONALLY_ENCLOSED_BY = '"'  NULL_IF = ('', 'NULL');

CREATE STAGE IF NOT EXISTS RETAIL_DB.BRONZE.RAW_STAGE
  FILE_FORMAT = RETAIL_DB.BRONZE.CSV_FF;

-- ---------------------------------------------------------------------------
-- Step 5: Grant access
-- ---------------------------------------------------------------------------
USE ROLE SECURITYADMIN;
-- Engineers: use the warehouses, build in every layer
GRANT USAGE ON WAREHOUSE LOAD_WH      TO ROLE RETAIL_ENGINEER;
GRANT USAGE ON WAREHOUSE TRANSFORM_WH TO ROLE RETAIL_ENGINEER;
GRANT USAGE ON DATABASE RETAIL_DB     TO ROLE RETAIL_ENGINEER;
GRANT ALL ON SCHEMA RETAIL_DB.BRONZE  TO ROLE RETAIL_ENGINEER;
GRANT ALL ON SCHEMA RETAIL_DB.SILVER  TO ROLE RETAIL_ENGINEER;
GRANT ALL ON SCHEMA RETAIL_DB.GOLD    TO ROLE RETAIL_ENGINEER;
GRANT USAGE ON FILE FORMAT RETAIL_DB.BRONZE.CSV_FF TO ROLE RETAIL_ENGINEER;
GRANT READ, WRITE ON STAGE RETAIL_DB.BRONZE.RAW_STAGE TO ROLE RETAIL_ENGINEER;

-- Analysts: read the gold layer only, including tables created later
GRANT USAGE ON WAREHOUSE BI_WH   TO ROLE RETAIL_ANALYST;
GRANT USAGE ON DATABASE RETAIL_DB TO ROLE RETAIL_ANALYST;
GRANT USAGE ON SCHEMA RETAIL_DB.GOLD TO ROLE RETAIL_ANALYST;
GRANT SELECT ON FUTURE TABLES IN SCHEMA RETAIL_DB.GOLD TO ROLE RETAIL_ANALYST;
GRANT SELECT ON FUTURE VIEWS  IN SCHEMA RETAIL_DB.GOLD TO ROLE RETAIL_ANALYST;

-- COMPANION FIX (ERRATA #1): later labs (12.5, 14.5, 18.4) have RETAIL_ENGINEER create new
-- schemas (DBT_MARTS, SHARED, FINOPS). USAGE on the database is not enough for that.
GRANT CREATE SCHEMA ON DATABASE RETAIL_DB TO ROLE RETAIL_ENGINEER;

-- ---------------------------------------------------------------------------
-- Step 6: Verify
-- ---------------------------------------------------------------------------
USE ROLE RETAIL_ENGINEER;
USE WAREHOUSE TRANSFORM_WH;
SHOW SCHEMAS IN DATABASE RETAIL_DB;
LIST @RETAIL_DB.BRONZE.RAW_STAGE;   -- empty for now; Chapter 4 fills it
