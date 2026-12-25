-- ==========================================================================
-- Lab 15.4 - Govern the retail platform
-- Book: "Snowflake for Data Engineers", section 15.4
-- ==========================================================================
-- Tag-based masking for email and a row access policy by region.
-- Replace <your_user> with your Snowflake user name.

-- ---------------------------------------------------------------------------
-- Step 1: Create a governance schema and sample data
-- ---------------------------------------------------------------------------
USE ROLE SYSADMIN;
CREATE SCHEMA IF NOT EXISTS RETAIL_DB.GOVERNANCE WITH MANAGED ACCESS;
GRANT OWNERSHIP ON SCHEMA RETAIL_DB.GOVERNANCE TO ROLE SECURITYADMIN COPY CURRENT GRANTS;

-- SECURITYADMIN needs to reach the database, run SQL, and apply policies to any table
USE ROLE ACCOUNTADMIN;
GRANT USAGE ON DATABASE RETAIL_DB TO ROLE SECURITYADMIN;
GRANT USAGE ON WAREHOUSE TRANSFORM_WH TO ROLE SECURITYADMIN;
GRANT APPLY MASKING POLICY, APPLY ROW ACCESS POLICY ON ACCOUNT TO ROLE SECURITYADMIN;

USE ROLE RETAIL_ENGINEER;
USE WAREHOUSE TRANSFORM_WH;
CREATE OR REPLACE TABLE RETAIL_DB.GOLD.CUSTOMERS (
  customer_id VARCHAR, name VARCHAR, email VARCHAR, city VARCHAR, region VARCHAR);
INSERT INTO RETAIL_DB.GOLD.CUSTOMERS VALUES
  ('C001', 'Asha Rao',    'asha.rao@example.com',   'Bengaluru', 'SOUTH'),
  ('C002', 'Vikram Shah', 'vikram.s@example.com',   'Delhi',     'NORTH'),
  ('C005', 'Meera Iyer',  'meera.iyer@example.com', 'Pune',      'WEST');

-- ---------------------------------------------------------------------------
-- Step 2: Create the roles for this lab
-- ---------------------------------------------------------------------------
USE ROLE USERADMIN;
CREATE ROLE IF NOT EXISTS RETAIL_PII_READER;
CREATE ROLE IF NOT EXISTS ANALYST_SOUTH;

USE ROLE SECURITYADMIN;
GRANT ROLE RETAIL_ANALYST TO ROLE ANALYST_SOUTH;   -- inherits gold read access
GRANT ROLE ANALYST_SOUTH  TO ROLE SYSADMIN;
GRANT ROLE ANALYST_SOUTH  TO USER <your_user>;

-- COMPANION FIX (ERRATA #2): the row access policy checks RETAIL_ALL_REGIONS, so create it too.
USE ROLE USERADMIN;
CREATE ROLE IF NOT EXISTS RETAIL_ALL_REGIONS;
USE ROLE SECURITYADMIN;
GRANT ROLE RETAIL_ALL_REGIONS TO ROLE SYSADMIN;
-- COMPANION FIX (ERRATA #2): RETAIL_ENGINEER needs USAGE on the governance schema to use its tag.
GRANT USAGE ON SCHEMA RETAIL_DB.GOVERNANCE TO ROLE RETAIL_ENGINEER;

-- ---------------------------------------------------------------------------
-- Step 3: Tag the email column
-- ---------------------------------------------------------------------------
USE ROLE SECURITYADMIN;
CREATE TAG IF NOT EXISTS RETAIL_DB.GOVERNANCE.PII ALLOWED_VALUES 'email', 'phone', 'name';
GRANT APPLY ON TAG RETAIL_DB.GOVERNANCE.PII TO ROLE RETAIL_ENGINEER;

USE ROLE RETAIL_ENGINEER;
ALTER TABLE RETAIL_DB.GOLD.CUSTOMERS MODIFY COLUMN email SET TAG RETAIL_DB.GOVERNANCE.PII = 'email';

-- ---------------------------------------------------------------------------
-- Step 4: Create and attach the policies (section 15.2)
-- ---------------------------------------------------------------------------
USE ROLE SECURITYADMIN;
USE WAREHOUSE TRANSFORM_WH;

CREATE MASKING POLICY RETAIL_DB.GOVERNANCE.MASK_EMAIL AS (val STRING) RETURNS STRING ->
  CASE
    WHEN IS_ROLE_IN_SESSION('RETAIL_PII_READER') THEN val
    ELSE REGEXP_REPLACE(val, '^(.).*@', '\\1****@')
  END;

ALTER TAG RETAIL_DB.GOVERNANCE.PII SET MASKING POLICY RETAIL_DB.GOVERNANCE.MASK_EMAIL;

CREATE ROW ACCESS POLICY RETAIL_DB.GOVERNANCE.REGION_RAP AS (row_region STRING) RETURNS BOOLEAN ->
  IS_ROLE_IN_SESSION('RETAIL_ALL_REGIONS')
  OR EXISTS (SELECT 1 FROM RETAIL_DB.GOVERNANCE.REGION_ACCESS m
             WHERE m.role_name = CURRENT_ROLE() AND m.region = row_region);

CREATE OR REPLACE TABLE RETAIL_DB.GOVERNANCE.REGION_ACCESS (role_name VARCHAR, region VARCHAR);
INSERT INTO RETAIL_DB.GOVERNANCE.REGION_ACCESS VALUES ('ANALYST_SOUTH', 'SOUTH');

ALTER TABLE RETAIL_DB.GOLD.CUSTOMERS
  ADD ROW ACCESS POLICY RETAIL_DB.GOVERNANCE.REGION_RAP ON (region);

-- ---------------------------------------------------------------------------
-- Step 5: Test as different roles
-- ---------------------------------------------------------------------------
USE ROLE ANALYST_SOUTH;
USE WAREHOUSE BI_WH;
SELECT * FROM RETAIL_DB.GOLD.CUSTOMERS;
-- One row (Bengaluru), email shown as a****@example.com

USE ROLE RETAIL_ENGINEER;
SELECT * FROM RETAIL_DB.GOLD.CUSTOMERS;
-- No rows: the engineer role has no region mapping and is not RETAIL_ALL_REGIONS
