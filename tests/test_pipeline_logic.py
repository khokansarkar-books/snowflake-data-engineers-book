"""Check the numbers the book prints for the retail pipeline, using the sample data.

These tests run the pipeline LOGIC in DuckDB on your laptop: the same joins, de-duplication,
SCD Type 2 MERGE and upserts as Labs 4.6, 7.6, 8.6, 9.5 and 10.6, rewritten in DuckDB SQL.
They prove the sample data gives the results the book shows. They do not prove the
Snowflake syntax runs; for that, run the labs in a Snowflake account.
"""
import pathlib

import duckdb
import pytest

DATA = pathlib.Path(__file__).resolve().parent.parent / "retail-pipeline" / "data"


@pytest.fixture()
def db():
    con = duckdb.connect()
    con.execute("CREATE SCHEMA bronze; CREATE SCHEMA silver; CREATE SCHEMA gold;")
    con.execute("""CREATE TABLE bronze.orders_json_raw (raw JSON, source_file VARCHAR, loaded_at TIMESTAMPTZ)""")
    return con


def load_json(con, name, loaded_at):
    """COPY INTO ORDERS_JSON_RAW: one row per line of the file (section 7.6 Step 2)."""
    for line in (DATA / name).read_text().splitlines():
        if line.strip():
            con.execute("INSERT INTO bronze.orders_json_raw VALUES (?, ?, ?::TIMESTAMPTZ)",
                        [line, name, loaded_at])


SILVER_ORDERS_SRC = """
SELECT (raw->>'order_id')::BIGINT            AS order_id,
       (raw->>'placed_at')::TIMESTAMPTZ       AS placed_at,
       raw->>'$.customer.id'                  AS customer_id,
       raw->>'$.customer.address.city'        AS city,
       raw->>'channel'                        AS channel,
       json_array_length(raw->'items')        AS item_count,
       json_keys(raw)                         AS all_keys,
       loaded_at
FROM {src}
QUALIFY ROW_NUMBER() OVER (PARTITION BY raw->>'order_id' ORDER BY loaded_at DESC) = 1
"""

SILVER_LINES_SRC = """
SELECT (o.raw->>'order_id')::BIGINT                           AS order_id,
       i.idx                                                  AS line_number,
       o.raw->'items'->(i.idx - 1)->>'sku'                    AS sku,
       (o.raw->'items'->(i.idx - 1)->>'qty')::INT             AS qty,
       (o.raw->'items'->(i.idx - 1)->>'price')::DECIMAL(10,2) AS unit_price,
       (o.raw->'items'->(i.idx - 1)->>'qty')::INT
         * (o.raw->'items'->(i.idx - 1)->>'price')::DECIMAL(10,2) AS line_amount
FROM {src} o,
     LATERAL (SELECT UNNEST(range(1, json_array_length(o.raw->'items')::INT + 1)) AS idx) i
QUALIFY ROW_NUMBER() OVER (PARTITION BY o.raw->>'order_id', i.idx ORDER BY o.loaded_at DESC) = 1
"""


def build_silver(con):
    con.execute("CREATE OR REPLACE TABLE silver.orders AS " + SILVER_ORDERS_SRC.format(src="bronze.orders_json_raw"))
    con.execute("CREATE OR REPLACE TABLE silver.order_lines AS " + SILVER_LINES_SRC.format(src="bronze.orders_json_raw"))


# --------------------------------------------------------------------------- Lab 4.6
def test_lab_4_6_csv_load_skips_one_bad_row():
    """CSV_FF: SKIP_HEADER = 1, FIELD_OPTIONALLY_ENCLOSED_BY = '"'; ON_ERROR = 'CONTINUE' skips bad rows."""
    import csv
    from decimal import Decimal, InvalidOperation
    with open(DATA / "orders_2026_11_16.csv", newline="") as f:
        rows = list(csv.DictReader(f))
    assert len(rows) == 5                                   # 5 rows parsed
    bad = []
    for r in rows:
        try:
            Decimal(r["amount"])
        except InvalidOperation:
            bad.append(r["order_id"])
    assert bad == ["1004"]                                  # the not_a_number row
    assert len(rows) - len(bad) == 4                        # 4 loaded
    assert rows[4]["city"] == "Bengaluru, KA"               # quoted comma kept in one field


