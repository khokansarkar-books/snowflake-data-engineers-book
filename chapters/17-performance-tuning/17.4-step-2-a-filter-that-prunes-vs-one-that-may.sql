-- A: filter on the raw date column
SELECT SUM(l_extendedprice) FROM lineitem
WHERE l_shipdate BETWEEN '1995-03-01' AND '1995-03-31';

-- B: the same logic, written through a string function
SELECT SUM(l_extendedprice) FROM lineitem
WHERE TO_CHAR(l_shipdate, 'YYYY-MM') = '1995-03';
