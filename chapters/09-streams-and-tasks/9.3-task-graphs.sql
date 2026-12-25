CREATE TASK silver_orders_task WAREHOUSE = TRANSFORM_WH AFTER root_task AS ...;
CREATE TASK silver_lines_task  WAREHOUSE = TRANSFORM_WH AFTER root_task AS ...;
CREATE TASK gold_fact_task     WAREHOUSE = TRANSFORM_WH
  AFTER silver_orders_task, silver_lines_task AS ...;
CREATE TASK finalizer_task     WAREHOUSE = TRANSFORM_WH FINALIZE = root_task AS ...;
