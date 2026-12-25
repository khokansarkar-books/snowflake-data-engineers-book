CREATE OR REPLACE ALERT RETAIL_DB.FINOPS.CREDIT_SPIKE_ALERT
  WAREHOUSE = BI_WH
  SCHEDULE  = 'USING CRON 0 9 * * * Asia/Kolkata'
  IF (EXISTS (
    WITH d AS (SELECT usage_date, SUM(credits) AS c
               FROM RETAIL_DB.FINOPS.DAILY_WAREHOUSE_CREDITS GROUP BY usage_date)
    SELECT 1 FROM d
    WHERE usage_date = CURRENT_DATE() - 1
      AND c > 2 * (SELECT AVG(c) FROM d WHERE usage_date >= CURRENT_DATE() - 30)))
  THEN
    CALL SYSTEM$SEND_EMAIL('<your_notification_integration>', '<you@example.com>',
      'Snowflake credit spike', 'Yesterday used more than twice the 30-day average.');

ALTER ALERT RETAIL_DB.FINOPS.CREDIT_SPIKE_ALERT RESUME;
