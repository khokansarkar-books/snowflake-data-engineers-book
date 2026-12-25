ALTER TABLE RETAIL_DB.BRONZE.ORDERS_RAW SET ERROR_LOGGING = TRUE;

-- after a load with ON_ERROR = 'CONTINUE'
SELECT error_metadata:error_message::STRING AS error_message,
       error_metadata:details:file_name::STRING AS file_name,
       error_data AS source_record
FROM ERROR_TABLE(RETAIL_DB.BRONZE.ORDERS_RAW)
WHERE error_metadata:service IN ('copy', 'snowpipe');
