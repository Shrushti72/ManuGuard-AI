-- GoogleSQL. Select your project first. Run each section after its corresponding stage.
-- Read-only checks. BigQuery query charges may apply.
-- A. After SQL 02
ASSERT (SELECT COUNT(*)=10000 AND COUNT(DISTINCT udi)=10000
  AND COUNTIF(machine_failure=1)=339 AND COUNTIF(machine_failure=0)=9661
  FROM `manuguard_ds.manufacturing`) AS 'Unexpected source population';

ASSERT (SELECT COUNT(*)=7999 AND COUNTIF(machine_failure=1)=271
  FROM `manuguard_ds.manufacturing_train`) AS 'Training counts differ';
ASSERT (SELECT COUNT(*)=2001 AND COUNTIF(machine_failure=1)=68
  FROM `manuguard_ds.manufacturing_test`) AS 'Test counts differ';

ASSERT (
  WITH partitions AS (
    SELECT udi, machine_failure FROM `manuguard_ds.manufacturing_train`
    UNION ALL
    SELECT udi, machine_failure FROM `manuguard_ds.manufacturing_test`
  )
  SELECT COUNT(DISTINCT p.udi)=10000 AND COUNT(*)=10000
  FROM partitions p JOIN `manuguard_ds.manufacturing` m USING (udi, machine_failure)
) AS 'Duplicate, overlapping, missing or mislabeled observations';

-- B. After SQL 06
ASSERT (
  SELECT COUNT(*)=2001 AND COUNT(DISTINCT p.udi)=2001 AND COUNT(t.udi)=2001
    AND COUNTIF(p.failure_probability BETWEEN 0 AND 1)=2001
    AND COUNTIF(p.risk_category = CASE
      WHEN p.failure_probability < 0.25 THEN 'Low'
      WHEN p.failure_probability < 0.50 THEN 'Moderate'
      WHEN p.failure_probability < 0.75 THEN 'High'
      ELSE 'Critical' END)=2001
  FROM `manuguard_ds.manufacturing_predictions` p
  LEFT JOIN `manuguard_ds.manufacturing_test` t ON p.udi=t.udi
) AS 'Invalid test predictions or risk categories';

-- C. After Spark and SQL 07
ASSERT (SELECT COUNT(*)=10000 AND COUNT(DISTINCT udi)=10000
  AND COUNT(DISTINCT cluster_id)=3 AND COUNT(cluster_id)=10000
  FROM `manuguard_ds.manufacturing_risk_segments`) AS 'Invalid Spark assignments';

ASSERT (SELECT COUNT(*)=2001 AND COUNT(DISTINCT v.machine_observation_id)=2001
  AND COUNT(v.spark_operational_risk_segment)=2001
  AND COUNT(v.historical_cluster_failure_rate_pct)=2001
  AND COUNTIF(v.individual_risk_category=p.risk_category)=2001
  FROM `manuguard_ds.manufacturing_integrated_intelligence` v
  LEFT JOIN `manuguard_ds.manufacturing_predictions` p
    ON v.machine_observation_id=p.udi) AS 'Integrated view failed reconciliation';

-- Compare against the reference run. Retraining may change these counts.
SELECT individual_risk_category, COUNT(*) AS observations
FROM `manuguard_ds.manufacturing_integrated_intelligence`
GROUP BY individual_risk_category;
