# Errata

Corrections to *Snowflake for Data Engineers* (January 2027 edition), found while building this
repository. The listings in [`chapters/`](chapters) stay exactly as printed. The runnable scripts in
[`retail-pipeline/`](retail-pipeline) include the fixes, each marked `-- COMPANION FIX (ERRATA #n)`.

Found something else? Please [open an issue](https://github.com/khokansarkar-books/snowflake-data-engineers-book/issues/new) with the section number and what you saw.

| # | Section | Summary | Fixed in |
|---|---|---|---|
| 1 | 3.4, used in 12.5, 14.5, 18.4 | `RETAIL_ENGINEER` cannot create new schemas | `labs/03_setup_environment.sql` |
| 2 | 15.4, used in 18.4, 19.4 | Missing role and grants around the `GOVERNANCE` schema | `labs/15_governance.sql`, `labs/19_cicd_and_quality.sql` |
| 3 | 12.3, 12.5 | The dbt profile has no `prod` target | `retail_dbt/profiles.yml`, `labs/12_dbt_project.sql` |
| 4 | 11.6 Step 3 | The latest city per customer is not guaranteed | `python/customer_features.py` |

## 1. RETAIL_ENGINEER cannot create new schemas

**Section 3.4, Step 5.** The grants give `RETAIL_ENGINEER` `USAGE` on `RETAIL_DB` and `ALL` on the three
layer schemas. Later labs then have that role run `CREATE SCHEMA IF NOT EXISTS` for `RETAIL_DB.DBT_MARTS`
(12.5), `RETAIL_DB.SHARED` (14.5) and `RETAIL_DB.FINOPS` (18.4). Creating a schema needs the
`CREATE SCHEMA` privilege on the database, so those statements fail with an insufficient-privileges error.

**Fix.** Add this line to Step 5:

```sql
GRANT CREATE SCHEMA ON DATABASE RETAIL_DB TO ROLE RETAIL_ENGINEER;
```

## 2. Missing role and grants around the GOVERNANCE schema

**Section 15.4.** `GOVERNANCE` is a managed-access schema owned by `SECURITYADMIN`. Three things are missing:

- The row access policy in 15.2 lets the role `RETAIL_ALL_REGIONS` see every region, but no lab creates
  that role. Create it in Step 2 (`CREATE ROLE IF NOT EXISTS RETAIL_ALL_REGIONS;` as `USERADMIN`).
- In Step 3, `RETAIL_ENGINEER` sets the `PII` tag on a column. Using an object in a schema needs `USAGE`
  on that schema, which the role does not have. Add, as `SECURITYADMIN`:
  `GRANT USAGE ON SCHEMA RETAIL_DB.GOVERNANCE TO ROLE RETAIL_ENGINEER;`
- **Section 19.4, Step 4** creates the custom data metric function `RETAIL_DB.GOVERNANCE.NEGATIVE_COUNT` as
  `RETAIL_ENGINEER`, which cannot create objects in that schema. Add, as `SECURITYADMIN`:
  `GRANT CREATE DATA METRIC FUNCTION ON SCHEMA RETAIL_DB.GOVERNANCE TO ROLE RETAIL_ENGINEER;`

**Section 18.4, Step 3** does not say which role creates the `COST_CENTER` tag in the same schema.
The script runs it as `ACCOUNTADMIN`.

## 3. The dbt profile has no prod target

**Sections 12.3 and 12.5.** The nightly task in 12.3 runs `EXECUTE DBT PROJECT ... ARGS = 'build --target prod'`,
but the `profiles.yml` printed in 12.5 defines only a `dev` target, so dbt stops with an error that the
target `prod` is not found.

**Fix.** Add a `prod` output to `profiles.yml`. The repository's version writes to `RETAIL_DB.DBT_PROD`,
and `labs/12_dbt_project.sql` creates that schema.

## 4. The latest city per customer is not guaranteed

**Section 11.6, Step 3.** `latest_city` sorts orders by `PLACED_AT` descending and then calls
`drop_duplicates("CUSTOMER_ID")`. In Snowpark, `drop_duplicates` keeps one row per key using its own
`ROW_NUMBER()` window ordered by the key columns, so the sort before it has no effect, and the city can
come from any of the customer's orders.

**Fix.** Rank the orders in a window and keep the first:

```python
from snowflake.snowpark import Window
from snowflake.snowpark.functions import row_number

latest = Window.partition_by("CUSTOMER_ID").order_by(col("PLACED_AT").desc())
latest_city = (orders.select("CUSTOMER_ID",
                             call_function("RETAIL_DB.SILVER.NORMALIZE_CITY", col("CITY")).alias("CITY"),
                             row_number().over(latest).alias("RN"))
                     .filter(col("RN") == 1)
                     .drop("RN"))
```

## Notes (not errors)

- **11.3**: the stored-procedure listing uses `sum_`, which the 11.2 listing imports in the same session.
  `python/customer_features.py` imports everything it needs.
- **4.6, 7.6, 9.5, 10.6**: `PUT` runs from the Snowflake CLI or SnowSQL, not from a Snowsight worksheet.
  Use `retail-pipeline/scripts/upload_sample_data.sh`, or upload the files with the Snowsight stage UI.
- **8.6 Step 5** asks you to edit the MERGE and rerun Steps 3 to 5. The lab script already has the edit.
