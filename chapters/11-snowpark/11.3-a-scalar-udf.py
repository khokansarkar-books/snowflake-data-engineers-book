from snowflake.snowpark.functions import udf
from snowflake.snowpark.types import StringType

@udf(name="RETAIL_DB.SILVER.NORMALIZE_CITY", is_permanent=True,
     stage_location="@RETAIL_DB.SILVER.CODE_STAGE", replace=True,
     input_types=[StringType()], return_type=StringType())
def normalize_city(city: str) -> str:
    if city is None:
        return None
    aliases = {"bombay": "Mumbai", "bangalore": "Bengaluru", "new delhi": "Delhi"}
    clean = city.split(",")[0].strip()
    return aliases.get(clean.lower(), clean.title())
