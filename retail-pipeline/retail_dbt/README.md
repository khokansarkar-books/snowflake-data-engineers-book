# retail_dbt

The dbt project from Chapter 12 (section 12.5). It reads `RETAIL_DB.SILVER` and builds:

| Layer | Model | Materialized |
|---|---|---|
| staging | `stg_orders`, `stg_order_lines`, `stg_customers` | view |
| marts | `fct_sales` (incremental merge), `dim_customer` | table |
| reporting | `daily_sales` | view |

Plus `snapshots/customers_snapshot.yml` (section 12.2), which keeps SCD Type 2 history of customers.

## Run it inside Snowflake

1. Run `labs/03` to `labs/08` first, so the silver tables exist.
2. In Snowsight, open **Projects > Workspaces**, create a workspace from this Git repository
   (or upload this folder), and pick `retail-pipeline/retail_dbt` as the dbt project.
3. Run `dbt build`, then follow `labs/12_dbt_project.sql`.

## Run it from your laptop

```bash
pip install dbt-snowflake
cd retail-pipeline/retail_dbt
# fill in account and user in profiles.yml (or use ~/.dbt/profiles.yml), then:
dbt build --profiles-dir .
```

The `dbt_utils` tests from section 12.4 are commented out in `models/marts/marts.yml`.
To use them, add a `packages.yml` with `dbt-labs/dbt_utils`, run `dbt deps`, and uncomment them.
