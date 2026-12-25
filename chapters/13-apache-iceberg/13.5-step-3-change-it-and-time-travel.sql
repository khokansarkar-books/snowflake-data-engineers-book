UPDATE RETAIL_DB.GOLD.FACT_SALES_ICE SET quantity = quantity + 1 WHERE order_id = 2001;

SELECT order_id, line_number, quantity
FROM RETAIL_DB.GOLD.FACT_SALES_ICE AT (OFFSET => -60)   -- one minute ago
WHERE order_id = 2001;
