# Errata

Corrections to *Snowflake for Data Engineers*, found while building this repository.

The book files revised on 26 December 2026 (January 2027 edition) include all of these corrections, and the
listings in [`chapters/`](chapters) match that version. If your copy is older, the table tells you what to
change. The lab scripts in [`retail-pipeline/labs`](retail-pipeline/labs) already include every correction.

Found something else? Please [open an issue](https://github.com/khokansarkar-books/snowflake-data-engineers-book/issues/new)
with the section number and what you saw.

| # | Section | Summary | Corrected in |
|---|---|---|---|
| 1 | 3.4, used in 12.5, 14.5, 18.4 | `RETAIL_ENGINEER` cannot create new schemas | Book files of 26 Dec 2026 |
| 2 | 15.4, 18.4, 19.4 | Missing role and grants around the `GOVERNANCE` schema | Book files of 26 Dec 2026 |
| 3 | 12.3, 12.5 | The dbt profile has no `prod` target | Book files of 26 Dec 2026 |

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

`GOVERNANCE` is a managed-access schema owned by `SECURITYADMIN` (section 15.4, Step 1).

- **15.4, Step 2.** The row access policy in 15.2 lets the role `RETAIL_ALL_REGIONS` see every region, but no
  lab created that role. Add `CREATE ROLE IF NOT EXISTS RETAIL_ALL_REGIONS;` (as `USERADMIN`) and
  `GRANT ROLE RETAIL_ALL_REGIONS TO ROLE SYSADMIN;` (as `SECURITYADMIN`).
- **15.4, Step 2.** In Step 3, `RETAIL_ENGINEER` sets the `PII` tag, which needs `USAGE` on the schema that
  holds the tag. Add, as `SECURITYADMIN`: `GRANT USAGE ON SCHEMA RETAIL_DB.GOVERNANCE TO ROLE RETAIL_ENGINEER;`
- **19.4, Step 4.** `RETAIL_ENGINEER` creates the data metric function `RETAIL_DB.GOVERNANCE.NEGATIVE_COUNT`.
  Add, as `ACCOUNTADMIN`: `GRANT CREATE DATA METRIC FUNCTION ON SCHEMA RETAIL_DB.GOVERNANCE TO ROLE RETAIL_ENGINEER;`
- **18.4, Step 3.** The step did not say which role creates the `COST_CENTER` tag in that schema. Run it as `ACCOUNTADMIN`.

## 3. The dbt profile has no prod target

**Sections 12.3 and 12.5.** The nightly task in 12.3 runs `EXECUTE DBT PROJECT ... ARGS = 'build --target prod'`,
but the `profiles.yml` in 12.5 defined only a `dev` target, so dbt stops with an error that the target `prod`
is not found.

**Fix.** Add a `prod` output to `profiles.yml`, as in
[`retail_dbt/profiles.yml`](retail-pipeline/retail_dbt/profiles.yml). It writes to `RETAIL_DB.DBT_PROD`,
which `labs/12_dbt_project.sql` creates.

## Exercise solutions

- **11.6, Step 3.** The book notes that `drop_duplicates` keeps an arbitrary row per customer, and leaves a
  `ROW_NUMBER()` version as an exercise. [`python/customer_features.py`](retail-pipeline/python/customer_features.py)
  has a solution, and `tests/test_customer_features.py` checks that it keeps each customer's latest city.

## Notes

- **4.6, 7.6, 9.5, 10.6**: `PUT` runs from the Snowflake CLI or SnowSQL, not from a Snowsight worksheet.
  Use `retail-pipeline/scripts/upload_sample_data.sh`, or upload the files with the Snowsight stage UI.
- **8.6 Step 5** asks you to edit the MERGE and rerun Steps 3 to 5. The lab script already has the edit.
- **11.3**: the stored-procedure listing uses `sum_`, which the 11.2 listing imports in the same session.
  `python/customer_features.py` imports everything it needs.
