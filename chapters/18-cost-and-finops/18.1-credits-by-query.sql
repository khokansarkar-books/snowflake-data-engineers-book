SELECT q.user_name, q.warehouse_name, LEFT(q.query_text, 80) AS query_start,
       ROUND(SUM(a.credits_attributed_compute), 2) AS credits
FROM SNOWFLAKE.ACCOUNT_USAGE.QUERY_ATTRIBUTION_HISTORY a
JOIN SNOWFLAKE.ACCOUNT_USAGE.QUERY_HISTORY q USING (query_id)
WHERE a.start_time >= DATEADD(DAY, -7, CURRENT_TIMESTAMP())
GROUP BY ALL
ORDER BY credits DESC
LIMIT 20;
