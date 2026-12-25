-- models/marts/fct_sales.sql
{{ config(
    materialized = 'incremental',
    unique_key   = ['order_id', 'line_number'],
    incremental_strategy = 'merge'
) }}

SELECT o.order_id, o.order_date, o.customer_id, l.line_number, l.sku,
       l.qty AS quantity, l.line_amount AS sales_amount, o.loaded_at
FROM {{ ref('stg_orders') }} o
JOIN {{ ref('stg_order_lines') }} l USING (order_id)
{% if is_incremental() %}
WHERE o.loaded_at > (SELECT MAX(loaded_at) FROM {{ this }})
{% endif %}
