from snowflake.snowpark import Session

def build_sales_by_city(session: Session) -> str:
    df = (session.table("RETAIL_DB.SILVER.ORDER_LINES")
                 .join(session.table("RETAIL_DB.SILVER.ORDERS"), "ORDER_ID")
                 .group_by("CITY").agg(sum_("LINE_AMOUNT").alias("REVENUE")))
    df.write.save_as_table("RETAIL_DB.GOLD.SALES_BY_CITY", mode="overwrite")
    return f"Wrote {df.count()} rows"

session.sproc.register(build_sales_by_city, name="RETAIL_DB.GOLD.BUILD_SALES_BY_CITY",
                       is_permanent=True, stage_location="@RETAIL_DB.SILVER.CODE_STAGE",
                       replace=True, packages=["snowflake-snowpark-python"])
