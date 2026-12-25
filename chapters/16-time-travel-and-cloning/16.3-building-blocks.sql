-- In the primary account (Mumbai)
CREATE FAILOVER GROUP RETAIL_FG
  OBJECT_TYPES = DATABASES, ROLES, USERS, WAREHOUSES
  ALLOWED_DATABASES = RETAIL_DB
  ALLOWED_ACCOUNTS  = acme.retail_dr_singapore
  REPLICATION_SCHEDULE = '10 MINUTE';

-- In the secondary account (Singapore)
CREATE FAILOVER GROUP RETAIL_FG AS REPLICA OF acme.retail_prod_mumbai.RETAIL_FG;

-- During a real outage, in the secondary account
ALTER FAILOVER GROUP RETAIL_FG PRIMARY;
