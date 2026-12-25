from snowflake.snowpark import Session
from snowflake.snowpark.functions import (
    col, call_function, count_distinct, sum as sum_, max as max_,
    datediff, current_date)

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

    latest_city = (orders.select("CUSTOMER_ID",
                                 call_function("RETAIL_DB.SILVER.NORMALIZE_CITY", col("CITY")).alias("CITY"),
                                 "PLACED_AT")
                         .sort(col("PLACED_AT").desc())
                         .drop_duplicates("CUSTOMER_ID")
                         .drop("PLACED_AT"))

    result = features.join(latest_city, "CUSTOMER_ID", "left")
    result.write.save_as_table("RETAIL_DB.GOLD.CUSTOMER_FEATURES", mode="overwrite")
    return f"CUSTOMER_FEATURES rebuilt with {result.count()} customers"

# Test it locally first: the work still runs in Snowflake
print(build_customer_features(session))
session.table("RETAIL_DB.GOLD.CUSTOMER_FEATURES").show()
