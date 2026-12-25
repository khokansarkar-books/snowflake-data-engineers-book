-- models/staging/stg_order_lines.sql
SELECT
    order_id,
    line_number,
    sku,
    qty,
    unit_price,
    line_amount
FROM {{ source('silver', 'order_lines') }}
