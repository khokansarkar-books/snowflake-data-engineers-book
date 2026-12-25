USE ROLE RETAIL_ENGINEER;
USE WAREHOUSE LOAD_WH;

CREATE OR REPLACE TABLE RETAIL_DB.BRONZE.ORDERS_RAW (
  order_id     NUMBER,
  customer_id  VARCHAR,
  order_ts     TIMESTAMP_NTZ,
  amount       NUMBER(12,2),
  city         VARCHAR,
  source_file  VARCHAR,
  loaded_at    TIMESTAMP_LTZ
);
