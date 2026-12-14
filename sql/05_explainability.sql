-- ManuGuard AI | Feature importance and local attributions. Replaces manufacturing_explanations.
-- Replace {{PROJECT_ID}} and {{BQ_DATASET}} (normally manuguard_ds) before execution.

SELECT
  feature,
  importance_weight,
  importance_gain,
  importance_cover
FROM
  ML.FEATURE_IMPORTANCE(MODEL `{{PROJECT_ID}}.{{BQ_DATASET}}.failure_boosted_tree_model`)
ORDER BY
  importance_gain DESC;

CREATE OR REPLACE TABLE `{{PROJECT_ID}}.{{BQ_DATASET}}.manufacturing_explanations` AS
SELECT
  *
FROM
  ML.EXPLAIN_PREDICT(
    MODEL `{{PROJECT_ID}}.{{BQ_DATASET}}.failure_boosted_tree_model`,
    TABLE `{{PROJECT_ID}}.{{BQ_DATASET}}.manufacturing_test`,
    STRUCT(9 AS top_k_features)
  );
