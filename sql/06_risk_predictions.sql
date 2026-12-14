-- ManuGuard AI | Replaces manufacturing_predictions. SQL translation of notebook risk bands.
-- Action labels are illustrative and require qualified site review.
-- Replace {{PROJECT_ID}} and {{BQ_DATASET}} (normally manuguard_ds) before execution.

CREATE OR REPLACE TABLE `{{PROJECT_ID}}.{{BQ_DATASET}}.manufacturing_predictions` AS
WITH scored AS (
SELECT
  udi,
  product_type,
  air_temperature_k,
  process_temperature_k,
  rotational_speed_rpm,
  torque_nm,
  tool_wear_min,
  temperature_difference_k,
  mechanical_power_w,
  tool_wear_torque,
  machine_failure,
  predicted_machine_failure,
  (SELECT prob FROM UNNEST(predicted_machine_failure_probs) WHERE label = 1) AS failure_probability
FROM
  ML.PREDICT(MODEL `{{PROJECT_ID}}.{{BQ_DATASET}}.failure_boosted_tree_model`,
    TABLE `{{PROJECT_ID}}.{{BQ_DATASET}}.manufacturing_test`)
), classified AS (
  SELECT *, CASE
    WHEN failure_probability IS NULL THEN 'Unscored'
    WHEN failure_probability < 0.25 THEN 'Low'
    WHEN failure_probability < 0.50 THEN 'Moderate'
    WHEN failure_probability < 0.75 THEN 'High'
    ELSE 'Critical' END AS risk_category
  FROM scored
)
SELECT *, CASE risk_category
  WHEN 'Low' THEN 'Routine monitoring'
  WHEN 'Moderate' THEN 'Schedule diagnostic check'
  WHEN 'High' THEN 'Priority inspection (within 24 hours)'
  WHEN 'Critical' THEN 'Immediate emergency shutdown & overhaul'
  ELSE 'Review missing score' END AS recommended_action
FROM classified;

SELECT risk_category, COUNT(*) AS observations
FROM `{{PROJECT_ID}}.{{BQ_DATASET}}.manufacturing_predictions`
GROUP BY risk_category;
