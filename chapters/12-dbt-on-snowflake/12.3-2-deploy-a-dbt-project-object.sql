-- From a Git repository stage, a workspace or another stage
CREATE OR REPLACE DBT PROJECT RETAIL_DB.GOLD.RETAIL_DBT
  FROM '@RETAIL_DB.GOLD.RETAIL_DBT_REPO/branches/main';
