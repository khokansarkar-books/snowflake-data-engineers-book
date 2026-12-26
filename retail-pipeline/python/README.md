# Snowpark feature pipeline (Chapter 11)

`customer_features.py` is Lab 11.6 as one runnable file: it registers the `NORMALIZE_CITY` UDF
(section 11.3), builds `RETAIL_DB.GOLD.CUSTOMER_FEATURES` with recency, frequency, monetary value
and latest city for each customer, and registers the logic as the stored procedure
`RETAIL_DB.GOLD.BUILD_CUSTOMER_FEATURES`.

```bash
pip install -r requirements.txt
snow connection add          # once, if you have no "default" connection yet
python customer_features.py
```

Run Step 1 of [`labs/11_snowpark_features.sql`](../labs/11_snowpark_features.sql) first (it creates the
code stage), and Steps 4 and 5 afterwards (call and schedule the procedure).

The latest-city logic uses `ROW_NUMBER()`, the exercise the book suggests at the end of Step 3.
`tests/test_customer_features.py` runs this logic in Snowpark local testing mode, without an account.
