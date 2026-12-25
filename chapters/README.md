# Code listings, chapter by chapter

Every code listing printed in *Snowflake for Data Engineers*, exactly as printed, one file per listing.
Files are named by section number and heading, so `4.6-step-5-load-skipping-bad-rows.sql` is Step 5 of section 4.6.

- Files ending in `-fragment` are a few lines meant to be pasted into a bigger statement, as the book explains.
- Files ending in `-a`, `-b` are consecutive listings under the same heading.
- `<your_user>`, `<account_id>` and similar placeholders must be replaced with your own values.
- For hands-on labs you can run top to bottom, use [`retail-pipeline/labs`](../retail-pipeline/labs). Corrections found since printing are in [ERRATA.md](../ERRATA.md).

197 listings in 20 chapters.

## Chapter 1: Why Snowflake? The Modern Data Engineer's Platform

| Section | Listing | File |
|---|---|---|
| 1.4 Hands-on: your first queries in Snowflake | Step 1: Set your context | [`1.4-step-1-set-your-context.sql`](01-why-snowflake/1.4-step-1-set-your-context.sql) |
| 1.4 Hands-on: your first queries in Snowflake | Step 2: Explore the data | [`1.4-step-2-explore-the-data.sql`](01-why-snowflake/1.4-step-2-explore-the-data.sql) |
| 1.4 Hands-on: your first queries in Snowflake | Step 3: Run a real analytical query | [`1.4-step-3-run-a-real-analytical-query.sql`](01-why-snowflake/1.4-step-3-run-a-real-analytical-query.sql) |
| 1.4 Hands-on: your first queries in Snowflake | Step 5: Scale compute with one command | [`1.4-step-5-scale-compute-with-one-command.sql`](01-why-snowflake/1.4-step-5-scale-compute-with-one-command.sql) |

## Chapter 2: Snowflake Architecture Explained

| Section | Listing | File |
|---|---|---|
| 2.5 Hands-on: build a warehouse and watch pruning work | Step 1: Create a learning warehouse | [`2.5-step-1-create-a-learning-warehouse.sql`](02-architecture/2.5-step-1-create-a-learning-warehouse.sql) |
| 2.5 Hands-on: build a warehouse and watch pruning work | Step 2: Turn off the result cache for this session | [`2.5-step-2-turn-off-the-result-cache-for-this.sql`](02-architecture/2.5-step-2-turn-off-the-result-cache-for-this.sql) |
| 2.5 Hands-on: build a warehouse and watch pruning work | Step 3: Run a query that prunes well | [`2.5-step-3-run-a-query-that-prunes-well.sql`](02-architecture/2.5-step-3-run-a-query-that-prunes-well.sql) |
| 2.5 Hands-on: build a warehouse and watch pruning work | Step 4: Run a query that cannot prune | [`2.5-step-4-run-a-query-that-cannot-prune.sql`](02-architecture/2.5-step-4-run-a-query-that-cannot-prune.sql) |
| 2.5 Hands-on: build a warehouse and watch pruning work | Step 5: Check how well the table is clustered | [`2.5-step-5-check-how-well-the-table-is-clustere.sql`](02-architecture/2.5-step-5-check-how-well-the-table-is-clustere.sql) |
| 2.5 Hands-on: build a warehouse and watch pruning work | Step 6: Clean up | [`2.5-step-6-clean-up.sql`](02-architecture/2.5-step-6-clean-up.sql) |

## Chapter 3: Getting Set Up

| Section | Listing | File |
|---|---|---|
| 3.2 Your toolkit | Snowflake CLI | [`3.2-snowflake-cli.sh`](03-getting-set-up/3.2-snowflake-cli.sh) |
| 3.3 The object hierarchy | Fully qualified names | [`3.3-fully-qualified-names.sql`](03-getting-set-up/3.3-fully-qualified-names.sql) |
| 3.4 Hands-on: set up the book's project environment | Step 1: Create the project roles | [`3.4-step-1-create-the-project-roles.sql`](03-getting-set-up/3.4-step-1-create-the-project-roles.sql) |
| 3.4 Hands-on: set up the book's project environment | Step 2: Create one warehouse per workload | [`3.4-step-2-create-one-warehouse-per-workload.sql`](03-getting-set-up/3.4-step-2-create-one-warehouse-per-workload.sql) |
| 3.4 Hands-on: set up the book's project environment | Step 3: Create the database and layers | [`3.4-step-3-create-the-database-and-layers.sql`](03-getting-set-up/3.4-step-3-create-the-database-and-layers.sql) |
| 3.4 Hands-on: set up the book's project environment | Step 4: Add a file format and a stage | [`3.4-step-4-add-a-file-format-and-a-stage.sql`](03-getting-set-up/3.4-step-4-add-a-file-format-and-a-stage.sql) |
| 3.4 Hands-on: set up the book's project environment | Step 5: Grant access | [`3.4-step-5-grant-access.sql`](03-getting-set-up/3.4-step-5-grant-access.sql) |
| 3.4 Hands-on: set up the book's project environment | Step 6: Verify | [`3.4-step-6-verify.sql`](03-getting-set-up/3.4-step-6-verify.sql) |

## Chapter 4: Batch Loading with COPY INTO and Stages

