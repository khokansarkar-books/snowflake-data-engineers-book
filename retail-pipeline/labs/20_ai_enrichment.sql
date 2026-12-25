-- ==========================================================================
-- Lab 20.4 - Enrich reviews with AI and publish a semantic view
-- Book: "Snowflake for Data Engineers", section 20.4
-- ==========================================================================
-- AI functions use Snowflake credits per token. The 5 sample reviews cost very little.

-- ---------------------------------------------------------------------------
-- Step 1: Load sample reviews
-- ---------------------------------------------------------------------------
USE ROLE RETAIL_ENGINEER;
USE WAREHOUSE TRANSFORM_WH;

CREATE OR REPLACE TABLE RETAIL_DB.BRONZE.REVIEWS_RAW (review_id NUMBER, sku VARCHAR, review_text VARCHAR, loaded_at TIMESTAMP_LTZ DEFAULT CURRENT_TIMESTAMP());
INSERT INTO RETAIL_DB.BRONZE.REVIEWS_RAW (review_id, sku, review_text) VALUES
  (1, 'TEA-500', 'Lovely aroma and fresh leaves. Will buy again.'),
  (2, 'MUG-01',  'Arrived with a crack. Packaging was very poor.'),
  (3, 'COF-250', 'Good coffee but far too expensive for the size.'),
  (4, 'TEA-500', 'Delivery took nine days and nobody answered my emails.'),
  (5, 'MUG-01',  'Nice design, keeps tea warm for a long time.');

-- ---------------------------------------------------------------------------
-- Step 2: Enrich incrementally with a dynamic table
-- ---------------------------------------------------------------------------
CREATE OR REPLACE DYNAMIC TABLE RETAIL_DB.SILVER.REVIEWS_ENRICHED
  TARGET_LAG   = '1 hour'
  WAREHOUSE    = TRANSFORM_WH
  REFRESH_MODE = INCREMENTAL
AS
SELECT review_id, sku, review_text, loaded_at,
       AI_CLASSIFY(review_text, ['delivery', 'product quality', 'packaging', 'price', 'support']):labels[0]::STRING AS topic,
       AI_SENTIMENT(review_text) AS sentiment
FROM RETAIL_DB.BRONZE.REVIEWS_RAW;

SELECT review_id, topic, sentiment, review_text FROM RETAIL_DB.SILVER.REVIEWS_ENRICHED ORDER BY review_id;

-- ---------------------------------------------------------------------------
-- Step 3: Summarize across rows
-- ---------------------------------------------------------------------------
SELECT sku, AI_AGG(review_text, 'List the main complaints in one sentence.') AS complaints
FROM RETAIL_DB.SILVER.REVIEWS_ENRICHED
GROUP BY sku;

-- ---------------------------------------------------------------------------
-- Step 4: Publish the semantic view (section 20.2)
-- ---------------------------------------------------------------------------
CREATE OR REPLACE SEMANTIC VIEW RETAIL_DB.GOLD.RETAIL_SALES_SV
  TABLES (
    sales     AS RETAIL_DB.GOLD.FACT_SALES   PRIMARY KEY (order_id, line_number),
    customers AS RETAIL_DB.GOLD.DIM_CUSTOMER PRIMARY KEY (customer_key),
    dates     AS RETAIL_DB.GOLD.DIM_DATE     PRIMARY KEY (date_key)
  )
  RELATIONSHIPS (
    sales (customer_key) REFERENCES customers,
    sales (date_key)     REFERENCES dates
  )
  DIMENSIONS (
    customers.city       AS city          COMMENT = 'City of the customer at order time',
    dates.calendar_date  AS calendar_date,
    dates.month_name     AS month_name
  )
  METRICS (
    sales.revenue     AS SUM(sales_amount)        COMMENT = 'Sales amount in INR, before returns',
    sales.order_count AS COUNT(DISTINCT order_id)
  )
  COMMENT = 'Retail sales for analysts and AI agents';

SELECT * FROM SEMANTIC_VIEW(
  RETAIL_DB.GOLD.RETAIL_SALES_SV
  METRICS    sales.revenue, sales.order_count
  DIMENSIONS customers.city
);

-- ---------------------------------------------------------------------------
-- Step 5: Pair with Snowflake CoCo
-- ---------------------------------------------------------------------------
-- In Snowsight, open CoCo and ask it to add a data metric function to REVIEWS_ENRICHED
-- that counts rows where topic is NULL, scheduled hourly. Review its SQL against section 19.2.

-- ---------------------------------------------------------------------------
-- Step 6: Clean up
-- ---------------------------------------------------------------------------
ALTER DYNAMIC TABLE RETAIL_DB.SILVER.REVIEWS_ENRICHED SUSPEND;
