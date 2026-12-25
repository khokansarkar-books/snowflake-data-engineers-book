-- Who read the email column in the last 30 days?
SELECT ah.user_name, ah.query_start_time, obj.value:"objectName"::STRING AS object_name
FROM SNOWFLAKE.ACCOUNT_USAGE.ACCESS_HISTORY ah,
     LATERAL FLATTEN(ah.base_objects_accessed) obj,
     LATERAL FLATTEN(obj.value:"columns") c
WHERE c.value:"columnName"::STRING = 'EMAIL'
  AND ah.query_start_time > DATEADD(DAY, -30, CURRENT_TIMESTAMP());
