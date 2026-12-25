CREATE ICEBERG TABLE RETAIL_DB.GOLD.FACT_SALES_ICE (
  date_key NUMBER, customer_key NUMBER, order_id NUMBER, line_number NUMBER,
  sku VARCHAR, quantity NUMBER, sales_amount NUMBER(12,2))
  CATALOG         = 'SNOWFLAKE'
  EXTERNAL_VOLUME = 'RETAIL_LAKE_VOL'
  BASE_LOCATION   = 'gold/fact_sales/';
