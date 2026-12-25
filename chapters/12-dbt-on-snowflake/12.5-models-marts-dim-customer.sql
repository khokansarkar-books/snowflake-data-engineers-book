-- models/marts/dim_customer.sql
SELECT customer_id, name, city, segment
FROM {{ ref('stg_customers') }}