| Section | Listing | File |
|---|---|---|
| 4.2 Internal and external stages | Internal stages | [`4.2-internal-stages.sql`](04-batch-loading/4.2-internal-stages.sql) |
| 4.2 Internal and external stages | External stages and storage integrations | [`4.2-external-stages-and-storage-integrations.sql`](04-batch-loading/4.2-external-stages-and-storage-integrations.sql) |
| 4.3 File formats | CSV options that matter | [`4.3-csv-options-that-matter.sql`](04-batch-loading/4.3-csv-options-that-matter.sql) |
| 4.3 File formats | JSON and Parquet | [`4.3-json-and-parquet.sql`](04-batch-loading/4.3-json-and-parquet.sql) |
| 4.4 COPY INTO in depth | The basic command | [`4.4-the-basic-command.sql`](04-batch-loading/4.4-the-basic-command.sql) |
| 4.4 COPY INTO in depth | Handling bad data with ON_ERROR | [`4.4-handling-bad-data-with-on-error.sql`](04-batch-loading/4.4-handling-bad-data-with-on-error.sql) |
| 4.4 COPY INTO in depth | Keeping rejected rows in an error table | [`4.4-keeping-rejected-rows-in-an-error-table.sql`](04-batch-loading/4.4-keeping-rejected-rows-in-an-error-table.sql) |
| 4.4 COPY INTO in depth | Transforming during the load | [`4.4-transforming-during-the-load.sql`](04-batch-loading/4.4-transforming-during-the-load.sql) |
| 4.4 COPY INTO in depth | Loading Parquet by column name | [`4.4-loading-parquet-by-column-name.sql`](04-batch-loading/4.4-loading-parquet-by-column-name.sql) |
| 4.4 COPY INTO in depth | Checking load history | [`4.4-checking-load-history.sql`](04-batch-loading/4.4-checking-load-history.sql) |
| 4.5 Best practices for fast, cheap loads | Unloading data | [`4.5-unloading-data.sql`](04-batch-loading/4.5-unloading-data.sql) |
| 4.6 Hands-on: load retail orders into BRONZE | Step 1: Create the sample file | [`4.6-step-1-create-the-sample-file.csv`](04-batch-loading/4.6-step-1-create-the-sample-file.csv) |
| 4.6 Hands-on: load retail orders into BRONZE | Step 2: Create the target table | [`4.6-step-2-create-the-target-table.sql`](04-batch-loading/4.6-step-2-create-the-target-table.sql) |
| 4.6 Hands-on: load retail orders into BRONZE | Step 3: Upload the file | [`4.6-step-3-upload-the-file.sh`](04-batch-loading/4.6-step-3-upload-the-file.sh) |
| 4.6 Hands-on: load retail orders into BRONZE | Step 3: Upload the file | [`4.6-step-3-upload-the-file.sql`](04-batch-loading/4.6-step-3-upload-the-file.sql) |
| 4.6 Hands-on: load retail orders into BRONZE | Step 4: Dry run to find errors | [`4.6-step-4-dry-run-to-find-errors.sql`](04-batch-loading/4.6-step-4-dry-run-to-find-errors.sql) |
| 4.6 Hands-on: load retail orders into BRONZE | Step 5: Load, skipping bad rows | [`4.6-step-5-load-skipping-bad-rows.sql`](04-batch-loading/4.6-step-5-load-skipping-bad-rows.sql) |
| 4.6 Hands-on: load retail orders into BRONZE | Step 6: Inspect and rerun | [`4.6-step-6-inspect-and-rerun.sql`](04-batch-loading/4.6-step-6-inspect-and-rerun.sql) |
| 4.6 Hands-on: load retail orders into BRONZE | Step 7: Keep the rejected row in an error table | [`4.6-step-7-keep-the-rejected-row-in-an-error-ta.sql`](04-batch-loading/4.6-step-7-keep-the-rejected-row-in-an-error-ta.sql) |

## Chapter 5: Continuous Ingestion with Snowpipe and Snowpipe Streaming

| Section | Listing | File |
|---|---|---|
| 5.2 Snowpipe: event-driven file loading | Creating a pipe | [`5.2-creating-a-pipe.sql`](05-continuous-ingestion/5.2-creating-a-pipe.sql) |
| 5.4 The Kafka connector |  | [`5.4-the-kafka-connector.json`](05-continuous-ingestion/5.4-the-kafka-connector.json) |
| 5.6 Hands-on: auto-ingest orders from S3 with Snowpipe | Step 2: Connect the bucket to the pipe | [`5.6-step-2-connect-the-bucket-to-the-pipe.sql`](05-continuous-ingestion/5.6-step-2-connect-the-bucket-to-the-pipe.sql) |
| 5.6 Hands-on: auto-ingest orders from S3 with Snowpipe | Step 3: Drop a file and watch it load | [`5.6-step-3-drop-a-file-and-watch-it-load.sql`](05-continuous-ingestion/5.6-step-3-drop-a-file-and-watch-it-load.sql) |
| 5.6 Hands-on: auto-ingest orders from S3 with Snowpipe | Step 4: Find the failed file | [`5.6-step-4-find-the-failed-file.sql`](05-continuous-ingestion/5.6-step-4-find-the-failed-file.sql) |
| 5.6 Hands-on: auto-ingest orders from S3 with Snowpipe | Step 5: Pause the pipe when you are done | [`5.6-step-5-pause-the-pipe-when-you-are-done.sql`](05-continuous-ingestion/5.6-step-5-pause-the-pipe-when-you-are-done.sql) |

## Chapter 6: Openflow and Zero-Copy Integrations

| Section | Listing | File |
|---|---|---|
| 6.6 Hands-on: zero-copy data from the Marketplace | Part B: Explore it | [`6.6-part-b-explore-it.sql`](06-openflow-and-zero-copy/6.6-part-b-explore-it.sql) |
| 6.6 Hands-on: zero-copy data from the Marketplace | Part C: Prove it is zero-copy | [`6.6-part-c-prove-it-is-zero-copy.sql`](06-openflow-and-zero-copy/6.6-part-c-prove-it-is-zero-copy.sql) |

## Chapter 7: Semi-Structured Data

