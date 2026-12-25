-- models/marts/fct_sales.sql
SELECT
    o.order_id, o.order_date, o.customer_id, l.line_number, l.sku,
    l.qty AS quantity, l.line_amount AS sales_amount
FROM {{ ref('stg_orders') }} o
JOIN {{ ref('stg_order_lines') }} l USING (order_id)
