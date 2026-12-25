USE ROLE RETAIL_ENGINEER;
USE WAREHOUSE TRANSFORM_WH;

SELECT COUNT(*) FROM RETAIL_DB.GOLD.FACT_SALES;        -- note the count
DELETE FROM RETAIL_DB.GOLD.FACT_SALES;                 -- oops: no WHERE clause
SELECT LAST_QUERY_ID();                                -- copy this query ID
SELECT COUNT(*) FROM RETAIL_DB.GOLD.FACT_SALES;        -- 0