| Section | Listing | File |
|---|---|---|
| 7.1 VARIANT, OBJECT and ARRAY |  | [`7.1-variant-object-and-array-a.sql`](07-semi-structured-data/7.1-variant-object-and-array-a.sql) |
| 7.1 VARIANT, OBJECT and ARRAY |  | [`7.1-variant-object-and-array-b.sql`](07-semi-structured-data/7.1-variant-object-and-array-b.sql) |
| 7.2 Querying JSON with path notation and casting |  | [`7.2-querying-json-with-path-notation-and-casting.json`](07-semi-structured-data/7.2-querying-json-with-path-notation-and-casting.json) |
| 7.2 Querying JSON with path notation and casting | Casting to real types | [`7.2-casting-to-real-types.sql`](07-semi-structured-data/7.2-casting-to-real-types.sql) |
| 7.2 Querying JSON with path notation and casting | Inspecting unknown documents | [`7.2-inspecting-unknown-documents.sql`](07-semi-structured-data/7.2-inspecting-unknown-documents.sql) |
| 7.3 FLATTEN and LATERAL |  | [`7.3-flatten-and-lateral.sql`](07-semi-structured-data/7.3-flatten-and-lateral.sql) |
| 7.4 Schema inference and schema evolution | Inferring a schema from files | [`7.4-inferring-a-schema-from-files-a.sql`](07-semi-structured-data/7.4-inferring-a-schema-from-files-a.sql) |
| 7.4 Schema inference and schema evolution | Inferring a schema from files | [`7.4-inferring-a-schema-from-files-b.sql`](07-semi-structured-data/7.4-inferring-a-schema-from-files-b.sql) |
| 7.4 Schema inference and schema evolution | Letting the table evolve | [`7.4-letting-the-table-evolve.sql`](07-semi-structured-data/7.4-letting-the-table-evolve.sql) |
| 7.6 Hands-on: load and flatten nested order JSON | Step 1: Create the sample file | [`7.6-step-1-create-the-sample-file.json`](07-semi-structured-data/7.6-step-1-create-the-sample-file.json) |
| 7.6 Hands-on: load and flatten nested order JSON | Step 2: Create the bronze table and load | [`7.6-step-2-create-the-bronze-table-and-load.sh`](07-semi-structured-data/7.6-step-2-create-the-bronze-table-and-load.sh) |
| 7.6 Hands-on: load and flatten nested order JSON | Step 2: Create the bronze table and load | [`7.6-step-2-create-the-bronze-table-and-load.sql`](07-semi-structured-data/7.6-step-2-create-the-bronze-table-and-load.sql) |
| 7.6 Hands-on: load and flatten nested order JSON | Step 3: Build SILVER.ORDERS (one row per order) | [`7.6-step-3-build-silver-orders-one-row-per-orde.sql`](07-semi-structured-data/7.6-step-3-build-silver-orders-one-row-per-orde.sql) |
| 7.6 Hands-on: load and flatten nested order JSON | Step 4: Build SILVER.ORDER_LINES (one row per item) | [`7.6-step-4-build-silver-order-lines-one-row-per.sql`](07-semi-structured-data/7.6-step-4-build-silver-order-lines-one-row-per.sql) |

## Chapter 8: SQL Transformations and Data Modeling

| Section | Listing | File |
|---|---|---|
| 8.4 The ELT SQL toolkit | CTEs for readable pipelines | [`8.4-ctes-for-readable-pipelines.sql`](08-sql-transformations-and-modeling/8.4-ctes-for-readable-pipelines.sql) |
| 8.4 The ELT SQL toolkit | Window functions and QUALIFY | [`8.4-window-functions-and-qualify.sql`](08-sql-transformations-and-modeling/8.4-window-functions-and-qualify.sql) |
| 8.4 The ELT SQL toolkit | MERGE for upserts | [`8.4-merge-for-upserts.sql`](08-sql-transformations-and-modeling/8.4-merge-for-upserts.sql) |
| 8.4 The ELT SQL toolkit | SCD Type 2 with a single MERGE | [`8.4-scd-type-2-with-a-single-merge.sql`](08-sql-transformations-and-modeling/8.4-scd-type-2-with-a-single-merge.sql) |
| 8.6 Hands-on: build the retail gold layer | Step 1: Add a silver customers table | [`8.6-step-1-add-a-silver-customers-table.sql`](08-sql-transformations-and-modeling/8.6-step-1-add-a-silver-customers-table.sql) |
| 8.6 Hands-on: build the retail gold layer | Step 2: Build DIM_DATE with a generator | [`8.6-step-2-build-dim-date-with-a-generator.sql`](08-sql-transformations-and-modeling/8.6-step-2-build-dim-date-with-a-generator.sql) |
| 8.6 Hands-on: build the retail gold layer | Step 3: Create DIM_CUSTOMER and load it with the SCD2 MERGE | [`8.6-step-3-create-dim-customer-and-load-it-with.sql`](08-sql-transformations-and-modeling/8.6-step-3-create-dim-customer-and-load-it-with.sql) |
| 8.6 Hands-on: build the retail gold layer | Step 4: Watch history being kept | [`8.6-step-4-watch-history-being-kept-a.sql`](08-sql-transformations-and-modeling/8.6-step-4-watch-history-being-kept-a.sql) |
| 8.6 Hands-on: build the retail gold layer | Step 4: Watch history being kept | [`8.6-step-4-watch-history-being-kept-b.sql`](08-sql-transformations-and-modeling/8.6-step-4-watch-history-being-kept-b.sql) |
| 8.6 Hands-on: build the retail gold layer | Step 5: Build FACT_SALES | [`8.6-step-5-build-fact-sales.sql`](08-sql-transformations-and-modeling/8.6-step-5-build-fact-sales.sql) |
| 8.6 Hands-on: build the retail gold layer | Step 5: Build FACT_SALES | [`8.6-step-5-build-fact-sales-fragment.sql`](08-sql-transformations-and-modeling/8.6-step-5-build-fact-sales-fragment.sql) |
| 8.6 Hands-on: build the retail gold layer | Step 6: Publish a gold view for analysts | [`8.6-step-6-publish-a-gold-view-for-analysts.sql`](08-sql-transformations-and-modeling/8.6-step-6-publish-a-gold-view-for-analysts.sql) |

## Chapter 9: Streams and Tasks for Change Data Capture

