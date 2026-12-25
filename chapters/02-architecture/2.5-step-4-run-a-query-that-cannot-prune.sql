SELECT COUNT(*), SUM(o_totalprice)
FROM orders
WHERE o_comment LIKE '%special%';
