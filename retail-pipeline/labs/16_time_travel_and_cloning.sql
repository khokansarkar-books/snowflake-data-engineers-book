-- ==========================================================================
-- Lab 16.4 - Recover from mistakes and clone an environment
-- Book: "Snowflake for Data Engineers", section 16.4
-- ==========================================================================
-- Step 1 deletes every row of GOLD.FACT_SALES on purpose. Step 2 brings them back.

-- ---------------------------------------------------------------------------
-- Step 1: Make a mistake on purpose
-- ---------------------------------------------------------------------------
USE ROLE RETAIL_ENGINEER;
USE WAREHOUSE TRANSFORM_WH;

SELECT COUNT(*) FROM RETAIL_DB.GOLD.FACT_SALES;        -- note the count
DELETE FROM RETAIL_DB.GOLD.FACT_SALES;                 -- oops: no WHERE clause
SELECT LAST_QUERY_ID();                                -- copy this query ID
SELECT COUNT(*) FROM RETAIL_DB.GOLD.FACT_SALES;        -- 0

-- ---------------------------------------------------------------------------
-- Step 2: Look at the past and restore
-- ---------------------------------------------------------------------------
-- Paste the query ID from Step 1 in place of <delete_query_id>.
SELECT COUNT(*) FROM RETAIL_DB.GOLD.FACT_SALES BEFORE (STATEMENT => '<delete_query_id>');

INSERT INTO RETAIL_DB.GOLD.FACT_SALES
SELECT * FROM RETAIL_DB.GOLD.FACT_SALES BEFORE (STATEMENT => '<delete_query_id>');

SELECT COUNT(*) FROM RETAIL_DB.GOLD.FACT_SALES;        -- back to the original count

-- ---------------------------------------------------------------------------
-- Step 3: Drop and undrop
-- ---------------------------------------------------------------------------
DROP TABLE RETAIL_DB.GOLD.DIM_DATE;
UNDROP TABLE RETAIL_DB.GOLD.DIM_DATE;
SELECT COUNT(*) FROM RETAIL_DB.GOLD.DIM_DATE;

-- ---------------------------------------------------------------------------
-- Step 4: Clone production for development
-- ---------------------------------------------------------------------------
USE ROLE SYSADMIN;
CREATE DATABASE RETAIL_DB_DEV CLONE RETAIL_DB;
GRANT USAGE ON DATABASE RETAIL_DB_DEV TO ROLE RETAIL_ENGINEER;
GRANT USAGE ON ALL SCHEMAS IN DATABASE RETAIL_DB_DEV TO ROLE RETAIL_ENGINEER;
GRANT ALL ON ALL TABLES IN DATABASE RETAIL_DB_DEV TO ROLE RETAIL_ENGINEER;

USE ROLE RETAIL_ENGINEER;
UPDATE RETAIL_DB_DEV.GOLD.FACT_SALES SET sales_amount = sales_amount * 1.1;   -- experiment safely

SELECT SUM(sales_amount) FROM RETAIL_DB.GOLD.FACT_SALES;       -- production unchanged
SELECT SUM(sales_amount) FROM RETAIL_DB_DEV.GOLD.FACT_SALES;   -- dev changed

-- ---------------------------------------------------------------------------
-- Step 5: Clean up
-- ---------------------------------------------------------------------------
USE ROLE SYSADMIN;
DROP DATABASE RETAIL_DB_DEV;
