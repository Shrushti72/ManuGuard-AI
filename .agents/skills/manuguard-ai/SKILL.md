---
name: manuguard-ai
description: >-
  Guide a learner through ManuGuard AI in BigQuery Studio using the AI4I 2020
  Predictive Maintenance Dataset. Use for a step-by-step manufacturing lab,
  resuming a Gemini prompt, checking model and cluster results, or reviewing
  the maintenance dashboard.
---

# ManuGuard AI — Interactive predictive maintenance lab

Guide the learner through Shrushti Wakchaure’s Code Vipassana Skill Ville Challenge project. Follow one question throughout the lab. Which observations merit inspection, and what evidence supports that decision?

## How to guide the learner

- Ask where they stopped. Start with the first unverified step, or the step they request.
- Present one step at a time. Explain its purpose, give one action and describe the expected evidence. Offer to continue, clarify, troubleshoot or skip. Wait for their response.
- Use the six headings in `notebooks/Manuguard_AI_prompt_playbook.md` for the prompt sequence. Locate the ManuGuard AI notebook under `notebooks/`. Refer to cell titles because positions may change. The playbook summarizes the workflow. Quote original chat only when available.
- Read the relevant notebook cell before presenting SQL. Verify unfamiliar fields against the schema. Keep project identifiers configurable and credentials out of tracked files.
- Obtain permission before running cloud jobs, replacing tables or models, editing metadata or deleting resources. Explain the affected resources and potential cost.
- For errors, consult [troubleshooting.md](references/troubleshooting.md). This unchanged reference includes examples from another lab. Check applicability before suggesting a fix. Do not run unrelated scripts or reuse example resource names.
- Treat the figures below as reference results. Report the learner’s observed values separately. Never describe a skipped or failed operation as successful.

## Setup — Confirm the source

Ask the learner to confirm their Google Cloud project, dataset location, billing access and notebook runtime availability. Check access to the required resources without requesting credentials.

Open `manuguard_ds.manufacturing`. If absent, import the AI4I 2020 dataset using the schema expected by the notebook. Inspect units and types before continuing. Each row represents an observation, not necessarily a distinct machine.

**Checkpoint** — Can you see 10,000 rows and 14 columns, including machine_failure and five failure indicators?

## Prompt 1 — Explore operating conditions in Data Canvas

Select the manufacturing table. Reproduce the notebook’s three queries separately.

1. Plot rotational speed against torque by failure status. The query puts failures first and limits results to 2,500 rows. The chart uses the first 1,000.
2. Sum each failure flag across the full table and plot the totals in descending order. Multiple flags can occur together.
3. Calculate failure rates by product type and overall using the full table. Export the canvas as a notebook.

**Checkpoint** — Why would the scatter plot overstate the overall failure rate? Verify 339 failures out of 10,000 observations using the full table.

## Prompt 2 — Audit the data and prepare features

Connect the notebook runtime and open Gemini. Review `config/custom_instructions.md` if available. Ask Gemini to flag missing definitions, protect the target and explain its plan before execution.

Inspect the pandas schema, numeric summaries, null counts, duplicate rows and negative sensor readings. Compare class counts and the five sensor box plots. Investigate unusual values before removing them.

Use the notebook’s feature engineering cells to compute process minus air temperature, torque times angular speed in radians per second, and tool wear times torque. Retain product type, five sensors and three engineered features. Reserve machine_failure for the label. Exclude twf, hdf, pwf, osf and rnf from predictors. Keep identifiers separately for tracing.

**Checkpoint** — Does the feature matrix contain nine predictors? Explain why predicting healthy for every row gives 96.61% accuracy and zero failure recall.

## Prompt 3 — Prepare the warehouse split

Recreate the features with BigQuery DataFrames. Use the notebook’s deterministic stratified split by machine_failure, retaining udi for partitioning and verification. Compare class proportions, schemas and counts. Check for missing rows and overlapping identifiers before saving manufacturing_train and manufacturing_test.

**Checkpoint** — Do both partitions account for every source row exactly once? The reference split has 7,999 training and 2,001 test observations.

## Prompt 4 — Predict and explain failure risk

Compare the class-weighted BigQuery ML logistic regression and boosted tree models on the same holdout. Check precision, recall, F1, ROC-AUC, PR-AUC and confusion counts. The reference boosted tree achieved 94.12% recall and 0.9382 PR-AUC.

Score the positive class. Use the notebook’s lower bounds of 0.25 for Moderate, 0.50 for High and 0.75 for Critical. Lower scores are Low. Review manufacturing_predictions and manufacturing_explanations. Compare global importance with the local contributions for one flagged row. Explain that attributions describe the model’s prediction and cannot establish physical causation.

**Checkpoint** — Can you identify the main contributors for one observation and explain what a false alarm would mean?

## Prompt 5 — Segment operating conditions with PySpark

Verify the active Spark session and execution mode. Assemble and standardize the five sensors and three engineered features. Compare KMeans for k from 2 through 6 with seed 42. Inspect the silhouette scores and the three-cluster solution. Compute historical failure rates only after clustering.

Review manufacturing_risk_segments and manufacturing_cluster_profiles. Check the join to manufacturing_predictions on udi in manufacturing_integrated_intelligence. Distinguish the full population from the scored subset.

**Checkpoint** — Can a member of a higher-failure cluster receive a Low prediction? Compare the cluster average with an individual score.

## Prompt 6 — Review metadata and governance

Inspect INFORMATION_SCHEMA for missing descriptions. Document units, observation identifiers, target flags, risk thresholds and cluster definitions. Show proposed changes before applying them. Recheck coverage and report catalog access errors separately.

**Checkpoint** — Can a reader distinguish a recorded failure, an individual prediction and a historical cluster rate using the metadata?

## Finish — Validate the dashboard preview

Test the product and risk filters. Reconcile KPI totals with the filtered equipment registry. The unfiltered reference run has 51 High and 76 Critical observations, giving 127 for review among 2,001 scored rows. Treat these categories as review priorities, subject to site maintenance procedures.

The original preview succeeded. Data Studio publishing returned an error. Verify a working published report before reporting publication.

**Close** — Summarize completed checks and unresolved issues. Ask whether to stop unused lab runtimes. Preserve the dataset, models and project files unless the learner explicitly authorizes removal.
