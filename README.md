<a href="https://www.amazon.com/dp/B0HSCW2N4N"><img src="docs/images/cover.jpg" alt="Snowflake for Data Engineers, by Khokan Sarkar" width="180" align="right"></a>

# Snowflake for Data Engineers: companion code

Free code for the book **[Snowflake for Data Engineers](https://www.amazon.com/dp/B0HSCW2N4N)** by Khokan Sarkar,
Book 1 of *The Snowflake Data and AI Engineering* series (January 2027 edition).

The book teaches Snowflake data engineering by building one retail data platform from start to finish:
batch and continuous loading, semi-structured data, a star schema, streams and tasks, dynamic tables,
Snowpark, dbt, Apache Iceberg, data sharing, governance, cost control, CI/CD and AI. This repository
holds every code listing from the book and the whole project, ready to run in your own Snowflake account.

[![checks](https://github.com/khokansarkar-books/snowflake-data-engineers-book/actions/workflows/checks.yml/badge.svg)](https://github.com/khokansarkar-books/snowflake-data-engineers-book/actions/workflows/checks.yml)
[![License: MIT](https://img.shields.io/badge/code%20license-MIT-blue.svg)](LICENSE)

**Get the book:** [Kindle](https://www.amazon.com/dp/B0HSCW2N4N) · [Paperback](https://www.amazon.com/dp/B0HSLN3RTG)

## What you will build

![The capstone platform: sources, ingest, transform, gold layer and consumers](docs/images/capstone-architecture.png)

Order files and app events land in a **bronze** layer, are cleaned into **silver**, and become a
**gold** star schema that dashboards, a supplier share, a Spark team and an AI agent all use.
Roles, masking policies, CI/CD, data quality monitoring and cost guardrails run across every layer.

![The medallion layers in RETAIL_DB](docs/images/medallion-layers.png)

## What is in this repository

| Folder | What is in it |
|---|---|
| [`chapters/`](chapters) | All 197 code listings from the book, exactly as printed, one file each, named by section |
| [`retail-pipeline/`](retail-pipeline) | The book's project: one runnable script per hands-on lab, sample data, the Snowpark pipeline, the dbt project and the GitHub Actions workflows |
| [`tests/`](tests) | Checks that run on every change, without a Snowflake account |
| [`ERRATA.md`](ERRATA.md) | Corrections found since the book was printed |

## Getting started

1. **Get a Snowflake account.** A free trial is enough for almost every lab.
2. **Set up the project.** Run [`retail-pipeline/labs/03_setup_environment.sql`](retail-pipeline/labs/03_setup_environment.sql)
   in a Snowsight worksheet, after replacing `<your_user>` with your user name.
3. **Load the sample data.** Install the [Snowflake CLI](https://docs.snowflake.com/en/developer-guide/snowflake-cli/index), then run
   `./retail-pipeline/scripts/upload_sample_data.sh`.
4. **Follow the book.** Run each lab script as you reach its chapter. The table in
   [`retail-pipeline/README.md`](retail-pipeline/README.md) lists them all, with what each one builds
   and the results you should see.
5. **Clean up.** [`labs/99_teardown.sql`](retail-pipeline/labs/99_teardown.sql) removes everything, so your trial credits last.

Looking for one listing? Find it by section number in [`chapters/README.md`](chapters/README.md).

## How the code is tested

Every change runs [these checks](.github/workflows/checks.yml):

- Every SQL file is parsed as Snowflake SQL, every Python file is compiled, and every YAML and JSON file is parsed.
- The dbt project is parsed by dbt, so every `ref()` and test is valid.
- The pipeline logic of Labs 4.6, 7.6, 8.6, 9.5 and 10.6 runs on the sample data in DuckDB, and the
  row counts and totals are checked against the numbers printed in the book.
- The Snowpark feature pipeline from Lab 11.6 runs in Snowpark local testing mode.

These checks run without a Snowflake account, so they cannot prove that every statement runs in
Snowflake. If a script fails in your account, please [open an issue](https://github.com/khokansarkar-books/snowflake-data-engineers-book/issues/new)
with the lab number and the error message.

To run them yourself:

```bash
pip install -r requirements-dev.txt
pytest
```

## Enjoying the book?

If this book or its code helped you, please consider leaving a short, honest review on Amazon. Reviews help other engineers find the book and help keep the series up to date.

**[Write a review on Amazon](https://www.amazon.com/review/create-review?asin=B0HSCW2N4N)** · ⭐ Star this repository on GitHub

## On the website

- [Posts from this book](https://khokansarkar-books.github.io/books/snowflake-data-engineers/#posts): short, practical fixes for real problems

## The Snowflake Data and AI Engineering series

1. **Snowflake for Data Engineers** (this book)
2. The Data Architect's Guide to Snowflake
3. SnowPro Core (COF-C03) Study Guide
4. Snowflake Cortex AI & Agents
5. Snowpark for Python
6. Snowflake Data Engineer Interview Questions
7. Snowflake Data Architect Interview Questions

[See all the books on Amazon](https://www.amazon.com/s?k=Khokan+Sarkar+Snowflake)

## About the author

Khokan Sarkar is a technology architect with more than a decade of experience building enterprise,
cloud, data, and AI solutions for leading global companies. His books combine clear explanations with
practical, real-world examples, helping engineers and architects understand not just *how* technologies
work, but *when* to use them and *how* to run them in production.

## License

The code in this repository is released under the [MIT License](LICENSE). The book's text and figures are
copyright Khokan Sarkar and are not covered by that license.

Snowflake is a trademark of its owner. This is an independent project, not affiliated with or endorsed by Snowflake Inc.
