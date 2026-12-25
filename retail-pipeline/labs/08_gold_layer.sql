-- ==========================================================================
-- Lab 8.6 - Build the retail gold layer
-- Book: "Snowflake for Data Engineers", section 8.6
-- ==========================================================================
-- Star schema: DIM_DATE, DIM_CUSTOMER (SCD Type 2), FACT_SALES and the DAILY_SALES view.
-- The SCD2 MERGE already includes the valid_from fix that Step 5 of the book walks you to.

-- ---------------------------------------------------------------------------
-- Step 1: Add a SILVER.CUSTOMERS table
-- ---------------------------------------------------------------------------
USE ROLE RETAIL_ENGINEER;
USE WAREHOUSE TRANSFORM_WH;

CREATE OR REPLACE TABLE RETAIL_DB.SILVER.CUSTOMERS (
  customer_id VARCHAR, name VARCHAR, city VARCHAR, segment VARCHAR);

INSERT INTO RETAIL_DB.SILVER.CUSTOMERS VALUES
  ('C001', 'Asha Rao',     'Mumbai', 'Gold'),
  ('C002', 'Vikram Shah',  'Delhi',  'Silver'),
  ('C005', 'Meera Iyer',   'Pune',   'Silver');

-- ---------------------------------------------------------------------------
-- Step 2: Build DIM_DATE with a generator
-- ---------------------------------------------------------------------------
CREATE OR REPLACE TABLE RETAIL_DB.GOLD.DIM_DATE AS
SELECT
  TO_NUMBER(TO_CHAR(d, 'YYYYMMDD'))  AS date_key,
  d                                  AS calendar_date,
  YEAR(d)                            AS year,
  QUARTER(d)                         AS quarter,
  MONTH(d)                           AS month,
  MONTHNAME(d)                       AS month_name,
  DAYNAME(d)                         AS day_name,
  DAYOFWEEKISO(d) IN (6, 7)          AS is_weekend
FROM (
  SELECT DATEADD(DAY, SEQ4(), '2024-01-01'::DATE) AS d
  FROM TABLE(GENERATOR(ROWCOUNT => 1096))   -- three years of dates
);

-- ---------------------------------------------------------------------------
-- Step 3: Create DIM_CUSTOMER and load it with the SCD2 MERGE (section 8.4)
-- ---------------------------------------------------------------------------
CREATE OR REPLACE TABLE RETAIL_DB.GOLD.DIM_CUSTOMER (
  customer_key  NUMBER IDENTITY(1,1),
  customer_id   VARCHAR NOT NULL,
  name          VARCHAR,
  city          VARCHAR,
  segment       VARCHAR,
  valid_from    TIMESTAMP_LTZ,
  valid_to      TIMESTAMP_LTZ,
  is_current    BOOLEAN,
  CONSTRAINT pk_dim_customer PRIMARY KEY (customer_key)
);

MERGE INTO RETAIL_DB.GOLD.DIM_CUSTOMER d
USING (
  SELECT s.customer_id AS merge_key, s.* FROM RETAIL_DB.SILVER.CUSTOMERS s
  UNION ALL
  SELECT NULL AS merge_key, s.*
  FROM RETAIL_DB.SILVER.CUSTOMERS s
  JOIN RETAIL_DB.GOLD.DIM_CUSTOMER d
    ON s.customer_id = d.customer_id AND d.is_current
  WHERE s.city IS DISTINCT FROM d.city OR s.segment IS DISTINCT FROM d.segment
) src
ON d.customer_id = src.merge_key AND d.is_current
WHEN MATCHED AND (d.city IS DISTINCT FROM src.city OR d.segment IS DISTINCT FROM src.segment) THEN
  UPDATE SET is_current = FALSE, valid_to = CURRENT_TIMESTAMP()
WHEN NOT MATCHED THEN
  INSERT (customer_id, name, city, segment, valid_from, valid_to, is_current)
  VALUES (src.customer_id, src.name, src.city, src.segment,
          IFF(src.merge_key IS NULL, CURRENT_TIMESTAMP(), '1900-01-01'::TIMESTAMP_LTZ),  -- fix from Step 5
          NULL, TRUE);

