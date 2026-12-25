SELECT * FROM SEMANTIC_VIEW(
  RETAIL_DB.GOLD.RETAIL_SALES_SV
  METRICS    sales.revenue, sales.order_count
  DIMENSIONS customers.city
);
