ALTER TABLE RETAIL_DB.BRONZE.ORDERS_RAW SET ERROR_LOGGING = TRUE;
TRUNCATE TABLE RETAIL_DB.BRONZE.ORDERS_RAW;

-- Run the Step 5 COPY again, then:
SELECT error_metadata:error_message::STRING AS error_message,
       error_data AS source_record
FROM ERROR_TABLE(RETAIL_DB.BRONZE.ORDERS_RAW)
WHERE error_metadata:service = 'copy';
