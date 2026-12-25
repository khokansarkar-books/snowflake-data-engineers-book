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
