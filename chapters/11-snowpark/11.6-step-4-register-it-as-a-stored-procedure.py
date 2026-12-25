session.sproc.register(
    build_customer_features,
    name="RETAIL_DB.GOLD.BUILD_CUSTOMER_FEATURES",
    is_permanent=True,
    stage_location="@RETAIL_DB.SILVER.CODE_STAGE",
    packages=["snowflake-snowpark-python"],
    replace=True)
