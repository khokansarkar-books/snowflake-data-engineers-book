orders = session.table("RETAIL_DB.SILVER.ORDERS")
lines  = session.table("RETAIL_DB.SILVER.ORDER_LINES")

sales_by_city = (
    lines.join(orders, "ORDER_ID")
         .group_by("CITY")
         .agg(sum_("LINE_AMOUNT").alias("REVENUE"),
              count_distinct("ORDER_ID").alias("ORDERS"))
         .filter(col("REVENUE") > 0)
         .sort(col("REVENUE").desc())
)

sales_by_city.show()                                     # action: runs the query
print(sales_by_city.queries["queries"][-1])              # see the SQL Snowpark generated
sales_by_city.write.save_as_table("RETAIL_DB.GOLD.SALES_BY_CITY", mode="overwrite")
