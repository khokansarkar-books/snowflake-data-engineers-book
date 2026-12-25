-- ==========================================================================
-- Lab 18.4 - Build a cost dashboard and guardrails
-- Book: "Snowflake for Data Engineers", section 18.4
-- ==========================================================================
-- ACCOUNT_USAGE views can lag by up to a few hours, so a new account may show little at first.
-- Replace <your_notification_integration> and <you@example.com> in Step 6.

-- ---------------------------------------------------------------------------
-- Step 1: Give the engineering role access to usage data
-- ---------------------------------------------------------------------------
USE ROLE ACCOUNTADMIN;
GRANT DATABASE ROLE SNOWFLAKE.USAGE_VIEWER TO ROLE RETAIL_ENGINEER;
GRANT EXECUTE ALERT ON ACCOUNT TO ROLE RETAIL_ENGINEER;   -- needed for the alert in Step 6

-- ---------------------------------------------------------------------------
-- Step 2: Add guardrails to every lab warehouse
-- ---------------------------------------------------------------------------
USE ROLE SYSADMIN;
ALTER WAREHOUSE LOAD_WH      SET STATEMENT_TIMEOUT_IN_SECONDS = 3600 AUTO_SUSPEND = 60;
ALTER WAREHOUSE TRANSFORM_WH SET STATEMENT_TIMEOUT_IN_SECONDS = 3600 AUTO_SUSPEND = 60;
ALTER WAREHOUSE BI_WH        SET STATEMENT_TIMEOUT_IN_SECONDS = 900  AUTO_SUSPEND = 300;
ALTER WAREHOUSE LEARN_WH     SET STATEMENT_TIMEOUT_IN_SECONDS = 900  AUTO_SUSPEND = 60;

USE ROLE ACCOUNTADMIN;
CREATE OR REPLACE RESOURCE MONITOR LEARNING_RM
  WITH CREDIT_QUOTA = 20 FREQUENCY = MONTHLY START_TIMESTAMP = IMMEDIATELY
  TRIGGERS ON 80 PERCENT DO NOTIFY
           ON 100 PERCENT DO SUSPEND;
ALTER WAREHOUSE LEARN_WH SET RESOURCE_MONITOR = LEARNING_RM;

-- ---------------------------------------------------------------------------
-- Step 3: Tag warehouses with a cost center (section 18.2)
-- ---------------------------------------------------------------------------
USE ROLE ACCOUNTADMIN;   -- the tag lives in the SECURITYADMIN-owned GOVERNANCE schema from Lab 15.4
CREATE TAG IF NOT EXISTS RETAIL_DB.GOVERNANCE.COST_CENTER;
ALTER WAREHOUSE TRANSFORM_WH SET TAG RETAIL_DB.GOVERNANCE.COST_CENTER = 'retail-data';
ALTER WAREHOUSE LOAD_WH SET TAG RETAIL_DB.GOVERNANCE.COST_CENTER = 'retail-data';
ALTER WAREHOUSE BI_WH   SET TAG RETAIL_DB.GOVERNANCE.COST_CENTER = 'retail-bi';

-- ---------------------------------------------------------------------------
-- Step 4: Create cost views
-- ---------------------------------------------------------------------------
USE ROLE RETAIL_ENGINEER;
CREATE SCHEMA IF NOT EXISTS RETAIL_DB.FINOPS;

CREATE OR REPLACE VIEW RETAIL_DB.FINOPS.DAILY_WAREHOUSE_CREDITS AS
SELECT start_time::DATE AS usage_date, warehouse_name,
       SUM(credits_used) AS credits
FROM SNOWFLAKE.ACCOUNT_USAGE.WAREHOUSE_METERING_HISTORY
WHERE start_time >= DATEADD(DAY, -90, CURRENT_TIMESTAMP())
GROUP BY ALL;

CREATE OR REPLACE VIEW RETAIL_DB.FINOPS.TOP_QUERIES_7D AS
SELECT q.query_id, q.user_name, q.warehouse_name, LEFT(q.query_text, 120) AS query_start,
       a.credits_attributed_compute AS credits
FROM SNOWFLAKE.ACCOUNT_USAGE.QUERY_ATTRIBUTION_HISTORY a
JOIN SNOWFLAKE.ACCOUNT_USAGE.QUERY_HISTORY q USING (query_id)
WHERE a.start_time >= DATEADD(DAY, -7, CURRENT_TIMESTAMP())
QUALIFY ROW_NUMBER() OVER (ORDER BY a.credits_attributed_compute DESC) <= 50;

-- ---------------------------------------------------------------------------
-- Step 5: Chart it
-- ---------------------------------------------------------------------------
-- In Snowsight, build a dashboard on these two queries:
SELECT * FROM RETAIL_DB.FINOPS.DAILY_WAREHOUSE_CREDITS ORDER BY usage_date;
SELECT * FROM RETAIL_DB.FINOPS.TOP_QUERIES_7D ORDER BY credits DESC;

-- ---------------------------------------------------------------------------
-- Step 6: Set an alert
-- ---------------------------------------------------------------------------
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

-- When you finish the lab:
ALTER ALERT RETAIL_DB.FINOPS.CREDIT_SPIKE_ALERT SUSPEND;
