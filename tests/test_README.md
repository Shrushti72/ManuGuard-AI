# ManuGuard AI validation

From the repository root run `python tests/validate_project.py` with Python 3.10+.
The suite uses the standard library. Bash syntax checks skip if Bash is unavailable.
Keep the three data files in data/, the reviewed seven SQL scripts in sql/, the three shell scripts in infra/, the guide at the repository root and its images in images/, and the notebook at notebooks/ManuGuard_AI.ipynb.

The checks cover CSV preparation, schema, class counts, Python syntax excluding notebook magics, shell syntax, SQL structure, model inputs, features, partition integrity, risk thresholds, documentation images and common credential patterns. Pattern checks cannot detect all secrets.

SQLite exercises the partition and risk logic offline. Its substitute ordering function tests the split sizes and disjointness, not exact BigQuery membership. The notebook's hash ordering can have ties. Preserve saved partitions for exact comparisons.

## BigQuery checks

SQL 02 creates training and test tables. SQL 03 trains both models. No separate train.py or duplicate CSV splits are required. The tests do not train or replace any resources.

Select the target project in BigQuery Studio. Run the sections of validate_bigquery.sql after the indicated stages. Change manuguard_ds if needed. Missing intermediate tables require the corresponding pipeline stage. The queries read data and may incur charges.

The expected training split has 7,999 rows including 271 failures. The test split has 2,001 rows including 68 failures. Compare the final counts with the original run (51 High and 76 Critical). Refit models may produce different results.
