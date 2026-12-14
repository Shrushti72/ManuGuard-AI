# Gemini Data Science Agent & BigQuery Data Canvas — Prompt Playbook

Use these exact copy-paste prompts during your live walkthrough. Each prompt is engineered around the **documented engine-routing keywords** verified in Google Cloud’s [Data Science Agent documentation](https://docs.cloud.google.com/bigquery/docs/colab-data-science-agent).

---

## Prompt 1 — BigQuery Data Canvas (9:00 AM Discovery)
**Surface:** BigQuery Studio → **Data Canvas**

1. In the **Search for data** box, search:
   ```text
   manuguard_ds
   ```
   Select `manufacturing` table.
2. Analyze manufacturing observations using natural language prompts:
   ```text
   Analyze machine operating conditions using rotational speed, torque, tool wear, and machine failure status. Calculate total occurrences of each failure mode (TWF, HDF, PWF, OSF, RNF). Calculate total observations, machine failures, healthy observations, and failure rate percentage grouped by product_type, including overall statistics.Order by failure rate descending.
   ```
3. Click **Visualize** and enter:
   ```text
   Create a scatter plot of rotational speed versus torque colored by machine failure status, a horizontal bar chart showing failure mode occurrences, and a bar chart showing machine failure rate (%) by product type.
   ```
4. Click **Export → Export as Notebook** (or open a fresh Colab Enterprise notebook) to move into deep ML modeling.

---

## Prompt 2 — Python / Pandas EDA + Manufacturing Data Quality Assessment

**Surface:** BigQuery Notebook → **Toggle Gemini in Colab** (`Gemini 3.0 Flash`)

**Data Attached:**
- Reference `@manufacturing` from `manuguard_ds` via `@mention` or **Add to Gemini → BigQuery tables**.

**Keyword Trigger:** *None (Python / pandas / seaborn)*

```text
Perform a comprehensive Exploratory Data Analysis on @manufacturing using Python, pandas, and seaborn.
1. Load the complete manufacturing dataset from BigQuery. Display dataset dimensions, column data types, and descriptive statistics.
2. Audit missing values, duplicate records, and invalid negative sensor readings.
3. Report overall class imbalance for the machine_failure target column and generate a count plot displaying observation counts and percentages.
4. Generate comparative box plots for air temperature, process temperature, rotational speed, torque, and tool wear grouped by machine failure status.
5. Summarize key findings, sensor distribution differences, potential anomalies, and manufacturing failure patterns.
```

---

## Prompt 3 — BigQuery DataFrames + Warehouse-Scale Feature Engineering

**Keyword Trigger:** `"BigQuery DataFrames"` / `"BigFrames"`

```text
Using BigQuery DataFrames (BigFrames), load YOUR_PROJECT_ID.manuguard_ds.manufacturing without downloading the full dataset into local pandas memory.
1. Initialize BigQuery DataFrames and verify the dataset schema, dimensions, and column data types.
2. Engineer three physics-based features: temperature_difference_k, mechanical_power_w, and tool_wear_torque using warehouse-native operations.
3. Prepare a model-ready dataset by excluding identifiers, redundant features, and target leakage columns (twf, hdf, pwf, osf, rnf).
4. Perform a reproducible 80:20 stratified train-test split based on machine_failure using deterministic hashing with UDI.
5. Verify class distribution, schema consistency, row counts, and zero overlap between training and testing datasets.
6. Persist the resulting datasets as manufacturing_train and manufacturing_test in BigQuery for subsequent predictive modeling.
```

---

## Prompt 4 — BigQuery ML SQL + Machine Failure Prediction + Explainable AI

**Keyword Trigger:** `"SQL"` and `"BigQuery ML"`

```text
Using BigQuery ML SQL:
1. Train a LOGISTIC_REG baseline model named YOUR_PROJECT_ID.manuguard_ds.failure_logistic_model and a BOOSTED_TREE_CLASSIFIER (XGBoost) model named YOUR_PROJECT_ID.manuguard_ds.failure_boosted_tree_model on YOUR_PROJECT_ID.manuguard_ds.manufacturing_train with machine_failure as the target, AUTO_CLASS_WEIGHTS = TRUE and DATA_SPLIT_METHOD = 'NO_SPLIT'. Enable ENABLE_GLOBAL_EXPLAIN = TRUE for the boosted tree model.
2. Evaluate both models on manufacturing_test using ML.EVALUATE. Compare precision, recall, F1-score, ROC-AUC, and PR-AUC. Generate confusion matrices, ROC curves, and precision-recall curves.
3. Generate individual machine failure probabilities using ML.PREDICT and classify observations into Low, Moderate, High, and Critical risk categories. Assign maintenance recommendations and persist the results in manufacturing_predictions.
4. Run ML.GLOBAL_EXPLAIN and ML.EXPLAIN_PREDICT (top 9 features) to analyze global feature importance and individual SHAP feature attributions. Visualize key failure drivers and persist the explanations in manufacturing_explanations.
```

---


## Prompt 5 — PySpark Distributed Operational Risk Segmentation

**Keyword Trigger:** `"Apache Spark"` / `"PySpark"`

```text
Using PySpark, load YOUR_PROJECT_ID.manuguard_ds.manufacturing into a distributed Spark DataFrame.
1. Engineer physics-based features and standardize eight numerical features using VectorAssembler and StandardScaler: air_temperature_k, process_temperature_k, rotational_speed_rpm, torque_nm, tool_wear_min, temperature_difference_k, mechanical_power_w, and tool_wear_torque.
2. Perform KMeans clustering for k=2 through k=6 (seed=42). Evaluate clustering performance using silhouette scores and select the three-cluster configuration (k=3).
3. Generate operational cluster profiles showing observation counts, average sensor measurements, engineered feature averages, and historical machine failure rates.
4. Persist the results in manufacturing_risk_segments and manufacturing_cluster_profiles. Integrate operational risk segments with manufacturing_predictions using UDI to create manufacturing_integrated_intelligence in BigQuery.
```

---

## Prompt 6 — Semantic Gap Analysis + Metadata Enrichment + Data Governance

**Keyword Trigger:** `"BigQuery"` / `"INFORMATION_SCHEMA"` / `"Knowledge Catalog"`

Ask the agent the following manufacturing intelligence question:

```text
Identify manufacturing observations that require immediate maintenance intervention based on predicted failure probability, operational risk segments, and historical failure patterns using @manufacturing_predictions and @manufacturing_risk_segments.
```

Evaluate whether the agent correctly interprets `failure_probability`, `risk_category`, `operational_risk_segment`, and manufacturing failure indicators without additional business context.

```text
1. Audit BigQuery tables and views in YOUR_PROJECT_ID.manuguard_ds using INFORMATION_SCHEMA to identify missing metadata and undocumented columns.
2. Generate meaningful business descriptions for manufacturing sensor measurements, engineered features, failure indicators, prediction probabilities, and operational risk categories.
3. Programmatically update BigQuery column descriptions and verify metadata enrichment coverage.
4. Assess Knowledge Catalog integration, semantic discoverability, and data governance capabilities across manufacturing intelligence assets.
```

This demonstrates how **metadata enrichment and semantic context** help Gemini interpret manufacturing data accurately and support reliable maintenance decision-making.

---
