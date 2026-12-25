{{ config(
    materialized = 'dynamic_table',
    target_lag   = '10 minutes',
    snowflake_warehouse = 'TRANSFORM_WH'
) }}
SELECT ...
