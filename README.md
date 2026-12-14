# ManuGuard AI

**Predictive maintenance on Google Cloud** · [Shrushti Wakchaure](https://github.com/Shrushti72) · Code Vipassana Skill Ville Challenge

ManuGuard AI uses temperature, rotational speed, torque and tool wear to flag manufacturing observations for inspection. It gives a maintenance reviewer two ways to investigate a flag. Which readings influenced the model’s prediction? How often did failures occur under similar operating conditions?

[Explore the notebook](notebooks/ManuGuard_AI.ipynb) · [Follow the implementation guide](docs/IMPLEMENTATION_GUIDE.md) · [Review the SQL](sql/) · [Run the tests](tests/README.md)

<img width="2172" height="724" alt="Six-Stage Predictive Maintenance Pipeline" src="https://github.com/user-attachments/assets/64e59461-ca3b-45a4-8108-55a2eae68744" />


**Dashboard status** — The interactive notebook preview supports product and risk filters, KPI cards and an observation registry. The Data Studio publishing attempt returned an error. The final stage above shows the intended destination.

## What the model caught

The boosted tree flagged **64 of the 68 recorded failures** in the held-out data. It missed 4 failures and raised 63 false alarms. A reviewer would therefore inspect 127 observations to find those 64 failures.

| Held-out result | Meaning |
| --- | --- |
| 2,001 observations | 68 failures and 1,933 healthy observations |
| 94.12% recall | 64 of 68 failures flagged |
| 50.39% precision | 64 of 127 alerts matched a recorded failure |
| 0.9382 PR-AUC | Area under the precision–recall curve |
| 0.9902 ROC-AUC | Area under the receiver operating characteristic curve |

The notebook compares class-weighted logistic regression and an XGBoost classifier in BigQuery ML. The results above come from the saved boosted-tree run. The AI4I dataset is synthetic. These results describe classification on held-out observations and do not establish how far in advance a failure can be predicted.

## Architecture

<img width="1680" height="936" alt="ManuGuard AI on Google Cloud" src="https://github.com/user-attachments/assets/3bd7a1e1-0f62-4da7-ab48-1163c7fe8b75" />


The diagram includes optional extensions. The reported run used AI4I 2020 as its only data source and BigQuery ML for classification. Additional external data and time-series forecasting are outside the reported evaluation.

### From sensor readings to a review queue

1. **Explore.** BigQuery Data Canvas compares failure rates by product type and plots torque against speed. The complete table contains 339 failures across 10,000 observations (3.39%).
2. **Prepare.** BigQuery DataFrames creates nine predictors using product type, five sensor readings and three engineered features. The stratified split assigns 7,999 rows to training and 2,001 to testing.
3. **Predict.** BigQuery ML compares two classifiers on the same holdout. The training queries exclude identifiers and the five failure-mode flags to prevent outcome leakage.
4. **Explain.** Global feature importance summarizes the model. Local attributions from `ML.EXPLAIN_PREDICT` show which features influenced an individual score.
5. **Segment.** PySpark standardizes eight numeric features and groups the full dataset into three operating segments using KMeans.
6. **Review.** The BigQuery view `manufacturing_integrated_intelligence` joins scored observations to segment profiles by observation and cluster IDs. The dashboard uses this view to filter the registry.

| Engineered feature | Calculation |
| --- | --- |
| Temperature difference (K) | Process temperature − air temperature |
| Mechanical power (W) | Torque (N·m) × rotational speed (RPM) × 2π / 60 |
| Wear–torque interaction | Tool wear (min) × torque (N·m) |

### Why the two risk labels matter

Of the 719 scored observations in the **High Risk** operating segment, **629 received a Low individual prediction**. A cluster groups similar sensor readings. Its historical failure rate describes the group. The individual model score determines which observations enter the review queue.

| Individual category | Model score | Observations |
| --- | --- | ---: |
| Low | Below 0.25 | 1,833 |
| Moderate | 0.25 to below 0.50 | 41 |
| High | 0.50 to below 0.75 | 51 |
| Critical | 0.75 or higher | 76 |

The High and Critical bands form the 127-observation queue. Each row represents an observation, so this count does not imply 127 distinct machines. The thresholds are illustrative and require site-specific validation before operational use.

## Reproduce the project

### 1. Check the repository locally

Use Python 3.10 or later. The local validator uses the standard library. Bash enables the shell syntax checks.

```bash
git clone https://github.com/Shrushti72/ManuGuard-AI.git
cd ManuGuard-AI
python tests/validate_project.py
```

The offline split test uses a substitute ordering function. Use the [BigQuery checks](tests/validate_bigquery.sql) to verify actual row membership and dashboard totals.

### 2. Prepare Google Cloud

Use an authenticated Cloud Shell or Bash session with the Google Cloud CLI and BigQuery CLI. Copy the template, then edit the local file to set your project ID and dataset location. Keep `.env` out of Git.

```bash
cp .env.example .env
```

The following commands preview the proposed API changes and check the prepared CSV locally.

```bash
bash infra/01_enable_apis_and_iam.sh --spark
bash infra/02_load_bigquery_dataset.sh --check-local
```

After reviewing the plan, run the following commands if you need to enable services and load the source table. Cloud jobs and runtimes can incur charges. The commands assume that your account already has the necessary permissions.

```bash
bash infra/01_enable_apis_and_iam.sh --spark --apply
bash infra/02_load_bigquery_dataset.sh
```

### 3. Run the notebook

Open [ManuGuard_AI.ipynb](notebooks/ManuGuard_AI.ipynb) in BigQuery Studio. Connect a compatible runtime, check the project ID and location in the notebook cells, and review the [Gemini instructions](config/custom_instructions.md). The shell configuration does not rewrite notebook cells.

Follow the [implementation guide](docs/IMPLEMENTATION_GUIDE.md) for the notebook sequence. The [SQL scripts](sql/) provide a separate route for selected steps. Replace `{{PROJECT_ID}}` and `{{BQ_DATASET}}` before running those scripts. Review any `CREATE OR REPLACE` statements first. Run the notebook’s PySpark stage before SQL 07 so both segment tables exist.

### 4. Verify the outputs

Run the applicable sections of [validate_bigquery.sql](tests/validate_bigquery.sql). Check that the partitions are disjoint, predictions cover the test set, and the integrated view retains one row per scored observation. Retraining can change exact results. Stop unused runtimes after saving your work.

## Credits and license

Copyright 2026 Shrushti Wakchaure. Original project code is available under the [Apache License 2.0](LICENSE).

The guided lab and repository structure draw on [Abirami Sukumaran’s Gemini Data Science Agent project](https://github.com/AbiramiSukumaran/project-01-data-science-agent), copyright 2026 Abirami Sukumaran. ManuGuard adapts the lab, prompts, infrastructure and validation workflow for manufacturing.

[AI4I 2020 Predictive Maintenance Dataset](https://doi.org/10.24432/C5HS5C), UCI Machine Learning Repository (2020), is distributed separately under [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). The prepared CSV uses BigQuery-compatible column names and normalized file formatting. The original observation values are preserved.
