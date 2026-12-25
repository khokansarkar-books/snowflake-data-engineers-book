CREATE OR REPLACE TABLE RETAIL_DB.GOLD.DIM_CUSTOMER (
  customer_key  NUMBER IDENTITY(1,1),
  customer_id   VARCHAR NOT NULL,
  name          VARCHAR,
  city          VARCHAR,
  segment       VARCHAR,
  valid_from    TIMESTAMP_LTZ,
  valid_to      TIMESTAMP_LTZ,
  is_current    BOOLEAN,
  CONSTRAINT pk_dim_customer PRIMARY KEY (customer_key)
);
