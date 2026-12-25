-- ==========================================================================
-- Lab 19.4 - A GitHub Actions pipeline and quality checks
-- Book: "Snowflake for Data Engineers", section 19.4
-- ==========================================================================
-- The workflows are in ci/. Copy ci/ci.yml and ci/deploy.yml to .github/workflows/ in your own repo.
-- Replace the RSA_PUBLIC_KEY placeholder with your public key.

-- ---------------------------------------------------------------------------
-- Step 1: Create a CI service user
-- ---------------------------------------------------------------------------
USE ROLE USERADMIN;
CREATE ROLE IF NOT EXISTS SVC_CICD_ROLE;
CREATE USER IF NOT EXISTS SVC_CICD
  TYPE = SERVICE
  DEFAULT_ROLE = SVC_CICD_ROLE
  RSA_PUBLIC_KEY = '<public key from: openssl rsa -in key.p8 -pubout>';

USE ROLE SECURITYADMIN;
GRANT ROLE SVC_CICD_ROLE   TO USER SVC_CICD;
GRANT ROLE RETAIL_ENGINEER TO ROLE SVC_CICD_ROLE;
GRANT CREATE DATABASE ON ACCOUNT TO ROLE SVC_CICD_ROLE;   -- needed to create CI clones

-- ---------------------------------------------------------------------------
-- Step 2-3: The pull request and deploy workflows
-- ---------------------------------------------------------------------------
-- See ci/ci.yml and ci/deploy.yml.

-- ---------------------------------------------------------------------------
-- Step 4: Add quality monitoring
-- ---------------------------------------------------------------------------
USE ROLE ACCOUNTADMIN;
GRANT EXECUTE DATA METRIC FUNCTION ON ACCOUNT TO ROLE RETAIL_ENGINEER;
GRANT DATABASE ROLE SNOWFLAKE.DATA_METRIC_USER TO ROLE RETAIL_ENGINEER;
GRANT APPLICATION ROLE SNOWFLAKE.DATA_QUALITY_MONITORING_VIEWER TO ROLE RETAIL_ENGINEER;

-- COMPANION FIX (ERRATA #2): the custom metric is created in the GOVERNANCE schema,
-- which SECURITYADMIN owns with managed access.
USE ROLE SECURITYADMIN;
GRANT CREATE DATA METRIC FUNCTION ON SCHEMA RETAIL_DB.GOVERNANCE TO ROLE RETAIL_ENGINEER;

USE ROLE RETAIL_ENGINEER;
USE WAREHOUSE TRANSFORM_WH;

-- Measure this table every hour
ALTER TABLE RETAIL_DB.GOLD.FACT_SALES SET DATA_METRIC_SCHEDULE = '60 MINUTE';

ALTER TABLE RETAIL_DB.GOLD.FACT_SALES
  ADD DATA METRIC FUNCTION SNOWFLAKE.CORE.NULL_COUNT ON (customer_key);
ALTER TABLE RETAIL_DB.GOLD.FACT_SALES
  ADD DATA METRIC FUNCTION SNOWFLAKE.CORE.ROW_COUNT ON ();

-- A custom rule: no negative sales
CREATE OR REPLACE DATA METRIC FUNCTION RETAIL_DB.GOVERNANCE.NEGATIVE_COUNT(t TABLE(v NUMBER))
  RETURNS NUMBER AS 'SELECT COUNT(*) FROM t WHERE v < 0';
ALTER TABLE RETAIL_DB.GOLD.FACT_SALES
  ADD DATA METRIC FUNCTION RETAIL_DB.GOVERNANCE.NEGATIVE_COUNT ON (sales_amount);

-- After an hour:
SELECT measurement_time, table_name, metric_name, value
FROM SNOWFLAKE.LOCAL.DATA_QUALITY_MONITORING_RESULTS
WHERE table_name = 'FACT_SALES'
ORDER BY measurement_time DESC;

-- ---------------------------------------------------------------------------
-- Step 5: Try it
-- ---------------------------------------------------------------------------
-- Open a pull request with a failing dbt test, watch CI fail, fix it, merge.
