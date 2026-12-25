# After starting a Snowpark Connect session, `spark` is a normal SparkSession
df = spark.read.table("RETAIL_DB.SILVER.ORDER_LINES")
df.groupBy("SKU").sum("LINE_AMOUNT").show()
