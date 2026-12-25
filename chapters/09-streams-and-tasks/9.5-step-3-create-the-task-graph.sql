-- Root: serverless, checks every 5 minutes, skips when there is nothing new
CREATE OR REPLACE TASK RETAIL_DB.BRONZE.ORDERS_ROOT_TASK
  SCHEDULE = '5 MINUTE'
  USER_TASK_MANAGED_INITIAL_WAREHOUSE_SIZE = 'XSMALL'
  WHEN SYSTEM$STREAM_HAS_DATA('RETAIL_DB.BRONZE.ORDERS_STREAM_FOR_ORDERS')
AS
  SELECT 1;

-- Child 1: upsert orders
CREATE OR REPLACE TASK RETAIL_DB.BRONZE.SILVER_ORDERS_TASK
  WAREHOUSE = TRANSFORM_WH
  AFTER RETAIL_DB.BRONZE.ORDERS_ROOT_TASK
AS
MERGE INTO RETAIL_DB.SILVER.ORDERS t
USING (
  SELECT raw:order_id::NUMBER               AS order_id,
         raw:placed_at::TIMESTAMP_TZ        AS placed_at,
         raw:customer.id::VARCHAR           AS customer_id,
         raw:customer.address.city::VARCHAR AS city,
         raw:channel::VARCHAR               AS channel,
         ARRAY_SIZE(raw:items)              AS item_count,
         OBJECT_DELETE(raw, 'order_id', 'placed_at', 'customer', 'items', 'channel') AS extra_attributes,
         loaded_at
  FROM RETAIL_DB.BRONZE.ORDERS_STREAM_FOR_ORDERS
  QUALIFY ROW_NUMBER() OVER (PARTITION BY raw:order_id ORDER BY loaded_at DESC) = 1
) s
ON t.order_id = s.order_id
WHEN MATCHED THEN UPDATE SET
  placed_at = s.placed_at, customer_id = s.customer_id, city = s.city, channel = s.channel,
  item_count = s.item_count, extra_attributes = s.extra_attributes, loaded_at = s.loaded_at
WHEN NOT MATCHED THEN INSERT
  (order_id, placed_at, customer_id, city, channel, item_count, extra_attributes, loaded_at)
  VALUES (s.order_id, s.placed_at, s.customer_id, s.city, s.channel, s.item_count, s.extra_attributes, s.loaded_at);

-- Child 2: upsert order lines
CREATE OR REPLACE TASK RETAIL_DB.BRONZE.SILVER_LINES_TASK
  WAREHOUSE = TRANSFORM_WH
  AFTER RETAIL_DB.BRONZE.ORDERS_ROOT_TASK
AS
MERGE INTO RETAIL_DB.SILVER.ORDER_LINES t
USING (
  SELECT o.raw:order_id::NUMBER       AS order_id,
         i.index + 1                  AS line_number,
         i.value:sku::VARCHAR         AS sku,
         i.value:qty::NUMBER          AS qty,
         i.value:price::NUMBER(10,2)  AS unit_price,
         i.value:qty::NUMBER * i.value:price::NUMBER(10,2) AS line_amount
  FROM RETAIL_DB.BRONZE.ORDERS_STREAM_FOR_LINES o,
       LATERAL FLATTEN(INPUT => o.raw:items) i
  QUALIFY ROW_NUMBER() OVER (PARTITION BY o.raw:order_id, i.index ORDER BY o.loaded_at DESC) = 1
) s
ON t.order_id = s.order_id AND t.line_number = s.line_number
WHEN MATCHED THEN UPDATE SET sku = s.sku, qty = s.qty, unit_price = s.unit_price, line_amount = s.line_amount
WHEN NOT MATCHED THEN INSERT (order_id, line_number, sku, qty, unit_price, line_amount)
  VALUES (s.order_id, s.line_number, s.sku, s.qty, s.unit_price, s.line_amount);

-- Turn the whole graph on
SELECT SYSTEM$TASK_DEPENDENTS_ENABLE('RETAIL_DB.BRONZE.ORDERS_ROOT_TASK');
