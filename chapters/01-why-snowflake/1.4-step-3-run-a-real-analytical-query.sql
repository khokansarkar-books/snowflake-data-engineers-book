-- Revenue by order year and priority
SELECT
    YEAR(o_orderdate)     AS order_year,
    o_orderpriority       AS priority,
    COUNT(*)              AS orders,
    ROUND(SUM(o_totalprice), 2) AS revenue
FROM orders
GROUP BY order_year, priority
ORDER BY order_year, priority;
