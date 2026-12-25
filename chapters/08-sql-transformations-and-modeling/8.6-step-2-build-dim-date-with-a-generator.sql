CREATE OR REPLACE TABLE RETAIL_DB.GOLD.DIM_DATE AS
SELECT
  TO_NUMBER(TO_CHAR(d, 'YYYYMMDD'))  AS date_key,
  d                                  AS calendar_date,
  YEAR(d)                            AS year,
  QUARTER(d)                         AS quarter,
  MONTH(d)                           AS month,
  MONTHNAME(d)                       AS month_name,
  DAYNAME(d)                         AS day_name,
  DAYOFWEEKISO(d) IN (6, 7)          AS is_weekend
FROM (
  SELECT DATEADD(DAY, SEQ4(), '2024-01-01'::DATE) AS d
  FROM TABLE(GENERATOR(ROWCOUNT => 1096))   -- three years of dates
);
