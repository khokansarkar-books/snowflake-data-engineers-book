# The retail pipeline

The book builds one project from Chapter 3 to Chapter 20: a small online retailer's data platform
on Snowflake. Order files land in **BRONZE**, are cleaned into **SILVER**, and become a star schema
in **GOLD** that analysts, partners and AI agents use. Each chapter adds one piece.

This folder has everything you need to build it yourself.

| Folder | What is in it |
|---|---|
| [`labs/`](labs) | One SQL script per hands-on section, in book order, runnable top to bottom |
| [`data/`](data) | The sample order files the labs load |
| [`python/`](python) | The Snowpark feature pipeline from Chapter 11 |
| [`retail_dbt/`](retail_dbt) | The dbt project from Chapter 12 |
| [`pipelines/`](pipelines) | The repeatable silver and gold builds that the CI workflow applies |
| [`ci/`](ci) | The GitHub Actions workflows from Chapter 19 |
| [`scripts/`](scripts) | A helper that uploads the sample files to your stage |

## Before you start

- A Snowflake account (a free trial works for every lab except 5.6 and 13.5, which need an AWS S3 bucket).
- A role that can use `ACCOUNTADMIN`, `SYSADMIN`, `SECURITYADMIN` and `USERADMIN`, for the setup steps.
- The [Snowflake CLI](https://docs.snowflake.com/en/developer-guide/snowflake-cli/index) (`snow`), for uploading files.
- Python 3.10 or later, for Chapter 11.

Replace placeholders such as `<your_user>` and `<account_id>` before you run a script.

## The labs

| Lab | Script | Builds | Needs |
|---|---|---|---|
| 3.4 | [`03_setup_environment.sql`](labs/03_setup_environment.sql) | Roles, warehouses, `RETAIL_DB` with BRONZE, SILVER, GOLD | Admin roles |
| 4.6 | [`04_batch_loading.sql`](labs/04_batch_loading.sql) | `BRONZE.ORDERS_RAW` from a CSV, bad rows in an error table | `data/orders_2026_11_16.csv` |
| 5.6 | [`05_snowpipe_auto_ingest.sql`](labs/05_snowpipe_auto_ingest.sql) | Snowpipe auto-ingest from S3 | An S3 bucket |
| 7.6 | [`07_semi_structured_json.sql`](labs/07_semi_structured_json.sql) | `SILVER.ORDERS` and `SILVER.ORDER_LINES` from JSON | `data/app_orders_2026_11_16.json` |
| 8.6 | [`08_gold_layer.sql`](labs/08_gold_layer.sql) | `DIM_DATE`, `DIM_CUSTOMER` (SCD Type 2), `FACT_SALES`, `DAILY_SALES` | Lab 7.6 |
| 9.5 | [`09_streams_and_tasks.sql`](labs/09_streams_and_tasks.sql) | Streams and a task graph that upsert SILVER | `data/app_orders_2026_11_17.json` |
| 10.6 | [`10_dynamic_tables.sql`](labs/10_dynamic_tables.sql) | The same pipeline as dynamic tables | `data/app_orders_2026_11_18.json` |
| 11.6 | [`11_snowpark_features.sql`](labs/11_snowpark_features.sql) + [`python/`](python) | `GOLD.CUSTOMER_FEATURES` with Snowpark | Python |
| 12.5 | [`12_dbt_project.sql`](labs/12_dbt_project.sql) + [`retail_dbt/`](retail_dbt) | The dbt models, tests and a nightly run | Lab 8.6 |
| 13.5 | [`13_iceberg.sql`](labs/13_iceberg.sql) | `GOLD.FACT_SALES_ICE` as an Iceberg table | An S3 bucket |
| 14.5 | [`14_data_sharing.sql`](labs/14_data_sharing.sql) | A secure share for a supplier | Lab 8.6 |
| 15.4 | [`15_governance.sql`](labs/15_governance.sql) | Tag-based masking and row access by region | Lab 3.4 |
| 16.4 | [`16_time_travel_and_cloning.sql`](labs/16_time_travel_and_cloning.sql) | Undo a delete, undrop, a zero-copy dev clone | Lab 8.6 |
| 18.4 | [`18_cost_and_finops.sql`](labs/18_cost_and_finops.sql) | Guardrails, cost views and a credit alert | Lab 15.4 (for the tag schema) |
| 19.4 | [`19_cicd_and_quality.sql`](labs/19_cicd_and_quality.sql) + [`ci/`](ci) | A CI service user, workflows and data metric functions | A GitHub repository |
| 20.4 | [`20_ai_enrichment.sql`](labs/20_ai_enrichment.sql) | AI-enriched reviews and a semantic view | Lab 8.6 |
| - | [`99_teardown.sql`](labs/99_teardown.sql) | Removes everything | - |

Chapters 1, 2, 6 and 17 use Snowflake's own sample data rather than the retail project. Their
listings are in [`chapters/`](../chapters).

## Quick start

```bash
# 1. In Snowsight, run labs/03_setup_environment.sql (after replacing <your_user>)
# 2. Upload the sample files
./retail-pipeline/scripts/upload_sample_data.sh
# 3. Run labs/04, 07 and 08 in order. You now have a working gold layer:
#    SELECT * FROM RETAIL_DB.GOLD.DAILY_SALES ORDER BY calendar_date;
```

## What the sample data should give you

These are the numbers the book shows. The tests in [`tests/`](../tests) check them on every change.

| After | Check | Expected |
|---|---|---|
| Lab 4.6 | Rows in `BRONZE.ORDERS_RAW` | 4 (order 1004 is rejected) |
| Lab 7.6 | Rows in `BRONZE.ORDERS_JSON_RAW` / `SILVER.ORDERS` / `SILVER.ORDER_LINES` | 4 / 3 / 3 |
| Lab 8.6 | Rows in `FACT_SALES` with a `customer_key` | 3 of 3 |
| Lab 8.6 | Versions of customer C001 in `DIM_CUSTOMER` | 2 (Mumbai closed, Bengaluru current) |
| Lab 9.5 | Orders in `SILVER.ORDERS` / quantity on order 2002 | 2001 to 2004 / 4 |
| Lab 10.6 | Rows in `GOLD.DAILY_SALES_DT` | 4 days and cities, revenue 899, 720, 250 and 798 |

## Corrections

The labs include three small corrections found while building this repository. They are in the book
files revised on 26 December 2026. [ERRATA.md](../ERRATA.md) explains each one for readers with older copies.
