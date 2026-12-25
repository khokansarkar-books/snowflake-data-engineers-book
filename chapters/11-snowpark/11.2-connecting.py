from snowflake.snowpark import Session
from snowflake.snowpark.functions import col, sum as sum_, count_distinct

session = Session.builder.config("connection_name", "default").create()
session.use_role("RETAIL_ENGINEER")
session.use_warehouse("TRANSFORM_WH")
