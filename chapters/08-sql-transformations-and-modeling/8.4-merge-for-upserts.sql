MERGE INTO RETAIL_DB.GOLD.DIM_PRODUCT t
USING RETAIL_DB.SILVER.PRODUCTS s
  ON t.sku = s.sku
WHEN MATCHED AND (t.name IS DISTINCT FROM s.name OR t.category IS DISTINCT FROM s.category) THEN
  UPDATE SET name = s.name, category = s.category, updated_at = CURRENT_TIMESTAMP()
WHEN NOT MATCHED THEN
  INSERT (sku, name, category, updated_at)
  VALUES (s.sku, s.name, s.category, CURRENT_TIMESTAMP());