| Section | Listing | File |
|---|---|---|
| 9.1 How streams work |  | [`9.1-how-streams-work.sql`](09-streams-and-tasks/9.1-how-streams-work.sql) |
| 9.3 Tasks and task graphs | Scheduling options | [`9.3-scheduling-options.sql`](09-streams-and-tasks/9.3-scheduling-options.sql) |
| 9.3 Tasks and task graphs | Running only when there is work | [`9.3-running-only-when-there-is-work.sql`](09-streams-and-tasks/9.3-running-only-when-there-is-work.sql) |
| 9.3 Tasks and task graphs | Task graphs | [`9.3-task-graphs.sql`](09-streams-and-tasks/9.3-task-graphs.sql) |
| 9.4 Incremental pipeline patterns | Deduplicate inside each batch | [`9.4-deduplicate-inside-each-batch-fragment.sql`](09-streams-and-tasks/9.4-deduplicate-inside-each-batch-fragment.sql) |
| 9.5 Hands-on: an incremental bronze-to-silver pipeline | Step 1: Grant task privileges (administrator) | [`9.5-step-1-grant-task-privileges-administrator.sql`](09-streams-and-tasks/9.5-step-1-grant-task-privileges-administrator.sql) |
| 9.5 Hands-on: an incremental bronze-to-silver pipeline | Step 2: Create one stream per consumer | [`9.5-step-2-create-one-stream-per-consumer.sql`](09-streams-and-tasks/9.5-step-2-create-one-stream-per-consumer.sql) |
| 9.5 Hands-on: an incremental bronze-to-silver pipeline | Step 3: Create the task graph | [`9.5-step-3-create-the-task-graph.sql`](09-streams-and-tasks/9.5-step-3-create-the-task-graph.sql) |
| 9.5 Hands-on: an incremental bronze-to-silver pipeline | Step 4: Send new data | [`9.5-step-4-send-new-data.json`](09-streams-and-tasks/9.5-step-4-send-new-data.json) |
| 9.5 Hands-on: an incremental bronze-to-silver pipeline | Step 4: Send new data | [`9.5-step-4-send-new-data.sql`](09-streams-and-tasks/9.5-step-4-send-new-data.sql) |
| 9.5 Hands-on: an incremental bronze-to-silver pipeline | Step 5: Run the graph and check the result | [`9.5-step-5-run-the-graph-and-check-the-result.sql`](09-streams-and-tasks/9.5-step-5-run-the-graph-and-check-the-result.sql) |
| 9.5 Hands-on: an incremental bronze-to-silver pipeline | Step 6: Suspend when finished | [`9.5-step-6-suspend-when-finished.sql`](09-streams-and-tasks/9.5-step-6-suspend-when-finished.sql) |

## Chapter 10: Dynamic Tables, the Declarative Pipeline

| Section | Listing | File |
|---|---|---|
| 10.1 Imperative vs declarative pipelines |  | [`10.1-imperative-vs-declarative-pipelines.sql`](10-dynamic-tables/10.1-imperative-vs-declarative-pipelines.sql) |
| 10.2 Target lag and pipelines | When an orchestrator is in charge | [`10.2-when-an-orchestrator-is-in-charge.sql`](10-dynamic-tables/10.2-when-an-orchestrator-is-in-charge.sql) |
| 10.3 Refresh modes and frozen rows | Frozen rows | [`10.3-frozen-rows.sql`](10-dynamic-tables/10.3-frozen-rows.sql) |
| 10.4 Dynamic Iceberg tables, monitoring and cost | Dynamic Iceberg tables | [`10.4-dynamic-iceberg-tables.sql`](10-dynamic-tables/10.4-dynamic-iceberg-tables.sql) |
| 10.4 Dynamic Iceberg tables, monitoring and cost | Monitoring | [`10.4-monitoring.sql`](10-dynamic-tables/10.4-monitoring.sql) |
| 10.6 Hands-on: rebuild the retail pipeline with dynamic tables | Step 1: Make sure the task graph is off | [`10.6-step-1-make-sure-the-task-graph-is-off.sql`](10-dynamic-tables/10.6-step-1-make-sure-the-task-graph-is-off.sql) |
| 10.6 Hands-on: rebuild the retail pipeline with dynamic tables | Step 2: Silver orders (intermediate) | [`10.6-step-2-silver-orders-intermediate.sql`](10-dynamic-tables/10.6-step-2-silver-orders-intermediate.sql) |
| 10.6 Hands-on: rebuild the retail pipeline with dynamic tables | Step 3: Silver order lines (intermediate) | [`10.6-step-3-silver-order-lines-intermediate.sql`](10-dynamic-tables/10.6-step-3-silver-order-lines-intermediate.sql) |
| 10.6 Hands-on: rebuild the retail pipeline with dynamic tables | Step 4: Gold daily sales (leaf, sets the lag) | [`10.6-step-4-gold-daily-sales-leaf-sets-the-lag-a.sql`](10-dynamic-tables/10.6-step-4-gold-daily-sales-leaf-sets-the-lag-a.sql) |
| 10.6 Hands-on: rebuild the retail pipeline with dynamic tables | Step 4: Gold daily sales (leaf, sets the lag) | [`10.6-step-4-gold-daily-sales-leaf-sets-the-lag-b.sql`](10-dynamic-tables/10.6-step-4-gold-daily-sales-leaf-sets-the-lag-b.sql) |
| 10.6 Hands-on: rebuild the retail pipeline with dynamic tables | Step 5: Send new data and watch it flow | [`10.6-step-5-send-new-data-and-watch-it-flow.json`](10-dynamic-tables/10.6-step-5-send-new-data-and-watch-it-flow.json) |
| 10.6 Hands-on: rebuild the retail pipeline with dynamic tables | Step 5: Send new data and watch it flow | [`10.6-step-5-send-new-data-and-watch-it-flow.sql`](10-dynamic-tables/10.6-step-5-send-new-data-and-watch-it-flow.sql) |
| 10.6 Hands-on: rebuild the retail pipeline with dynamic tables | Step 6: Compare and clean up | [`10.6-step-6-compare-and-clean-up.sql`](10-dynamic-tables/10.6-step-6-compare-and-clean-up.sql) |

