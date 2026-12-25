"""Lab 11.6 - A Python feature pipeline.

Book: "Snowflake for Data Engineers", sections 11.2, 11.3 and 11.6.

Builds RETAIL_DB.GOLD.CUSTOMER_FEATURES (recency, frequency, monetary and latest city
for each customer) with Snowpark, then registers the logic as a stored procedure.

Run labs/11_snowpark_features.sql Step 1 first (it creates the code stage), then:

    pip install -r requirements.txt
    python customer_features.py            # build once and register the procedure
    python customer_features.py --no-register

Connection: uses the "default" connection from your Snowflake CLI config
(~/.snowflake/config.toml or connections.toml), as in section 11.2.
"""
import argparse

from snowflake.snowpark import Session, Window
from snowflake.snowpark.functions import (
    call_function, col, count_distinct, current_date, datediff,
    max as max_, row_number, sum as sum_, udf)
from snowflake.snowpark.types import StringType


# ----------------------------------------------------------------------------
# Section 11.3: a scalar UDF that cleans city names
# ----------------------------------------------------------------------------
def normalize_city(city: str) -> str:
    if city is None:
        return None
    aliases = {"bombay": "Mumbai", "bangalore": "Bengaluru", "new delhi": "Delhi"}
    clean = city.split(",")[0].strip()
    return aliases.get(clean.lower(), clean.title())


def register_udf(session: Session) -> None:
    udf(normalize_city,
        name="RETAIL_DB.SILVER.NORMALIZE_CITY", is_permanent=True,
        stage_location="@RETAIL_DB.SILVER.CODE_STAGE", replace=True,
        input_types=[StringType()], return_type=StringType(),
        session=session)


# ----------------------------------------------------------------------------
# Section 11.6 Step 3: the feature logic
# ----------------------------------------------------------------------------
def build_customer_features(session: Session) -> str:
    orders = session.table("RETAIL_DB.SILVER.ORDERS")
    lines  = session.table("RETAIL_DB.SILVER.ORDER_LINES")

    features = (
        orders.join(lines, "ORDER_ID")
              .group_by("CUSTOMER_ID")
              .agg(max_(col("PLACED_AT").cast("DATE")).alias("LAST_ORDER_DATE"),
                   count_distinct("ORDER_ID").alias("FREQUENCY"),
                   sum_("LINE_AMOUNT").alias("MONETARY"))
              .with_column("RECENCY_DAYS",
                           datediff("day", col("LAST_ORDER_DATE"), current_date()))
    )

    # COMPANION FIX (ERRATA #4): the book sorts and then calls drop_duplicates("CUSTOMER_ID").
    # drop_duplicates does not promise to keep the first row after a sort, so the city could
    # come from any order. A window with ROW_NUMBER keeps the latest order for certain.
    latest = Window.partition_by("CUSTOMER_ID").order_by(col("PLACED_AT").desc())
    latest_city = (orders.select("CUSTOMER_ID",
                                 call_function("RETAIL_DB.SILVER.NORMALIZE_CITY", col("CITY")).alias("CITY"),
                                 row_number().over(latest).alias("RN"))
                         .filter(col("RN") == 1)
                         .drop("RN"))

    result = features.join(latest_city, "CUSTOMER_ID", "left")
    result.write.save_as_table("RETAIL_DB.GOLD.CUSTOMER_FEATURES", mode="overwrite")
    return f"CUSTOMER_FEATURES rebuilt with {result.count()} customers"


# ----------------------------------------------------------------------------
# Section 11.6 Step 4: register it as a stored procedure
# ----------------------------------------------------------------------------
def register_procedure(session: Session) -> None:
    session.sproc.register(
        build_customer_features,
        name="RETAIL_DB.GOLD.BUILD_CUSTOMER_FEATURES",
        is_permanent=True,
        stage_location="@RETAIL_DB.SILVER.CODE_STAGE",
        packages=["snowflake-snowpark-python"],
        replace=True)


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("--connection", default="default", help="Snowflake CLI connection name")
    parser.add_argument("--no-register", action="store_true", help="build only; skip the UDF and procedure")
    args = parser.parse_args()

    # Section 11.2: connecting
    session = Session.builder.config("connection_name", args.connection).create()
    session.use_role("RETAIL_ENGINEER")
    session.use_warehouse("TRANSFORM_WH")

    if not args.no_register:
        register_udf(session)
    session.sql("SELECT RETAIL_DB.SILVER.NORMALIZE_CITY('bangalore, KA') AS city").show()  # Bengaluru

    # Test it locally first: the work still runs in Snowflake
    print(build_customer_features(session))
    session.table("RETAIL_DB.GOLD.CUSTOMER_FEATURES").show()

    if not args.no_register:
        register_procedure(session)
        print("Registered RETAIL_DB.GOLD.BUILD_CUSTOMER_FEATURES; continue with labs/11 Step 4.")
    session.close()


if __name__ == "__main__":
    main()
