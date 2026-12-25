-- models/staging/stg_customers.sql
SELECT
    customer_id,
    name,
    city,
    segment
FROM {{ source('silver', 'customers') }}
