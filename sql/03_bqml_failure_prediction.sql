-- ManuGuard AI | Trains and replaces two BigQuery ML models. Training incurs charges.
-- Replace {{PROJECT_ID}} and {{BQ_DATASET}} (normally manuguard_ds) before execution.

CREATE OR REPLACE MODEL `{{PROJECT_ID}}.{{BQ_DATASET}}.failure_logistic_model`
OPTIONS (
  MODEL_TYPE = 'LOGISTIC_REG',
  INPUT_LABEL_COLS = ['machine_failure'],
  AUTO_CLASS_WEIGHTS = TRUE,
  DATA_SPLIT_METHOD = 'NO_SPLIT'
) AS
SELECT
  product_type,
  air_temperature_k,
  process_temperature_k,
  rotational_speed_rpm,
  torque_nm,
  tool_wear_min,
  temperature_difference_k,
  mechanical_power_w,
  tool_wear_torque,
  machine_failure
FROM
  `{{PROJECT_ID}}.{{BQ_DATASET}}.manufacturing_train`;

CREATE OR REPLACE MODEL `{{PROJECT_ID}}.{{BQ_DATASET}}.failure_boosted_tree_model`
OPTIONS (
  MODEL_TYPE = 'BOOSTED_TREE_CLASSIFIER',
  INPUT_LABEL_COLS = ['machine_failure'],
  AUTO_CLASS_WEIGHTS = TRUE,
  DATA_SPLIT_METHOD = 'NO_SPLIT',
  MAX_ITERATIONS = 50,
  MAX_TREE_DEPTH = 6,
  LEARN_RATE = 0.1,
  ENABLE_GLOBAL_EXPLAIN = TRUE
) AS
SELECT
  product_type,
  air_temperature_k,
  process_temperature_k,
  rotational_speed_rpm,
  torque_nm,
  tool_wear_min,
  temperature_difference_k,
  mechanical_power_w,
  tool_wear_torque,
  machine_failure
FROM
  `{{PROJECT_ID}}.{{BQ_DATASET}}.manufacturing_train`;