## Chapter 11: Snowpark for Python, Java and Scala

| Section | Listing | File |
|---|---|---|
| 11.2 DataFrame basics in Python | Connecting | [`11.2-connecting.py`](11-snowpark/11.2-connecting.py) |
| 11.2 DataFrame basics in Python | Reading, transforming and writing | [`11.2-reading-transforming-and-writing.py`](11-snowpark/11.2-reading-transforming-and-writing.py) |
| 11.3 UDFs, UDTFs, vectorized UDFs and stored procedures | A scalar UDF | [`11.3-a-scalar-udf.py`](11-snowpark/11.3-a-scalar-udf.py) |
| 11.3 UDFs, UDTFs, vectorized UDFs and stored procedures | A scalar UDF | [`11.3-a-scalar-udf.sql`](11-snowpark/11.3-a-scalar-udf.sql) |
| 11.3 UDFs, UDTFs, vectorized UDFs and stored procedures | A stored procedure | [`11.3-a-stored-procedure.py`](11-snowpark/11.3-a-stored-procedure.py) |
| 11.4 pandas on Snowflake, Notebooks, packages and warehouses | pandas on Snowflake | [`11.4-pandas-on-snowflake.py`](11-snowpark/11.4-pandas-on-snowflake.py) |
| 11.4 pandas on Snowflake, Notebooks, packages and warehouses | Third-party packages | [`11.4-third-party-packages.sql`](11-snowpark/11.4-third-party-packages.sql) |
| 11.5 Snowpark Connect for Apache Spark, Java and Scala | Running Spark code on Snowflake | [`11.5-running-spark-code-on-snowflake.py`](11-snowpark/11.5-running-spark-code-on-snowflake.py) |
| 11.6 Hands-on: a Python feature pipeline | Step 1: Prepare a stage for code | [`11.6-step-1-prepare-a-stage-for-code.sql`](11-snowpark/11.6-step-1-prepare-a-stage-for-code.sql) |
| 11.6 Hands-on: a Python feature pipeline | Step 2: Connect and register the UDF | [`11.6-step-2-connect-and-register-the-udf.py`](11-snowpark/11.6-step-2-connect-and-register-the-udf.py) |
| 11.6 Hands-on: a Python feature pipeline | Step 3: Write and test the feature logic | [`11.6-step-3-write-and-test-the-feature-logic.py`](11-snowpark/11.6-step-3-write-and-test-the-feature-logic.py) |
| 11.6 Hands-on: a Python feature pipeline | Step 4: Register it as a stored procedure | [`11.6-step-4-register-it-as-a-stored-procedure.py`](11-snowpark/11.6-step-4-register-it-as-a-stored-procedure.py) |
| 11.6 Hands-on: a Python feature pipeline | Step 4: Register it as a stored procedure | [`11.6-step-4-register-it-as-a-stored-procedure.sql`](11-snowpark/11.6-step-4-register-it-as-a-stored-procedure.sql) |
| 11.6 Hands-on: a Python feature pipeline | Step 5: Schedule it | [`11.6-step-5-schedule-it.sql`](11-snowpark/11.6-step-5-schedule-it.sql) |

## Chapter 12: dbt on Snowflake

| Section | Listing | File |
|---|---|---|
| 12.1 dbt essentials |  | [`12.1-models-staging-stg-orders.sql`](12-dbt-on-snowflake/12.1-models-staging-stg-orders.sql) |
| 12.1 dbt essentials |  | [`12.1-models-marts-fct-sales.sql`](12-dbt-on-snowflake/12.1-models-marts-fct-sales.sql) |
| 12.2 Materializations on Snowflake | Incremental models | [`12.2-models-marts-fct-sales.sql`](12-dbt-on-snowflake/12.2-models-marts-fct-sales.sql) |
| 12.2 Materializations on Snowflake | Dynamic table models | [`12.2-dynamic-table-models.sql`](12-dbt-on-snowflake/12.2-dynamic-table-models.sql) |
| 12.2 Materializations on Snowflake | Snapshots | [`12.2-snapshots-customers-snapshot.yml`](12-dbt-on-snowflake/12.2-snapshots-customers-snapshot.yml) |
| 12.3 dbt Projects on Snowflake | 2. Deploy a DBT PROJECT object | [`12.3-2-deploy-a-dbt-project-object.sql`](12-dbt-on-snowflake/12.3-2-deploy-a-dbt-project-object.sql) |
| 12.3 dbt Projects on Snowflake | 2. Deploy a DBT PROJECT object | [`12.3-2-deploy-a-dbt-project-object.sh`](12-dbt-on-snowflake/12.3-2-deploy-a-dbt-project-object.sh) |
| 12.3 dbt Projects on Snowflake | 3. Execute and schedule | [`12.3-3-execute-and-schedule-a.sql`](12-dbt-on-snowflake/12.3-3-execute-and-schedule-a.sql) |
| 12.3 dbt Projects on Snowflake | 3. Execute and schedule | [`12.3-3-execute-and-schedule-b.sql`](12-dbt-on-snowflake/12.3-3-execute-and-schedule-b.sql) |
| 12.4 Tests, documentation and CI/CD | Tests | [`12.4-models-marts-marts.yml`](12-dbt-on-snowflake/12.4-models-marts-marts.yml) |
| 12.5 Hands-on: the retail dbt project | Step 1: Prepare a target schema | [`12.5-step-1-prepare-a-target-schema.sql`](12-dbt-on-snowflake/12.5-step-1-prepare-a-target-schema.sql) |
| 12.5 Hands-on: the retail dbt project | Step 2: Create the project in a workspace | [`12.5-dbt-project.yml`](12-dbt-on-snowflake/12.5-dbt-project.yml) |
| 12.5 Hands-on: the retail dbt project | Step 2: Create the project in a workspace | [`12.5-profiles.yml`](12-dbt-on-snowflake/12.5-profiles.yml) |
| 12.5 Hands-on: the retail dbt project | Step 2: Create the project in a workspace | [`12.5-models-staging-sources.yml`](12-dbt-on-snowflake/12.5-models-staging-sources.yml) |
| 12.5 Hands-on: the retail dbt project | Step 2: Create the project in a workspace | [`12.5-models-marts-dim-customer.sql`](12-dbt-on-snowflake/12.5-models-marts-dim-customer.sql) |
| 12.5 Hands-on: the retail dbt project | Step 2: Create the project in a workspace | [`12.5-models-reporting-daily-sales.sql`](12-dbt-on-snowflake/12.5-models-reporting-daily-sales.sql) |
| 12.5 Hands-on: the retail dbt project | Step 3: Build and inspect in the workspace | [`12.5-step-3-build-and-inspect-in-the-workspace.sql`](12-dbt-on-snowflake/12.5-step-3-build-and-inspect-in-the-workspace.sql) |
| 12.5 Hands-on: the retail dbt project | Step 5: Deploy and schedule | [`12.5-step-5-deploy-and-schedule.sql`](12-dbt-on-snowflake/12.5-step-5-deploy-and-schedule.sql) |

