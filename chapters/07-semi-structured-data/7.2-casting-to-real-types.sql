SELECT
  raw:order_id::NUMBER                    AS order_id,
  raw:placed_at::TIMESTAMP_TZ             AS placed_at,
  raw:customer.id::VARCHAR                AS customer_id,
  raw:customer.address.city::VARCHAR      AS city,
  ARRAY_SIZE(raw:items)                   AS item_count
FROM RETAIL_DB.BRONZE.ORDERS_JSON_RAW;
