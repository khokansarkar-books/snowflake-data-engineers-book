SELECT COUNT(*), SUM(o_totalprice)
FROM orders
WHERE o_orderdate = '1995-03-15';
