MERGE INTO target t
USING (
  SELECT * FROM source_stream
  QUALIFY ROW_NUMBER() OVER (PARTITION BY business_key ORDER BY loaded_at DESC) = 1
) s
ON t.business_key = s.business_key
WHEN MATCHED THEN UPDATE SET ...
WHEN NOT MATCHED THEN INSERT ...;
