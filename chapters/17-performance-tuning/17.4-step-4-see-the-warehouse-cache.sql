SELECT l_returnflag, SUM(l_quantity) FROM lineitem
WHERE l_shipdate >= '1998-01-01' GROUP BY 1;
