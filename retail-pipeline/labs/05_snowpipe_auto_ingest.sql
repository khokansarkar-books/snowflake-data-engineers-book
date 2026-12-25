-- ==========================================================================
-- Lab 5.6 - Auto-ingest orders from S3 with Snowpipe
-- Book: "Snowflake for Data Engineers", section 5.6
-- ==========================================================================
-- Needs an S3 bucket and an IAM role you can edit. Replace <account_id> and the bucket names.
-- Readers without cloud access can read along; nothing later depends on this lab.

-- ---------------------------------------------------------------------------
-- Step 0: Storage integration and external stage (section 4.2)
-- ---------------------------------------------------------------------------
USE ROLE ACCOUNTADMIN;
CREATE STORAGE INTEGRATION S3_RETAIL_INT
  TYPE = EXTERNAL_STAGE
  STORAGE_PROVIDER = 'S3'
  ENABLED = TRUE
  STORAGE_AWS_ROLE_ARN = 'arn:aws:iam::<account_id>:role/snowflake-retail-reader'
  STORAGE_ALLOWED_LOCATIONS = ('s3://acme-retail-landing/');

DESC INTEGRATION S3_RETAIL_INT;  -- copy STORAGE_AWS_IAM_USER_ARN and EXTERNAL_ID into the AWS role's trust policy
GRANT USAGE ON INTEGRATION S3_RETAIL_INT TO ROLE RETAIL_ENGINEER;

USE ROLE RETAIL_ENGINEER;
CREATE STAGE RETAIL_DB.BRONZE.S3_STAGE
  URL = 's3://acme-retail-landing/orders/'
  STORAGE_INTEGRATION = S3_RETAIL_INT
  FILE_FORMAT = RETAIL_DB.BRONZE.CSV_FF;

LIST @RETAIL_DB.BRONZE.S3_STAGE;

-- ---------------------------------------------------------------------------
-- Step 1: Create the pipe
-- ---------------------------------------------------------------------------
USE ROLE RETAIL_ENGINEER;
USE WAREHOUSE LOAD_WH;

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

-- ---------------------------------------------------------------------------
-- Step 2: Connect the bucket to the pipe
-- ---------------------------------------------------------------------------
-- In the S3 console, add an event notification (All object create events) whose
-- destination is the SQS queue shown in notification_channel.
SHOW PIPES LIKE 'ORDERS_PIPE' IN SCHEMA RETAIL_DB.BRONZE;

-- ---------------------------------------------------------------------------
-- Step 3: Drop a file and watch it load
-- ---------------------------------------------------------------------------
-- Upload data/orders_2026_11_16.csv to s3://acme-retail-landing/orders/
SELECT SYSTEM$PIPE_STATUS('RETAIL_DB.BRONZE.ORDERS_PIPE');

SELECT source_file, COUNT(*) AS row_count, MAX(loaded_at) AS loaded_at
FROM RETAIL_DB.BRONZE.ORDERS_RAW
GROUP BY source_file
ORDER BY loaded_at DESC;

-- ---------------------------------------------------------------------------
-- Step 4: Find the failed file
-- ---------------------------------------------------------------------------
SELECT file_name, status, first_error_message
FROM TABLE(RETAIL_DB.INFORMATION_SCHEMA.COPY_HISTORY(
  TABLE_NAME => 'BRONZE.ORDERS_RAW',
  START_TIME => DATEADD(HOUR, -1, CURRENT_TIMESTAMP())));

-- ---------------------------------------------------------------------------
-- Step 5: Pause the pipe when you are done
-- ---------------------------------------------------------------------------
ALTER PIPE RETAIL_DB.BRONZE.ORDERS_PIPE SET PIPE_EXECUTION_PAUSED = TRUE;
