SELECT review_id,
       AI_CLASSIFY(review_text, ['delivery', 'product quality', 'price', 'support']):labels[0]::STRING AS topic,
       AI_SENTIMENT(review_text)                                                              AS sentiment
FROM RETAIL_DB.BRONZE.REVIEWS_RAW;
