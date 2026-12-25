SELECT sku, AI_AGG(review_text, 'List the main complaints in one sentence.') AS complaints
FROM RETAIL_DB.SILVER.REVIEWS_ENRICHED
GROUP BY sku;
