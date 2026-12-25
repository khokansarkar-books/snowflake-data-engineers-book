"""Lab 11.6: run the Snowpark feature logic in Snowpark local testing mode (no account needed)."""
import datetime as dt
import pathlib
import sys

import pytest

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent.parent / "retail-pipeline" / "python"))
snowpark = pytest.importorskip("snowflake.snowpark")

import customer_features as cf  # noqa: E402
from snowflake.snowpark import Session  # noqa: E402
from snowflake.snowpark.types import StringType  # noqa: E402


def test_normalize_city():
    assert cf.normalize_city("Bangalore, KA") == "Bengaluru"     # section 11.3
    assert cf.normalize_city("bombay") == "Mumbai"
    assert cf.normalize_city("  pune ") == "Pune"
    assert cf.normalize_city(None) is None


def test_build_customer_features_keeps_latest_city():
    s = Session.builder.config("local_testing", True).create()
    s.create_dataframe(
        [(2001, dt.datetime(2026, 11, 16, 9, 15), "C001", "Mumbai"),
         (2002, dt.datetime(2026, 11, 16, 10, 2), "C005", "Pune"),
         (2004, dt.datetime(2026, 11, 17, 8, 30), "C001", "bangalore, KA")],
        schema=["ORDER_ID", "PLACED_AT", "CUSTOMER_ID", "CITY"]).write.save_as_table("RETAIL_DB.SILVER.ORDERS")
    s.create_dataframe(
        [(2001, 1, 500.0), (2001, 2, 399.0), (2002, 1, 720.0), (2004, 1, 250.0)],
        schema=["ORDER_ID", "LINE_NUMBER", "LINE_AMOUNT"]).write.save_as_table("RETAIL_DB.SILVER.ORDER_LINES")
    s.udf.register(cf.normalize_city, name="RETAIL_DB.SILVER.NORMALIZE_CITY",
                   input_types=[StringType()], return_type=StringType())

    assert cf.build_customer_features(s) == "CUSTOMER_FEATURES rebuilt with 2 customers"
    rows = {r["CUSTOMER_ID"]: r for r in s.table("RETAIL_DB.GOLD.CUSTOMER_FEATURES").collect()}
    assert rows["C001"]["FREQUENCY"] == 2
    assert float(rows["C001"]["MONETARY"]) == 1149.0
    assert rows["C001"]["CITY"] == "Bengaluru"      # latest order's city, cleaned by the UDF
    assert rows["C005"]["CITY"] == "Pune"
