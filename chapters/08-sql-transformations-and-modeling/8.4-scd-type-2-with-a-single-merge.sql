MERGE INTO RETAIL_DB.GOLD.DIM_CUSTOMER d
USING (
  SELECT s.customer_id AS merge_key, s.* FROM RETAIL_DB.SILVER.CUSTOMERS s
  UNION ALL
  SELECT NULL AS merge_key, s.*
  FROM RETAIL_DB.SILVER.CUSTOMERS s
  JOIN RETAIL_DB.GOLD.DIM_CUSTOMER d
    ON s.customer_id = d.customer_id AND d.is_current
  WHERE s.city IS DISTINCT FROM d.city OR s.segment IS DISTINCT FROM d.segment
) src
ON d.customer_id = src.merge_key AND d.is_current
WHEN MATCHED AND (d.city IS DISTINCT FROM src.city OR d.segment IS DISTINCT FROM src.segment) THEN
  UPDATE SET is_current = FALSE, valid_to = CURRENT_TIMESTAMP()
WHEN NOT MATCHED THEN
  INSERT (customer_id, name, city, segment, valid_from, valid_to, is_current)
  VALUES (src.customer_id, src.name, src.city, src.segment, CURRENT_TIMESTAMP(), NULL, TRUE);
