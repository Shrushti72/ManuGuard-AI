-- ManuGuard AI | Run notebook PySpark Stage 5 first to create risk segments and cluster profiles.
-- Replaces the integrated view.
-- Replace {{PROJECT_ID}} and {{BQ_DATASET}} (normally manuguard_ds) before execution.

CREATE OR REPLACE VIEW `{{PROJECT_ID}}.{{BQ_DATASET}}.manufacturing_integrated_intelligence` AS
SELECT
  p.udi AS machine_observation_id,
  p.product_type,
  p.air_temperature_k,
  p.process_temperature_k,
  p.rotational_speed_rpm,
  p.torque_nm,
  p.tool_wear_min,
  p.temperature_difference_k,
  p.mechanical_power_w,
  p.tool_wear_torque,
  p.predicted_machine_failure,
  p.failure_probability AS individual_failure_risk_score,
  p.risk_category AS individual_risk_category,
  s.cluster_id AS spark_cluster_id,
  s.operational_risk_segment AS spark_operational_risk_segment,
  c.historical_failure_rate_pct AS historical_cluster_failure_rate_pct
FROM
  `{{PROJECT_ID}}.{{BQ_DATASET}}.manufacturing_predictions` p
LEFT JOIN
  `{{PROJECT_ID}}.{{BQ_DATASET}}.manufacturing_risk_segments` s
ON
  p.udi = s.udi
LEFT JOIN
  `{{PROJECT_ID}}.{{BQ_DATASET}}.manufacturing_cluster_profiles` c
ON
  s.cluster_id = c.cluster_id;
