-- From the Snowflake CLI (snow sql), not a Snowsight worksheet
PUT file:///data/orders_2024_*.csv @RETAIL_DB.BRONZE.RAW_STAGE/orders/ AUTO_COMPRESS = TRUE;
