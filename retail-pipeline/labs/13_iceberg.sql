-- ==========================================================================
-- Lab 13.5 - Create and share an Iceberg table
-- Book: "Snowflake for Data Engineers", section 13.5
-- ==========================================================================
-- Needs an S3 bucket and an IAM role you can edit. Replace <account_id> and the bucket name.

-- ---------------------------------------------------------------------------
-- Step 1: Create the external volume (section 13.2)
-- ---------------------------------------------------------------------------
USE ROLE ACCOUNTADMIN;
CREATE EXTERNAL VOLUME RETAIL_LAKE_VOL
  STORAGE_LOCATIONS = (
    ( NAME = 'retail-lake-mumbai'
      STORAGE_PROVIDER = 'S3'
      STORAGE_BASE_URL = 's3://acme-retail-lake/'
      STORAGE_AWS_ROLE_ARN = 'arn:aws:iam::<account_id>:role/snowflake-retail-lake' ));

DESC EXTERNAL VOLUME RETAIL_LAKE_VOL;   -- copy the IAM user ARN and external ID into the role's trust policy
GRANT USAGE ON EXTERNAL VOLUME RETAIL_LAKE_VOL TO ROLE RETAIL_ENGINEER;

SELECT SYSTEM$VERIFY_EXTERNAL_VOLUME('RETAIL_LAKE_VOL');

-- ---------------------------------------------------------------------------
-- Step 2: Publish gold sales as Iceberg
-- ---------------------------------------------------------------------------
USE ROLE RETAIL_ENGINEER;
USE WAREHOUSE TRANSFORM_WH;

CREATE OR REPLACE ICEBERG TABLE RETAIL_DB.GOLD.FACT_SALES_ICE
  CATALOG = 'SNOWFLAKE'
  EXTERNAL_VOLUME = 'RETAIL_LAKE_VOL'
  BASE_LOCATION = 'gold/fact_sales/'
AS SELECT * FROM RETAIL_DB.GOLD.FACT_SALES;

SELECT COUNT(*) FROM RETAIL_DB.GOLD.FACT_SALES_ICE;

-- ---------------------------------------------------------------------------
-- Step 3: Change it and time travel
-- ---------------------------------------------------------------------------
-- Wait a minute after Step 2 so OFFSET => -60 lands before the UPDATE.
UPDATE RETAIL_DB.GOLD.FACT_SALES_ICE SET quantity = quantity + 1 WHERE order_id = 2001;

SELECT order_id, line_number, quantity
FROM RETAIL_DB.GOLD.FACT_SALES_ICE AT (OFFSET => -60)   -- one minute ago
WHERE order_id = 2001;

-- ---------------------------------------------------------------------------
-- Step 4 (optional): Read it from outside Snowflake
-- ---------------------------------------------------------------------------
-- Use PyIceberg or Spark against the Horizon Iceberg REST endpoint; see section 13.3.

-- ---------------------------------------------------------------------------
-- Step 5: Clean up
-- ---------------------------------------------------------------------------
DROP ICEBERG TABLE RETAIL_DB.GOLD.FACT_SALES_ICE;
