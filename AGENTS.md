# ManuGuard AI — Interactive lab mode

When a user asks to start the lab, walk through ManuGuard AI, learn the Gemini Data Science Agent or explore this repository, follow the [ManuGuard guided lab](.agents/skills/manuguard-dsa-lab/SKILL.md). For a specific coding or debugging request, work directly on the requested task.

Ask where the learner stopped. Present one step at a time, explain its purpose and show how to verify the result. Wait for the learner before moving on. Use the [implementation guide](docs/IMPLEMENTATION_GUIDE.md) for the sequence and the [notebook](notebooks/ManuGuard_AI.ipynb) for the actual implementation.

## SQL and model checks

- Read the relevant [SQL scripts](sql/) or notebook cells before quoting or running a query. Substitute `{{PROJECT_ID}}` and `{{BQ_DATASET}}` with the intended values. The default dataset is `manuguard_ds`. Check the schema or `INFORMATION_SCHEMA.COLUMNS` before writing custom SQL.
- Keep `udi` for tracing and joins. Exclude identifiers and failure flags from model inputs. Use `machine_failure` as the label.
- Run the notebook’s PySpark segmentation stage before SQL 07. Verify that the join preserves one row per scored observation. Explain the difference between a cluster’s historical failure rate and an individual prediction.
- Run `python tests/validate_project.py` from the repository root for local checks. Use [BigQuery validation](tests/validate_bigquery.sql) separately after the relevant cloud stages. Report which checks actually ran.

## Cloud operations and reporting

Keep credentials and local `.env` files out of Git. Confirm the target project and dataset before cloud operations. Explain the impact of model replacement, IAM changes or dataset deletion and obtain authorization before proceeding.

Distinguish saved notebook results from new runs. The original dashboard preview succeeded, but Data Studio publication returned an error. Only report publication after verifying the live report.
