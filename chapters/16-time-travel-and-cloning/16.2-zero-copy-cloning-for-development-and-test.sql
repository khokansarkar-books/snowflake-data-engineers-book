-- A full development copy of production, in seconds
CREATE DATABASE RETAIL_DB_DEV CLONE RETAIL_DB;

-- A copy of one schema as it was yesterday morning
CREATE SCHEMA RETAIL_DB.GOLD_CHECK CLONE RETAIL_DB.GOLD
  AT (TIMESTAMP => DATEADD(HOUR, -24, CURRENT_TIMESTAMP()));