## Chapter 13: Apache Iceberg Tables

| Section | Listing | File |
|---|---|---|
| 13.2 Snowflake-managed vs externally managed tables | External volumes | [`13.2-external-volumes.sql`](13-apache-iceberg/13.2-external-volumes.sql) |
| 13.2 Snowflake-managed vs externally managed tables | Creating a Snowflake-managed Iceberg table | [`13.2-creating-a-snowflake-managed-iceberg-table.sql`](13-apache-iceberg/13.2-creating-a-snowflake-managed-iceberg-table.sql) |
| 13.3 Interoperability: Horizon Catalog and catalog-linked databases | Inbound: other engines use your Snowflake-managed tables | [`13.3-inbound-other-engines-use-your-snowflake-man.py`](13-apache-iceberg/13.3-inbound-other-engines-use-your-snowflake-man.py) |
| 13.5 Hands-on: create and share an Iceberg table | Step 1: Create the external volume | [`13.5-step-1-create-the-external-volume.sql`](13-apache-iceberg/13.5-step-1-create-the-external-volume.sql) |
| 13.5 Hands-on: create and share an Iceberg table | Step 2: Publish gold sales as Iceberg | [`13.5-step-2-publish-gold-sales-as-iceberg.sql`](13-apache-iceberg/13.5-step-2-publish-gold-sales-as-iceberg.sql) |
| 13.5 Hands-on: create and share an Iceberg table | Step 3: Change it and time travel | [`13.5-step-3-change-it-and-time-travel.sql`](13-apache-iceberg/13.5-step-3-change-it-and-time-travel.sql) |
| 13.5 Hands-on: create and share an Iceberg table | Step 5: Clean up | [`13.5-step-5-clean-up.sql`](13-apache-iceberg/13.5-step-5-clean-up.sql) |

## Chapter 14: Data Sharing, Marketplace and Clean Rooms

| Section | Listing | File |
|---|---|---|
| 14.2 Shares, listings and the Marketplace | Direct shares in SQL | [`14.2-direct-shares-in-sql-a.sql`](14-data-sharing/14.2-direct-shares-in-sql-a.sql) |
| 14.2 Shares, listings and the Marketplace | Direct shares in SQL | [`14.2-direct-shares-in-sql-b.sql`](14-data-sharing/14.2-direct-shares-in-sql-b.sql) |
| 14.4 Governing shared data |  | [`14.4-governing-shared-data-a.sql`](14-data-sharing/14.4-governing-shared-data-a.sql) |
| 14.4 Governing shared data |  | [`14.4-governing-shared-data-b.sql`](14-data-sharing/14.4-governing-shared-data-b.sql) |
| 14.5 Hands-on: share gold data with a partner | Step 1: Build the data to share | [`14.5-step-1-build-the-data-to-share.sql`](14-data-sharing/14.5-step-1-build-the-data-to-share.sql) |
| 14.5 Hands-on: share gold data with a partner | Step 3: Create the share | [`14.5-step-3-create-the-share.sql`](14-data-sharing/14.5-step-3-create-the-share.sql) |
| 14.5 Hands-on: share gold data with a partner | Step 4: Test as the partner | [`14.5-step-4-test-as-the-partner.sql`](14-data-sharing/14.5-step-4-test-as-the-partner.sql) |
| 14.5 Hands-on: share gold data with a partner | Step 5: Add the consumer (if you have a second account) | [`14.5-step-5-add-the-consumer-if-you-have-a-secon-a.sql`](14-data-sharing/14.5-step-5-add-the-consumer-if-you-have-a-secon-a.sql) |
| 14.5 Hands-on: share gold data with a partner | Step 5: Add the consumer (if you have a second account) | [`14.5-step-5-add-the-consumer-if-you-have-a-secon-b.sql`](14-data-sharing/14.5-step-5-add-the-consumer-if-you-have-a-secon-b.sql) |

## Chapter 15: Security and Governance with Horizon Catalog

