SELECT warehouse_name,
       ROUND(SUM(credits_used), 1) AS credits_last_30_days
FROM SNOWFLAKE.ACCOUNT_USAGE.WAREHOUSE_METERING_HISTORY
WHERE start_time >= DATEADD(DAY, -30, CURRENT_TIMESTAMP())
GROUP BY warehouse_name
ORDER BY credits_last_30_days DESC;
