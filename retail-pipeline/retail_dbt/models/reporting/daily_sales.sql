-- models/reporting/daily_sales.sql
{{ config(materialized='view') }}
SELECT f.order_date, c.city,
       COUNT(DISTINCT f.order_id) AS orders,
       SUM(f.sales_amount)        AS revenue
FROM {{ ref('fct_sales') }} f
LEFT JOIN {{ ref('dim_customer') }} c USING (customer_id)
GROUP BY ALL
