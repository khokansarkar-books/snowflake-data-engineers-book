-- models/staging/stg_orders.sql
SELECT
    order_id,
    customer_id,
    placed_at,
    placed_at::DATE AS order_date,
    city,
    channel,
    loaded_at
FROM {{ source('silver', 'orders') }}