# --------------------------------------------------------------------------- Lab 7.6
def test_lab_7_6_json_dedup_and_flatten(db):
    load_json(db, "app_orders_2026_11_16.json", "2026-11-16 12:00:00+00")
    assert db.execute("SELECT COUNT(*) FROM bronze.orders_json_raw").fetchone()[0] == 4
    build_silver(db)
    assert db.execute("SELECT COUNT(*) FROM silver.orders").fetchone()[0] == 3
    assert db.execute("SELECT COUNT(*) FROM silver.order_lines").fetchone()[0] == 3
    keys = db.execute("SELECT all_keys FROM silver.orders WHERE order_id = 2003").fetchone()[0]
    assert "coupon" in keys                                 # 2003 keeps its coupon in extra_attributes
    assert db.execute("SELECT item_count FROM silver.orders WHERE order_id = 2003").fetchone()[0] == 0


# --------------------------------------------------------------------------- Lab 8.6
CUSTOMERS = [("C001", "Asha Rao", "Mumbai", "Gold"),
             ("C002", "Vikram Shah", "Delhi", "Silver"),
             ("C005", "Meera Iyer", "Pune", "Silver")]


def scd2_merge(con, fixed: bool):
    valid_from = ("CASE WHEN src.merge_key IS NULL THEN now() ELSE TIMESTAMPTZ '1900-01-01' END"
                  if fixed else "now()")
    con.execute(f"""
    MERGE INTO gold.dim_customer d
    USING (
      SELECT s.customer_id AS merge_key, s.* FROM silver.customers s
      UNION ALL
      SELECT NULL AS merge_key, s.*
      FROM silver.customers s
      JOIN gold.dim_customer d ON s.customer_id = d.customer_id AND d.is_current
      WHERE s.city IS DISTINCT FROM d.city OR s.segment IS DISTINCT FROM d.segment
    ) src
    ON d.customer_id = src.merge_key AND d.is_current
    WHEN MATCHED AND (d.city IS DISTINCT FROM src.city OR d.segment IS DISTINCT FROM src.segment) THEN
      UPDATE SET is_current = FALSE, valid_to = now()
    WHEN NOT MATCHED THEN
      INSERT (customer_key, customer_id, name, city, segment, valid_from, valid_to, is_current)
      VALUES (nextval('ck'), src.customer_id, src.name, src.city, src.segment, {valid_from}, NULL, TRUE)
    """)


FACT_SALES = """
CREATE OR REPLACE TABLE gold.fact_sales AS
SELECT strftime(o.placed_at::DATE, '%Y%m%d')::INT AS date_key, c.customer_key,
       l.order_id, l.line_number, l.sku, l.qty AS quantity, l.line_amount AS sales_amount
FROM silver.order_lines l
JOIN silver.orders o USING (order_id)
LEFT JOIN gold.dim_customer c
  ON  c.customer_id = o.customer_id
  AND o.placed_at >= c.valid_from
  AND (o.placed_at < c.valid_to OR c.valid_to IS NULL)
"""


def build_gold(con, fixed: bool):
    con.execute("CREATE TABLE silver.customers (customer_id VARCHAR, name VARCHAR, city VARCHAR, segment VARCHAR)")
    con.executemany("INSERT INTO silver.customers VALUES (?, ?, ?, ?)", CUSTOMERS)
    con.execute("CREATE SEQUENCE ck START 1")
    con.execute("""CREATE TABLE gold.dim_customer (customer_key BIGINT, customer_id VARCHAR NOT NULL,
                   name VARCHAR, city VARCHAR, segment VARCHAR, valid_from TIMESTAMPTZ,
                   valid_to TIMESTAMPTZ, is_current BOOLEAN)""")
    scd2_merge(con, fixed)


@pytest.mark.parametrize("fixed, expected_with_customer", [(False, 0), (True, 3)])
def test_lab_8_6_fact_sales_finds_customer_only_with_fix(db, fixed, expected_with_customer):
    """Section 8.6 Step 5: without the valid_from fix, customer_key is NULL; with it, every line matches."""
    load_json(db, "app_orders_2026_11_16.json", "2026-11-16 12:00:00+00")
    build_silver(db)
    build_gold(db, fixed)
    db.execute(FACT_SALES)
    total, with_cust = db.execute("SELECT COUNT(*), COUNT(customer_key) FROM gold.fact_sales").fetchone()
    assert total == 3
    assert with_cust == expected_with_customer