| Section | Listing | File |
|---|---|---|
| 15.2 Protecting data: tags, classification and policies | Find sensitive data: classification and tags | [`15.2-find-sensitive-data-classification-and-tags.sql`](15-security-and-governance/15.2-find-sensitive-data-classification-and-tags.sql) |
| 15.2 Protecting data: tags, classification and policies | Masking policies: protect columns | [`15.2-masking-policies-protect-columns-a.sql`](15-security-and-governance/15.2-masking-policies-protect-columns-a.sql) |
| 15.2 Protecting data: tags, classification and policies | Masking policies: protect columns | [`15.2-masking-policies-protect-columns-b.sql`](15-security-and-governance/15.2-masking-policies-protect-columns-b.sql) |
| 15.2 Protecting data: tags, classification and policies | Row access policies: protect rows | [`15.2-row-access-policies-protect-rows.sql`](15-security-and-governance/15.2-row-access-policies-protect-rows.sql) |
| 15.3 Lineage, access history and authentication | Access history | [`15.3-access-history.sql`](15-security-and-governance/15.3-access-history.sql) |
| 15.4 Hands-on: govern the retail platform | Step 1: Create a governance schema and sample data | [`15.4-step-1-create-a-governance-schema-and-sampl.sql`](15-security-and-governance/15.4-step-1-create-a-governance-schema-and-sampl.sql) |
| 15.4 Hands-on: govern the retail platform | Step 2: Create the roles for this lab | [`15.4-step-2-create-the-roles-for-this-lab.sql`](15-security-and-governance/15.4-step-2-create-the-roles-for-this-lab.sql) |
| 15.4 Hands-on: govern the retail platform | Step 3: Tag the email column | [`15.4-step-3-tag-the-email-column.sql`](15-security-and-governance/15.4-step-3-tag-the-email-column.sql) |
| 15.4 Hands-on: govern the retail platform | Step 4: Create and attach the policies | [`15.4-step-4-create-and-attach-the-policies.sql`](15-security-and-governance/15.4-step-4-create-and-attach-the-policies.sql) |
| 15.4 Hands-on: govern the retail platform | Step 5: Test as different roles | [`15.4-step-5-test-as-different-roles.sql`](15-security-and-governance/15.4-step-5-test-as-different-roles.sql) |

## Chapter 16: Time Travel, Fail-safe, Cloning and Replication

| Section | Listing | File |
|---|---|---|
| 16.1 The data lifecycle: Time Travel and Fail-safe | Time Travel | [`16.1-time-travel-a.sql`](16-time-travel-and-cloning/16.1-time-travel-a.sql) |
| 16.1 The data lifecycle: Time Travel and Fail-safe | Time Travel | [`16.1-time-travel-b.sql`](16-time-travel-and-cloning/16.1-time-travel-b.sql) |
| 16.2 Zero-copy cloning for development and test |  | [`16.2-zero-copy-cloning-for-development-and-test.sql`](16-time-travel-and-cloning/16.2-zero-copy-cloning-for-development-and-test.sql) |
| 16.3 Replication and failover | Building blocks | [`16.3-building-blocks.sql`](16-time-travel-and-cloning/16.3-building-blocks.sql) |
| 16.4 Hands-on: recover from mistakes and clone an environment | Step 1: Make a mistake on purpose | [`16.4-step-1-make-a-mistake-on-purpose.sql`](16-time-travel-and-cloning/16.4-step-1-make-a-mistake-on-purpose.sql) |
| 16.4 Hands-on: recover from mistakes and clone an environment | Step 2: Look at the past and restore | [`16.4-step-2-look-at-the-past-and-restore.sql`](16-time-travel-and-cloning/16.4-step-2-look-at-the-past-and-restore.sql) |
| 16.4 Hands-on: recover from mistakes and clone an environment | Step 3: Drop and undrop | [`16.4-step-3-drop-and-undrop.sql`](16-time-travel-and-cloning/16.4-step-3-drop-and-undrop.sql) |
| 16.4 Hands-on: recover from mistakes and clone an environment | Step 4: Clone production for development | [`16.4-step-4-clone-production-for-development.sql`](16-time-travel-and-cloning/16.4-step-4-clone-production-for-development.sql) |
| 16.4 Hands-on: recover from mistakes and clone an environment | Step 5: Clean up | [`16.4-step-5-clean-up.sql`](16-time-travel-and-cloning/16.4-step-5-clean-up.sql) |

## Chapter 17: Performance Tuning

| Section | Listing | File |
|---|---|---|
| 17.1 Reading the Query Profile | Finding slow queries at scale | [`17.1-finding-slow-queries-at-scale.sql`](17-performance-tuning/17.1-finding-slow-queries-at-scale.sql) |
| 17.2 Pruning, clustering and search optimization | Clustering keys | [`17.2-clustering-keys-a.sql`](17-performance-tuning/17.2-clustering-keys-a.sql) |
| 17.2 Pruning, clustering and search optimization | Clustering keys | [`17.2-clustering-keys-b.sql`](17-performance-tuning/17.2-clustering-keys-b.sql) |
| 17.2 Pruning, clustering and search optimization | Search optimization | [`17.2-search-optimization.sql`](17-performance-tuning/17.2-search-optimization.sql) |
| 17.4 Hands-on: tune a slow query | Step 1: Prepare | [`17.4-step-1-prepare.sql`](17-performance-tuning/17.4-step-1-prepare.sql) |
| 17.4 Hands-on: tune a slow query | Step 2: A filter that prunes vs one that may not | [`17.4-step-2-a-filter-that-prunes-vs-one-that-may.sql`](17-performance-tuning/17.4-step-2-a-filter-that-prunes-vs-one-that-may.sql) |
| 17.4 Hands-on: tune a slow query | Step 3: Make a query spill, then fix it | [`17.4-step-3-make-a-query-spill-then-fix-it-a.sql`](17-performance-tuning/17.4-step-3-make-a-query-spill-then-fix-it-a.sql) |
| 17.4 Hands-on: tune a slow query | Step 3: Make a query spill, then fix it | [`17.4-step-3-make-a-query-spill-then-fix-it-b.sql`](17-performance-tuning/17.4-step-3-make-a-query-spill-then-fix-it-b.sql) |
| 17.4 Hands-on: tune a slow query | Step 4: See the warehouse cache | [`17.4-step-4-see-the-warehouse-cache.sql`](17-performance-tuning/17.4-step-4-see-the-warehouse-cache.sql) |
| 17.4 Hands-on: tune a slow query | Step 5: Clean up | [`17.4-step-5-clean-up.sql`](17-performance-tuning/17.4-step-5-clean-up.sql) |

