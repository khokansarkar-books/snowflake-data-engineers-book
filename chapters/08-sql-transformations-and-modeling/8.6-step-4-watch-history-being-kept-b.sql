SELECT customer_key, customer_id, city, valid_from, valid_to, is_current
FROM RETAIL_DB.GOLD.DIM_CUSTOMER
ORDER BY customer_id, valid_from;
