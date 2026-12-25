USE ROLE RETAIL_ENGINEER;
USE WAREHOUSE TRANSFORM_WH;

CREATE OR REPLACE TABLE RETAIL_DB.BRONZE.REVIEWS_RAW (review_id NUMBER, sku VARCHAR, review_text VARCHAR, loaded_at TIMESTAMP_LTZ DEFAULT CURRENT_TIMESTAMP());
INSERT INTO RETAIL_DB.BRONZE.REVIEWS_RAW (review_id, sku, review_text) VALUES
  (1, 'TEA-500', 'Lovely aroma and fresh leaves. Will buy again.'),
  (2, 'MUG-01',  'Arrived with a crack. Packaging was very poor.'),
  (3, 'COF-250', 'Good coffee but far too expensive for the size.'),
  (4, 'TEA-500', 'Delivery took nine days and nobody answered my emails.'),
  (5, 'MUG-01',  'Nice design, keeps tea warm for a long time.');