def test_lab_8_6_scd2_keeps_history(db):
    load_json(db, "app_orders_2026_11_16.json", "2026-11-16 12:00:00+00")
    build_silver(db)
    build_gold(db, fixed=True)
    db.execute("UPDATE silver.customers SET city = 'Bengaluru' WHERE customer_id = 'C001'")
    scd2_merge(db, fixed=True)
    rows = db.execute("""SELECT city, is_current FROM gold.dim_customer
                         WHERE customer_id = 'C001' ORDER BY valid_from""").fetchall()
    assert rows == [("Mumbai", False), ("Bengaluru", True)]
    assert db.execute("SELECT COUNT(*) FROM gold.dim_customer").fetchone()[0] == 4
    db.execute(FACT_SALES)
    # Orders were placed before the change, so they stay linked to the Mumbai version
    city = db.execute("""SELECT DISTINCT c.city FROM gold.fact_sales f
                         JOIN gold.dim_customer c USING (customer_key) WHERE f.order_id = 2001""").fetchone()[0]
    assert city == "Mumbai"


# --------------------------------------------------------------------------- Lab 9.5
def test_lab_9_5_stream_upserts(db):
    load_json(db, "app_orders_2026_11_16.json", "2026-11-16 12:00:00+00")
    build_silver(db)
    # The append-only stream sees only rows inserted after it was created
    db.execute("CREATE TABLE stream AS SELECT * FROM bronze.orders_json_raw WHERE false")
    for line in (DATA / "app_orders_2026_11_17.json").read_text().splitlines():
        db.execute("INSERT INTO stream VALUES (?, 'app_orders_2026_11_17.json', TIMESTAMPTZ '2026-11-17 12:00:00+00')", [line])
    assert db.execute("SELECT COUNT(*) FROM stream").fetchone()[0] == 2
    db.execute(f"""
    MERGE INTO silver.orders t USING ({SILVER_ORDERS_SRC.format(src='stream')}) s
    ON t.order_id = s.order_id
    WHEN MATCHED THEN UPDATE SET placed_at = s.placed_at, customer_id = s.customer_id, city = s.city,
         channel = s.channel, item_count = s.item_count, all_keys = s.all_keys, loaded_at = s.loaded_at
    WHEN NOT MATCHED THEN INSERT BY NAME""")
    db.execute(f"""
    MERGE INTO silver.order_lines t USING ({SILVER_LINES_SRC.format(src='stream')}) s
    ON t.order_id = s.order_id AND t.line_number = s.line_number
    WHEN MATCHED THEN UPDATE SET sku = s.sku, qty = s.qty, unit_price = s.unit_price, line_amount = s.line_amount
    WHEN NOT MATCHED THEN INSERT BY NAME""")
    ids = [r[0] for r in db.execute("SELECT order_id FROM silver.orders ORDER BY order_id").fetchall()]
    assert ids == [2001, 2002, 2003, 2004]                  # 2004 added
    assert db.execute("SELECT qty FROM silver.order_lines WHERE order_id = 2002").fetchone()[0] == 4


# --------------------------------------------------------------------------- Lab 10.6
def test_lab_10_6_daily_sales(db):
    load_json(db, "app_orders_2026_11_16.json", "2026-11-16 12:00:00+00")
    load_json(db, "app_orders_2026_11_17.json", "2026-11-17 12:00:00+00")
    load_json(db, "app_orders_2026_11_18.json", "2026-11-18 13:00:00+00")
    build_silver(db)
    rows = db.execute("""
        SELECT (o.placed_at AT TIME ZONE 'UTC')::DATE AS sale_date, o.city,
               COUNT(DISTINCT o.order_id) AS orders, SUM(l.qty) AS units, SUM(l.line_amount) AS revenue
        FROM silver.orders o JOIN silver.order_lines l USING (order_id)
        GROUP BY ALL ORDER BY sale_date, city""").fetchall()
    as_text = [(str(d), c, o, int(u), float(r)) for d, c, o, u, r in rows]
    assert as_text == [
        ("2026-11-16", "Mumbai", 1, 3, 899.0),      # 2 x 250 + 1 x 399
        ("2026-11-16", "Pune", 1, 4, 720.0),        # corrected 2002: 4 x 180
        ("2026-11-17", "Bengaluru", 1, 1, 250.0),   # 2004
        ("2026-11-18", "Delhi", 1, 2, 798.0),       # 2005
    ]
