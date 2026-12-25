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
