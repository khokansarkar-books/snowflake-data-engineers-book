USE ROLE RETAIL_ENGINEER;
USE WAREHOUSE TRANSFORM_WH;

CREATE OR REPLACE TABLE RETAIL_DB.SILVER.CUSTOMERS (
  customer_id VARCHAR, name VARCHAR, city VARCHAR, segment VARCHAR);

INSERT INTO RETAIL_DB.SILVER.CUSTOMERS VALUES
  ('C001', 'Asha Rao',     'Mumbai', 'Gold'),
  ('C002', 'Vikram Shah',  'Delhi',  'Silver'),
  ('C005', 'Meera Iyer',   'Pune',   'Silver');
