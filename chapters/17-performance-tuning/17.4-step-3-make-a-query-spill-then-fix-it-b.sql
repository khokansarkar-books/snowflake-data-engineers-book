-- Fix 1: ask for what you need
SELECT l_orderkey, l_partkey, l_extendedprice
FROM lineitem
ORDER BY l_extendedprice DESC
LIMIT 100;

-- Fix 2: more memory, for work that truly needs the full sort
ALTER WAREHOUSE LEARN_WH SET WAREHOUSE_SIZE = 'MEDIUM';
-- rerun the original query, compare spilling and time, then size back down
ALTER WAREHOUSE LEARN_WH SET WAREHOUSE_SIZE = 'XSMALL';
