# ManuGuard AI — Step-by-step implementation and screenshot guide

**Shrushti Wakchaure** · Google Cloud Code Vipassana Skill Ville Challenge

Which manufacturing observations warrant inspection? ManuGuard AI combines recorded outcomes, individual failure predictions and operating conditions. This guide follows the six prompts in the project playbook and ends with a dashboard check.

## Prerequisites

- A Google Cloud project with BigQuery access, a notebook runtime and access to the Spark environment used for the clustering stage.
- The [AI4I 2020 dataset](https://doi.org/10.24432/C5HS5C), prepared as `data/manufacturing.csv` with `data/manufacturing_schema.json`.
- The project notebook `notebooks/ManuGuard_AI.ipynb`, the six-prompt playbook and `config/custom_instructions.md`.

The figures below describe the saved project run. Compare them with your own results. The SQL checks in this guide are additional verification queries.

## Step 1 — Configure the project

Choose a project and confirm the location of the BigQuery dataset and runtime. Replace project IDs in the notebook before running any cells. Create or select `manuguard_ds`. Check permissions for query jobs, table writes, model training and metadata updates. Review destinations before running any CREATE OR REPLACE statement.

## Step 2 — Load and validate the source

Create the table `manuguard_ds.manufacturing` from the prepared CSV. Supply the JSON schema and skip the header row. Run the following query with the intended project selected.

```sql
SELECT
  COUNT(*) AS observations,
  COUNT(DISTINCT udi) AS unique_ids,
  COUNTIF(machine_failure = 0) AS healthy,
  COUNTIF(machine_failure = 1) AS failures,
  ROUND(100 * SAFE_DIVIDE(COUNTIF(machine_failure = 1), COUNT(*)), 2) AS failure_pct
FROM `manuguard_ds.manufacturing`;
```

Expect 14 source columns, 10,000 unique observation IDs, 9,661 healthy rows and 339 failures (3.39%). Each UDI identifies an observation. Do not interpret the row count as a fleet size.

## Step 3 — Explore in Data Canvas · Prompt 1

1. Select the manufacturing table and plot rotational speed against torque by failure status.
2. Sum TWF, HDF, PWF, OSF and RNF separately. Chart the counts by failure mode.
3. Calculate the failure percentage for each product type and the overall population. Export the analysis as a notebook.

The scatter query orders failures first and limits results to 2,500 rows. Its chart displays the first 1,000. Use the full table for prevalence. Multiple failure flags can occur on one row.

## Step 4 — Audit the data with Gemini · Prompt 2

Connect the notebook runtime, open Gemini and review the custom instructions. Check the proposed execution plan before running it. The exported notebook groups the following analysis and preprocessing under Stage 2.

Inspect types, missing values, duplicate rows and negative readings. Plot class counts and compare the two temperatures, speed, torque and tool wear by failure state. A classifier predicting healthy for every row would reach 96.61% accuracy and miss all 339 failures.

## Step 5 — Prepare features and split the data · Prompt 3

Reproduce the pandas calculations with BigQuery DataFrames.

| Feature | Calculation |
|---|---|
| `temperature_difference_k` | Process temperature minus air temperature |
| `mechanical_power_w` | Torque × rotational speed in RPM × 2π / 60 |
| `tool_wear_torque` | Tool wear in minutes × torque |

Use the three engineered features, five sensor measurements and product type. Exclude identifiers and all five failure flags from predictors. Reserve `machine_failure` for the label. Retain `udi` for partition checks and later joins.

Apply the notebook’s deterministic stratified split. Check for disjoint IDs, consistent schemas and similar failure proportions. The reference tables contain 7,999 rows in `manufacturing_train` and 2,001 in `manufacturing_test`.

## Step 6 — Predict and explain failures · Prompt 4

Train the class-weighted logistic regression and boosted tree models with the prepared training split. Evaluate both on the same holdout. Review confusion counts, precision, recall, F1, ROC-AUC and PR-AUC. The project reported **94.12% recall** and **0.9382 PR-AUC** for the boosted tree.

Inspect global importance and local feature contributions. Compare a flagged observation with a lower-scoring one. The explanations describe the model’s behavior and do not establish the physical cause of a failure.

Check the positive-class scores in `manufacturing_predictions` and the local attributions in `manufacturing_explanations`.

| Individual category | Model score | Observations |
|---|---|---:|
| Low | Below 0.25 | 1,833 |
| Moderate | 0.25 to below 0.50 | 41 |
| High | 0.50 to below 0.75 | 51 |
| Critical | 0.75 or above | 76 |

## Step 7 — Segment operating conditions · Prompt 5

Verify the active Spark session. Assemble and standardize the eight numeric features from Step 5, excluding product type. Compare KMeans for k = 2 through 6 with seed 42. Review the silhouette scores and the selected three-cluster solution. Calculate historical failure rates after fitting.

Save `manufacturing_risk_segments` and `manufacturing_cluster_profiles`. Join segments with individual predictions on UDI. Confirm the integrated view has 2,001 distinct scored observations, even though clustering used all 10,000 source rows.

## Step 8 — Resolve the semantic gap · Prompt 6

Ask Gemini whether every observation in the High Risk segment requires the same priority. Then check the integrated view.

![ManuGuard AI distinguishes recorded failures, individual predictions and operating segments](images/semantic_gap_bridge.webp)

```sql
SELECT
  spark_operational_risk_segment,
  individual_risk_category,
  COUNT(*) AS observations
FROM `manuguard_ds.manufacturing_integrated_intelligence`
GROUP BY 1, 2
ORDER BY 1, 2;
```

The High Risk segment contained **719 scored observations**. Of these, 629 were Low, 18 Moderate, 25 High and 47 Critical. Filtering only by cluster would include 647 Low or Moderate observations and miss 55 High or Critical predictions in other clusters.

Document each field’s meaning, units, thresholds and population in BigQuery. Review descriptions before updating them, then repeat the metadata audit. Verify catalog discovery separately and record any access failures.

## Step 9 — Verify the dashboard and close the session

Clear product and risk filters. Verify that the High and Critical categories together yield **127 of 2,001 observations**. Check the registry against the selected filters. Use these bands for review under the site’s maintenance procedures.

The notebook dashboard preview succeeded. Data Studio publication returned an error. Keep the preview and publication statuses separate. Stop unused runtimes after saving your work.

## Screenshot checklist

| Capture | What to show |
|---|---|
| BigQuery and Data Canvas | Source schema, query and chart with labels |
| Gemini | Original execution plan before running the cells |
| Data quality | Class counts and sensor box plots |
| BigFrames | Partition sizes, class proportions and overlap check |
| BigQuery ML | Holdout metrics and a local explanation |
| Spark | Silhouette comparison and three cluster profiles |
| Governance | Field descriptions and the risk cross-tabulation |
| Dashboard | Filters, KPI cards and review registry in the preview |

Label exported plots as notebook outputs. The diagram above is an explanatory illustration. Redact personal account details before publishing screenshots.

## Troubleshooting

- **Counts differ.** Confirm the CSV header was skipped and the source query has no sampling limit.
- **Split sizes differ.** Compare the split logic and UDI type with the saved notebook before comparing model scores.
- **The join duplicates rows.** Check UDI uniqueness in each input before joining.
- **The preview works but publishing fails.** Retain the error message and verify destination access and data source configuration before retrying.
