SELECT OBJECT_CONSTRUCT('id', 1001, 'city', 'Mumbai')  AS obj,
       ARRAY_CONSTRUCT('SKU-1', 'SKU-2')                AS arr,
       PARSE_JSON('{"paid": true}')                     AS v;
