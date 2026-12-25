-- Every 15 minutes, on a warehouse you choose
CREATE TASK t1 WAREHOUSE = TRANSFORM_WH SCHEDULE = '15 MINUTE' AS ...;

-- Cron syntax, with a time zone: 02:30 India time, every day
CREATE TASK t2 WAREHOUSE = TRANSFORM_WH
  SCHEDULE = 'USING CRON 30 2 * * * Asia/Kolkata' AS ...;
