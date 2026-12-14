-- ManuGuard AI | SQL adaptation of notebook cells 76 and 88.
-- Replaces features, train and test. The original hash ordering allows ties.
-- Reuse saved train/test tables for exact run comparisons.
-- Replace {{PROJECT_ID}} and {{BQ_DATASET}} (normally manuguard_ds) before execution.

CREATE TEMP TABLE prepared AS
WITH base_features AS (
  SELECT
    udi,
    product_type,
    air_temperature_k,
    process_temperature_k,
    rotational_speed_rpm,
    torque_nm,
    tool_wear_min,
    machine_failure,
    (process_temperature_k - air_temperature_k) AS temperature_difference_k,
    (torque_nm * rotational_speed_rpm * 2 * 3.141592653589793 / 60.0) AS mechanical_power_w,
    (tool_wear_min * torque_nm) AS tool_wear_torque
  FROM `{{PROJECT_ID}}.{{BQ_DATASET}}.manufacturing`
),
ordered_strata AS (
  SELECT
    *,
    ROW_NUMBER() OVER(
      PARTITION BY machine_failure
      ORDER BY ABS(MOD(FARM_FINGERPRINT(CAST(udi AS STRING)), 10000))
    ) AS row_num,
    COUNT(*) OVER(PARTITION BY machine_failure) AS stratum_total
  FROM base_features
)
SELECT
  *,
  (row_num / stratum_total) AS stratum_percentile
FROM ordered_strata;

CREATE OR REPLACE TABLE `{{PROJECT_ID}}.{{BQ_DATASET}}.manufacturing_features` AS
SELECT product_type, air_temperature_k, process_temperature_k, rotational_speed_rpm,
  torque_nm, tool_wear_min, temperature_difference_k, mechanical_power_w,
  tool_wear_torque, machine_failure
FROM prepared;

CREATE OR REPLACE TABLE `{{PROJECT_ID}}.{{BQ_DATASET}}.manufacturing_train` AS
SELECT udi, product_type, air_temperature_k, process_temperature_k, rotational_speed_rpm,
  torque_nm, tool_wear_min, temperature_difference_k, mechanical_power_w,
  tool_wear_torque, machine_failure
FROM prepared WHERE stratum_percentile <= 0.80;

CREATE OR REPLACE TABLE `{{PROJECT_ID}}.{{BQ_DATASET}}.manufacturing_test` AS
SELECT udi, product_type, air_temperature_k, process_temperature_k, rotational_speed_rpm,
  torque_nm, tool_wear_min, temperature_difference_k, mechanical_power_w,
  tool_wear_torque, machine_failure
FROM prepared WHERE stratum_percentile > 0.80;

SELECT stratum_percentile <= 0.80 AS is_train, COUNT(*) AS observations,
  SUM(machine_failure) AS failures FROM prepared GROUP BY is_train;