## Chapter 18: Cost Management and FinOps

| Section | Listing | File |
|---|---|---|
| 18.1 Where the money goes | Credits by warehouse | [`18.1-credits-by-warehouse.sql`](18-cost-and-finops/18.1-credits-by-warehouse.sql) |
| 18.1 Where the money goes | Credits by service | [`18.1-credits-by-service.sql`](18-cost-and-finops/18.1-credits-by-service.sql) |
| 18.1 Where the money goes | Credits by query | [`18.1-credits-by-query.sql`](18-cost-and-finops/18.1-credits-by-query.sql) |
| 18.2 Controls: resource monitors, budgets and warehouse settings | Resource monitors | [`18.2-resource-monitors.sql`](18-cost-and-finops/18.2-resource-monitors.sql) |
| 18.2 Controls: resource monitors, budgets and warehouse settings | Tagging for chargeback | [`18.2-tagging-for-chargeback.sql`](18-cost-and-finops/18.2-tagging-for-chargeback.sql) |
| 18.4 Hands-on: build a cost dashboard and guardrails | Step 1: Give the engineering role access to usage data | [`18.4-step-1-give-the-engineering-role-access-to.sql`](18-cost-and-finops/18.4-step-1-give-the-engineering-role-access-to.sql) |
| 18.4 Hands-on: build a cost dashboard and guardrails | Step 2: Add guardrails to every lab warehouse | [`18.4-step-2-add-guardrails-to-every-lab-warehous.sql`](18-cost-and-finops/18.4-step-2-add-guardrails-to-every-lab-warehous.sql) |
| 18.4 Hands-on: build a cost dashboard and guardrails | Step 4: Create cost views | [`18.4-step-4-create-cost-views.sql`](18-cost-and-finops/18.4-step-4-create-cost-views.sql) |
| 18.4 Hands-on: build a cost dashboard and guardrails | Step 6: Set an alert | [`18.4-step-6-set-an-alert.sql`](18-cost-and-finops/18.4-step-6-set-an-alert.sql) |

## Chapter 19: DevOps for Data: CI/CD, Testing and Observability

| Section | Listing | File |
|---|---|---|
| 19.1 Code in Git and the CI/CD pipeline | Everything is code | [`19.1-everything-is-code.txt`](19-devops-cicd-observability/19.1-everything-is-code.txt) |
| 19.1 Code in Git and the CI/CD pipeline | Connecting Git to Snowflake | [`19.1-connecting-git-to-snowflake.sql`](19-devops-cicd-observability/19.1-connecting-git-to-snowflake.sql) |
| 19.2 Testing data: dbt tests and data metric functions | Continuous monitoring with data metric functions | [`19.2-continuous-monitoring-with-data-metric-funct.sql`](19-devops-cicd-observability/19.2-continuous-monitoring-with-data-metric-funct.sql) |
| 19.3 Observability: logs, traces and alerts | Event tables: logs and traces from your code | [`19.3-event-tables-logs-and-traces-from-your-code.sql`](19-devops-cicd-observability/19.3-event-tables-logs-and-traces-from-your-code.sql) |
| 19.4 Hands-on: a GitHub Actions pipeline and quality checks | Step 1: Create a CI service user | [`19.4-step-1-create-a-ci-service-user.sql`](19-devops-cicd-observability/19.4-step-1-create-a-ci-service-user.sql) |
| 19.4 Hands-on: a GitHub Actions pipeline and quality checks | Step 2: The pull request workflow | [`19.4-github-workflows-ci.yml`](19-devops-cicd-observability/19.4-github-workflows-ci.yml) |
| 19.4 Hands-on: a GitHub Actions pipeline and quality checks | Step 4: Add quality monitoring | [`19.4-step-4-add-quality-monitoring-a.sql`](19-devops-cicd-observability/19.4-step-4-add-quality-monitoring-a.sql) |
| 19.4 Hands-on: a GitHub Actions pipeline and quality checks | Step 4: Add quality monitoring | [`19.4-step-4-add-quality-monitoring-b.sql`](19-devops-cicd-observability/19.4-step-4-add-quality-monitoring-b.sql) |

## Chapter 20: AI-Assisted Data Engineering

| Section | Listing | File |
|---|---|---|
| 20.1 AI functions inside pipelines |  | [`20.1-ai-functions-inside-pipelines.sql`](20-ai-assisted-engineering/20.1-ai-functions-inside-pipelines.sql) |
| 20.2 Semantic views: AI-ready data |  | [`20.2-semantic-views-ai-ready-data-a.sql`](20-ai-assisted-engineering/20.2-semantic-views-ai-ready-data-a.sql) |
| 20.2 Semantic views: AI-ready data |  | [`20.2-semantic-views-ai-ready-data-b.sql`](20-ai-assisted-engineering/20.2-semantic-views-ai-ready-data-b.sql) |
| 20.4 Hands-on: enrich reviews with AI and publish a semantic view | Step 1: Load sample reviews | [`20.4-step-1-load-sample-reviews.sql`](20-ai-assisted-engineering/20.4-step-1-load-sample-reviews.sql) |
| 20.4 Hands-on: enrich reviews with AI and publish a semantic view | Step 2: Enrich incrementally with a dynamic table | [`20.4-step-2-enrich-incrementally-with-a-dynamic.sql`](20-ai-assisted-engineering/20.4-step-2-enrich-incrementally-with-a-dynamic.sql) |
| 20.4 Hands-on: enrich reviews with AI and publish a semantic view | Step 3: Summarize across rows | [`20.4-step-3-summarize-across-rows.sql`](20-ai-assisted-engineering/20.4-step-3-summarize-across-rows.sql) |
| 20.4 Hands-on: enrich reviews with AI and publish a semantic view | Step 6: Clean up | [`20.4-step-6-clean-up.sql`](20-ai-assisted-engineering/20.4-step-6-clean-up.sql) |