-- ---------------------------------------------------------------------------
-- Step 4: Watch history being kept
-- ---------------------------------------------------------------------------
UPDATE RETAIL_DB.SILVER.CUSTOMERS SET city = 'Bengaluru' WHERE customer_id = 'C001';

-- Rerun the MERGE:
MERGE INTO RETAIL_DB.GOLD.DIM_CUSTOMER d
USING (
  SELECT s.customer_id AS merge_key, s.* FROM RETAIL_DB.SILVER.CUSTOMERS s
  UNION ALL
  SELECT NULL AS merge_key, s.*
  FROM RETAIL_DB.SILVER.CUSTOMERS s
  JOIN RETAIL_DB.GOLD.DIM_CUSTOMER d
    ON s.customer_id = d.customer_id AND d.is_current
  WHERE s.city IS DISTINCT FROM d.city OR s.segment IS DISTINCT FROM d.segment
) src
ON d.customer_id = src.merge_key AND d.is_current
WHEN MATCHED AND (d.city IS DISTINCT FROM src.city OR d.segment IS DISTINCT FROM src.segment) THEN
  UPDATE SET is_current = FALSE, valid_to = CURRENT_TIMESTAMP()
WHEN NOT MATCHED THEN
  INSERT (customer_id, name, city, segment, valid_from, valid_to, is_current)
  VALUES (src.customer_id, src.name, src.city, src.segment,
          IFF(src.merge_key IS NULL, CURRENT_TIMESTAMP(), '1900-01-01'::TIMESTAMP_LTZ),  -- fix from Step 5
          NULL, TRUE);

SELECT customer_key, customer_id, city, valid_from, valid_to, is_current
FROM RETAIL_DB.GOLD.DIM_CUSTOMER
ORDER BY customer_id, valid_from;
-- C001 now has two rows: Mumbai (closed) and Bengaluru (current)

-- ---------------------------------------------------------------------------
-- Step 5: Build FACT_SALES
-- ---------------------------------------------------------------------------
CREATE OR REPLACE TABLE RETAIL_DB.GOLD.FACT_SALES AS
SELECT
  TO_NUMBER(TO_CHAR(o.placed_at::DATE, 'YYYYMMDD')) AS date_key,
  c.customer_key,
  l.order_id,
  l.line_number,
  l.sku,
  l.qty                AS quantity,
  l.line_amount        AS sales_amount
FROM RETAIL_DB.SILVER.ORDER_LINES l
JOIN RETAIL_DB.SILVER.ORDERS o USING (order_id)
LEFT JOIN RETAIL_DB.GOLD.DIM_CUSTOMER c
  ON  c.customer_id = o.customer_id
  AND o.placed_at >= c.valid_from
  AND (o.placed_at < c.valid_to OR c.valid_to IS NULL);

SELECT COUNT(*) AS lines, COUNT(customer_key) AS lines_with_customer
FROM RETAIL_DB.GOLD.FACT_SALES;   -- 3 and 3: every line finds its customer version

-- ---------------------------------------------------------------------------
-- Step 6: Publish a gold view for analysts
-- ---------------------------------------------------------------------------
CREATE OR REPLACE VIEW RETAIL_DB.GOLD.DAILY_SALES AS
SELECT d.calendar_date, d.day_name, c.city,
       COUNT(DISTINCT f.order_id) AS orders,
       SUM(f.quantity)            AS units,
       SUM(f.sales_amount)        AS revenue
FROM RETAIL_DB.GOLD.FACT_SALES f
JOIN RETAIL_DB.GOLD.DIM_DATE d          USING (date_key)
LEFT JOIN RETAIL_DB.GOLD.DIM_CUSTOMER c USING (customer_key)
GROUP BY ALL;

USE ROLE RETAIL_ANALYST;
USE WAREHOUSE BI_WH;
SELECT * FROM RETAIL_DB.GOLD.DAILY_SALES ORDER BY calendar_date;
