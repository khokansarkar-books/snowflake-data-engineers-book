-- ==========================================================================
-- Lab 14.5 - Share gold data with a partner
-- Book: "Snowflake for Data Engineers", section 14.5
-- ==========================================================================
-- Replace <PARTNER_ACCOUNT_LOCATOR> with the consumer's locator, or any made-up value to simulate.

-- ---------------------------------------------------------------------------
-- Step 1: Build the data to share
-- ---------------------------------------------------------------------------
USE ROLE RETAIL_ENGINEER;
USE WAREHOUSE TRANSFORM_WH;

CREATE SCHEMA IF NOT EXISTS RETAIL_DB.SHARED;

CREATE OR REPLACE TABLE RETAIL_DB.GOLD.SALES_BY_SKU AS
SELECT o.placed_at::DATE AS sale_date, o.city, l.sku,
       SUM(l.qty) AS units, SUM(l.line_amount) AS revenue
FROM RETAIL_DB.SILVER.ORDERS o
JOIN RETAIL_DB.SILVER.ORDER_LINES l USING (order_id)
GROUP BY ALL;

CREATE OR REPLACE TABLE RETAIL_DB.SHARED.PARTNER_SKUS (consumer_account VARCHAR, sku VARCHAR);
INSERT INTO RETAIL_DB.SHARED.PARTNER_SKUS VALUES
  ('<PARTNER_ACCOUNT_LOCATOR>', 'TEA-500'),
  ('<PARTNER_ACCOUNT_LOCATOR>', 'COF-250');

-- ---------------------------------------------------------------------------
-- Step 2: Create the secure view (section 14.4)
-- ---------------------------------------------------------------------------
CREATE OR REPLACE SECURE VIEW RETAIL_DB.SHARED.PARTNER_SALES AS
SELECT s.sale_date, s.city, s.sku, s.units, s.revenue
FROM RETAIL_DB.GOLD.SALES_BY_SKU s
JOIN RETAIL_DB.SHARED.PARTNER_SKUS p
  ON s.sku = p.sku
 AND p.consumer_account = CURRENT_ACCOUNT();

-- ---------------------------------------------------------------------------
-- Step 3: Create the share
-- ---------------------------------------------------------------------------
USE ROLE ACCOUNTADMIN;
CREATE SHARE IF NOT EXISTS RETAIL_SALES_SHARE COMMENT = 'Supplier sell-through data';
GRANT USAGE  ON DATABASE RETAIL_DB                  TO SHARE RETAIL_SALES_SHARE;
GRANT USAGE  ON SCHEMA   RETAIL_DB.SHARED           TO SHARE RETAIL_SALES_SHARE;
GRANT SELECT ON VIEW     RETAIL_DB.SHARED.PARTNER_SALES TO SHARE RETAIL_SALES_SHARE;

-- ---------------------------------------------------------------------------
-- Step 4: Test as the partner
-- ---------------------------------------------------------------------------
ALTER SESSION SET SIMULATED_DATA_SHARING_CONSUMER = '<PARTNER_ACCOUNT_LOCATOR>';
SELECT * FROM RETAIL_DB.SHARED.PARTNER_SALES;   -- only TEA-500 and COF-250 rows
ALTER SESSION UNSET SIMULATED_DATA_SHARING_CONSUMER;

-- ---------------------------------------------------------------------------
-- Step 5: Add the consumer, if you have a second account
-- ---------------------------------------------------------------------------
-- In your account:
ALTER SHARE RETAIL_SALES_SHARE ADD ACCOUNTS = <partner_org>.<partner_account>;

-- In the partner account:
CREATE DATABASE SUPPLIER_VIEW FROM SHARE <your_org>.<your_account>.RETAIL_SALES_SHARE;
SELECT * FROM SUPPLIER_VIEW.SHARED.PARTNER_SALES;
