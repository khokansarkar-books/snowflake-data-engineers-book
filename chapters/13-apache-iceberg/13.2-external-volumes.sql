USE ROLE ACCOUNTADMIN;
CREATE EXTERNAL VOLUME RETAIL_LAKE_VOL
  STORAGE_LOCATIONS = (
    ( NAME = 'retail-lake-mumbai'
      STORAGE_PROVIDER = 'S3'
      STORAGE_BASE_URL = 's3://acme-retail-lake/'
      STORAGE_AWS_ROLE_ARN = 'arn:aws:iam::<account_id>:role/snowflake-retail-lake' ));

DESC EXTERNAL VOLUME RETAIL_LAKE_VOL;   -- copy the IAM user ARN and external ID into the role's trust policy
GRANT USAGE ON EXTERNAL VOLUME RETAIL_LAKE_VOL TO ROLE RETAIL_ENGINEER;
