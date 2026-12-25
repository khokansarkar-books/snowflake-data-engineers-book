CREATE PIPE RETAIL_DB.BRONZE.ORDERS_PIPE
  AUTO_INGEST = TRUE
  COMMENT = 'Loads order files from S3 as they arrive'
AS
COPY INTO RETAIL_DB.BRONZE.ORDERS_RAW (order_id, customer_id, order_ts, amount, city, source_file, loaded_at)
FROM (
  SELECT $1, $2, $3, $4, $5, METADATA$FILENAME, CURRENT_TIMESTAMP()
  FROM @RETAIL_DB.BRONZE.S3_STAGE
)
FILE_FORMAT = (FORMAT_NAME = 'RETAIL_DB.BRONZE.CSV_FF')
ON_ERROR = 'SKIP_FILE';

SHOW PIPES IN SCHEMA RETAIL_DB.BRONZE;  -- copy the notification_channel value
