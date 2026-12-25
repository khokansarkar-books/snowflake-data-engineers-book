SELECT
  o.raw:order_id::NUMBER     AS order_id,
  i.index                    AS line_number,
  i.value:sku::VARCHAR       AS sku,
  i.value:qty::NUMBER        AS qty,
  i.value:price::NUMBER(10,2) AS unit_price
FROM RETAIL_DB.BRONZE.ORDERS_JSON_RAW o,
     LATERAL FLATTEN(INPUT => o.raw:items) i;
