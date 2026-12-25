CREATE OR REPLACE DYNAMIC TABLE RETAIL_DB.SILVER.REVIEWS_ENRICHED
  TARGET_LAG   = '1 hour'
  WAREHOUSE    = TRANSFORM_WH
  REFRESH_MODE = INCREMENTAL
AS
SELECT review_id, sku, review_text, loaded_at,
       AI_CLASSIFY(review_text, ['delivery', 'product quality', 'packaging', 'price', 'support']):labels[0]::STRING AS topic,
       AI_SENTIMENT(review_text) AS sentiment
FROM RETAIL_DB.BRONZE.REVIEWS_RAW;

SELECT review_id, topic, sentiment, review_text FROM RETAIL_DB.SILVER.REVIEWS_ENRICHED ORDER BY review_id;
