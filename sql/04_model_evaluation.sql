-- ManuGuard AI | Holdout metrics and confusion counts for both models.
-- Replace {{PROJECT_ID}} and {{BQ_DATASET}} (normally manuguard_ds) before execution.

SELECT
  COUNT(*) AS total_rows,
  SUM(CASE WHEN machine_failure = 0 THEN 1 ELSE 0 END) AS healthy_count,
  SUM(CASE WHEN machine_failure = 1 THEN 1 ELSE 0 END) AS failure_count,
  ROUND(SAFE_DIVIDE(SUM(machine_failure), COUNT(*)) * 100, 4) AS failure_rate_pct
FROM `{{PROJECT_ID}}.{{BQ_DATASET}}.manufacturing_test`;

SELECT
  'Logistic Regression' AS model_name,
  precision,
  recall,
  accuracy,
  f1_score,
  log_loss,
  roc_auc
FROM
  ML.EVALUATE(MODEL `{{PROJECT_ID}}.{{BQ_DATASET}}.failure_logistic_model`,
    TABLE `{{PROJECT_ID}}.{{BQ_DATASET}}.manufacturing_test`)
UNION ALL
SELECT
  'Boosted Tree' AS model_name,
  precision,
  recall,
  accuracy,
  f1_score,
  log_loss,
  roc_auc
FROM
  ML.EVALUATE(MODEL `{{PROJECT_ID}}.{{BQ_DATASET}}.failure_boosted_tree_model`,
    TABLE `{{PROJECT_ID}}.{{BQ_DATASET}}.manufacturing_test`);

-- SQL translation of the notebook's trapezoidal precision-recall area.
WITH scores AS (
  SELECT 'logistic' AS model_name, machine_failure, predicted_machine_failure,
    (SELECT prob FROM UNNEST(predicted_machine_failure_probs) WHERE label=1) AS score
  FROM ML.PREDICT(MODEL `{{PROJECT_ID}}.{{BQ_DATASET}}.failure_logistic_model`,
    TABLE `{{PROJECT_ID}}.{{BQ_DATASET}}.manufacturing_test`)
UNION ALL
  SELECT 'boosted_tree' AS model_name, machine_failure, predicted_machine_failure,
    (SELECT prob FROM UNNEST(predicted_machine_failure_probs) WHERE label=1) AS score
  FROM ML.PREDICT(MODEL `{{PROJECT_ID}}.{{BQ_DATASET}}.failure_boosted_tree_model`,
    TABLE `{{PROJECT_ID}}.{{BQ_DATASET}}.manufacturing_test`)
), points AS (
  SELECT model_name, score, SUM(machine_failure) AS positives, COUNT(*) AS n,
    COUNTIF(machine_failure=1 AND predicted_machine_failure=1) AS tp,
    COUNTIF(machine_failure=0 AND predicted_machine_failure=1) AS fp
  FROM scores GROUP BY model_name, score
), curve AS (
  SELECT *, SAFE_DIVIDE(SUM(positives) OVER w, SUM(n) OVER w) AS prec,
    SAFE_DIVIDE(SUM(positives) OVER w, SUM(positives) OVER (PARTITION BY model_name)) AS rec
  FROM points WINDOW w AS (PARTITION BY model_name ORDER BY score DESC)
), segments AS (
  SELECT *, (rec - LAG(rec,1,0.0) OVER w) * (prec + LAG(prec,1,1.0) OVER w) / 2 AS area
  FROM curve WINDOW w AS (PARTITION BY model_name ORDER BY score DESC)
)
SELECT model_name, SUM(area) AS pr_auc, SUM(tp) AS true_positives,
  SUM(fp) AS false_positives, SUM(positives-tp) AS false_negatives,
  SUM(n-positives-fp) AS true_negatives
FROM segments GROUP BY model_name;
