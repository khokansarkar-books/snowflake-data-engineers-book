import modin.pandas as pd
import snowflake.snowpark.modin.plugin  # activates the Snowflake backend

orders = pd.read_snowflake("RETAIL_DB.SILVER.ORDERS")
print(orders.groupby("CITY")["ORDER_ID"].nunique())
