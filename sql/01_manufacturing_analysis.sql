-- ManuGuard AI | Data Canvas queries. Only the scatter sample is limited.
-- Replace {{PROJECT_ID}} and {{BQ_DATASET}} (normally manuguard_ds) before execution.

SELECT
  udi,
  product_id,
  product_type,
  rotational_speed_rpm,
  torque_nm,
  tool_wear_min,
  machine_failure,
  CASE
    WHEN machine_failure = 1 THEN 'Failure'
    ELSE 'No Failure'
END
  AS failure_status
FROM
  `{{PROJECT_ID}}.{{BQ_DATASET}}.manufacturing`
ORDER BY
  machine_failure DESC,
  udi ASC
LIMIT
  2500;

SELECT
  failure_mode,
  failure_mode_name,
  total_occurrences
FROM (
  SELECT
    'TWF' AS failure_mode,
    'Tool Wear Failure (TWF)' AS failure_mode_name,
    SUM(twf) AS total_occurrences
  FROM
    `{{PROJECT_ID}}.{{BQ_DATASET}}.manufacturing`
  UNION ALL
  SELECT
    'HDF' AS failure_mode,
    'Heat Dissipation Failure (HDF)' AS failure_mode_name,
    SUM(hdf) AS total_occurrences
  FROM
    `{{PROJECT_ID}}.{{BQ_DATASET}}.manufacturing`
  UNION ALL
  SELECT
    'PWF' AS failure_mode,
    'Power Failure (PWF)' AS failure_mode_name,
    SUM(pwf) AS total_occurrences
  FROM
    `{{PROJECT_ID}}.{{BQ_DATASET}}.manufacturing`
  UNION ALL
  SELECT
    'OSF' AS failure_mode,
    'Overstrain Failure (OSF)' AS failure_mode_name,
    SUM(osf) AS total_occurrences
  FROM
    `{{PROJECT_ID}}.{{BQ_DATASET}}.manufacturing`
  UNION ALL
  SELECT
    'RNF' AS failure_mode,
    'Random Failures (RNF)' AS failure_mode_name,
    SUM(rnf) AS total_occurrences
  FROM
    `{{PROJECT_ID}}.{{BQ_DATASET}}.manufacturing`)
ORDER BY
  total_occurrences DESC;

SELECT
  product_type,
  COUNT(*) AS total_observations,
  SUM(machine_failure) AS total_failures,
  COUNT(*) - SUM(machine_failure) AS healthy_observations,
  ROUND(SAFE_DIVIDE(SUM(machine_failure), COUNT(*)) * 100, 2) AS failure_rate_pct,
  SUM(COUNT(*)) OVER() AS overall_total_observations,
  SUM(SUM(machine_failure)) OVER() AS overall_total_failures,
  SUM(COUNT(*) - SUM(machine_failure)) OVER() AS overall_healthy_observations,
  ROUND(SAFE_DIVIDE(SUM(SUM(machine_failure)) OVER(), SUM(COUNT(*)) OVER()) * 100, 2) AS overall_failure_rate_pct
FROM
  `{{PROJECT_ID}}.{{BQ_DATASET}}.manufacturing`
GROUP BY
  product_type
ORDER BY
  failure_rate_pct DESC;
