USE ROLE ANALYST_SOUTH;
USE WAREHOUSE BI_WH;
SELECT * FROM RETAIL_DB.GOLD.CUSTOMERS;
-- One row (Bengaluru), email shown as a****@example.com

USE ROLE RETAIL_ENGINEER;
SELECT * FROM RETAIL_DB.GOLD.CUSTOMERS;
-- No rows: the engineer role has no region mapping and is not RETAIL_ALL_REGIONS
