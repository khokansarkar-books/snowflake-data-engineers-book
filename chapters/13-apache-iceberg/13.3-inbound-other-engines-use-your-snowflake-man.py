spark = (SparkSession.builder
  .config("spark.sql.catalog.horizon", "org.apache.iceberg.spark.SparkCatalog")
  .config("spark.sql.catalog.horizon.type", "rest")
  .config("spark.sql.catalog.horizon.uri", "<your Horizon Iceberg REST endpoint>")
  .config("spark.sql.catalog.horizon.warehouse", "RETAIL_DB")
  .config("spark.sql.catalog.horizon.header.X-Iceberg-Access-Delegation", "vended-credentials")
  # plus credentials for a Snowflake user, e.g. a programmatic access token
  .getOrCreate())

spark.table("horizon.GOLD.FACT_SALES_ICE").groupBy("SKU").sum("SALES_AMOUNT").show()
