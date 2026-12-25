"""Static checks on every file in the repository: they parse, the index is complete, no secrets."""
import json
import pathlib
import py_compile
import re

import pytest
import sqlglot
import yaml

ROOT = pathlib.Path(__file__).resolve().parent.parent
CHAPTERS = ROOT / "chapters"
PROJECT = ROOT / "retail-pipeline"

# Valid Snowflake syntax that the sqlglot parser does not understand yet
SQLGLOT_GAPS = ("ROW ACCESS POLICY", "CLUSTER BY AUTO", "SEMANTIC VIEW")


def files(*patterns):
    out = []
    for base in (CHAPTERS, PROJECT):
        for p in patterns:
            out += sorted(base.rglob(p))
    return [f for f in out if "__pycache__" not in f.parts]


def rel(p):
    return str(p.relative_to(ROOT))


SQL = [f for f in files("*.sql") if "retail_dbt" not in f.parts and "-fragment" not in f.name
       and "{{" not in f.read_text()]


@pytest.mark.parametrize("path", SQL, ids=rel)
def test_sql_parses(path):
    text = path.read_text()
    sqlglot.tokenize(text, read="snowflake")          # catches unclosed quotes and comments
    try:
        sqlglot.parse(text, read="snowflake")
    except sqlglot.errors.ParseError:
        if not any(g in text.upper() for g in SQLGLOT_GAPS):
            raise


DBT_SQL = sorted((PROJECT / "retail_dbt").rglob("*.sql")) + [f for f in CHAPTERS.glob("12-*/*.sql") if "{{" in f.read_text()]


@pytest.mark.parametrize("path", DBT_SQL, ids=rel)
def test_dbt_jinja_is_balanced(path):
    text = path.read_text()
    assert text.count("{{") == text.count("}}")
    assert text.count("{%") == text.count("%}")
    for ref in re.findall(r"ref\('(\w+)'\)", text):
        if "retail_dbt" in path.parts:
            assert list((PROJECT / "retail_dbt" / "models").rglob(f"{ref}.sql")), f"missing model {ref}"


@pytest.mark.parametrize("path", files("*.py"), ids=rel)
def test_python_compiles(path):
    py_compile.compile(str(path), doraise=True)


@pytest.mark.parametrize("path", files("*.yml", "*.yaml"), ids=rel)
def test_yaml_parses(path):
    assert yaml.safe_load(path.read_text()) is not None


@pytest.mark.parametrize("path", files("*.json"), ids=rel)
def test_json_parses(path):
    text = path.read_text()
    try:
        json.loads(text)
    except json.JSONDecodeError:                     # newline-delimited JSON, one object per line
        for line in text.splitlines():
            if line.strip():
                json.loads(line)


def test_chapter_index_lists_every_listing():
    index = (CHAPTERS / "README.md").read_text()
    listed = set(re.findall(r"\]\((\d\d-[\w-]+/[\w.-]+)\)", index))
    on_disk = {f"{p.parent.name}/{p.name}" for p in CHAPTERS.glob("*/*") if p.is_file()}
    assert listed == on_disk


def test_every_companion_fix_is_in_the_errata():
    errata = (ROOT / "ERRATA.md").read_text()
    numbers = set()
    for f in PROJECT.rglob("*"):
        if f.is_file() and "__pycache__" not in f.parts:
            numbers |= set(re.findall(r"ERRATA #(\d+)", f.read_text(errors="ignore")))
    assert numbers
    for n in numbers:
        assert re.search(rf"^## {n}\. ", errata, re.M), f"ERRATA #{n} is not explained"


SECRET = re.compile(r"-----BEGIN [A-Z ]*PRIVATE KEY-----|password\s*=\s*'[^<']+'|AKIA[0-9A-Z]{16}", re.I)


def test_no_secrets():
    for f in ROOT.rglob("*"):
        if f.is_file() and ".git" not in f.parts and f.suffix not in {".png", ".jpg"}:
            assert not SECRET.search(f.read_text(errors="ignore")), rel(f)
