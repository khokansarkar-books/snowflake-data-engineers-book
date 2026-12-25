SELECT name, state, refresh_action, refresh_trigger,
       data_timestamp, refresh_end_time, state_message
FROM TABLE(RETAIL_DB.INFORMATION_SCHEMA.DYNAMIC_TABLE_REFRESH_HISTORY())
ORDER BY refresh_end_time DESC
LIMIT 20;
