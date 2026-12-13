---
name: manufacturing-predictive-maintenance
description: Build manufacturing predictive maintenance pipelines using BigQuery, XGBoost, PySpark, SHAP and Data Studio. Use for equipment failure prediction, operational risk segmentation and maintenance intelligence.
---

# ManuGuard AI - Predictive Maintenance Skill

## Objective

Transform manufacturing sensor data into actionable
equipment risk intelligence using Google Cloud.

## Agent Instructions

When the user requests manufacturing predictive
maintenance analysis, execute the following workflow.

### Stage 1 - Data Ingestion

- Identify the Google Cloud project and BigQuery dataset.
- Inspect the manufacturing table schema.
- Validate sensor measurements, identifiers and labels.
- Check missing values and duplicate observations.

### Stage 2 - Exploratory Analysis

- Analyze machine failure distribution.
- Compare sensor measurements across failure classes.
- Engineer temperature difference, mechanical power
  and tool wear torque features.
- Exclude failure subtype labels to prevent leakage.

### Stage 3 - Predictive Modeling

- Create a reproducible stratified train-test split.
- Train baseline classification models and XGBoost.
- Address class imbalance using class weights.
- Evaluate recall, precision, F1 and PR-AUC.
- Generate individual equipment risk scores.
- Do not interpret uncalibrated scores as probabilities.

### Stage 4 - Explainable AI

- Use SHAP to identify important failure predictors.
- Explain global and individual risk drivers.
- Generate actionable maintenance recommendations.

### Stage 5 - Operational Risk Segmentation

- Standardize relevant numerical sensor features.
- Apply PySpark K-Means clustering.
- Generate operational cluster profiles.
- Calculate historical failure rates per cluster.
- Keep historical rates separate from model scores.

### Stage 6 - Data Governance

- Add meaningful table and column descriptions.
- Document units, model assumptions and limitations.
- Validate metadata completeness.

### Stage 7 - Integrated Intelligence

Create or validate these BigQuery assets:

- manufacturing_predictions
- manufacturing_risk_segments
- manufacturing_cluster_profiles
- manufacturing_integrated_intelligence

Join predictions and operational segments using
the unique manufacturing observation identifier.

### Stage 8 - Interactive Dashboard

Build an interactive dashboard containing:

- Scored observations
- High and critical risk alerts
- Mean risk score
- Equipment risk distribution
- Product type filter
- Risk category filter
- Equipment risk registry

Use BigQuery Data App publishing when available.
If publishing fails, create a Data Studio report
connected directly to the integrated BigQuery view.

## Validation Requirements

- Verify row counts and unique identifiers.
- Prevent training and testing data leakage.
- Validate joins and missing cluster assignments.
- Report actual model metrics without fabrication.
- Verify dashboard filters and sharing permissions.
- Request approval before creating billable resources.
- Never expose credentials or access tokens.

## Expected Outputs

- Reproducible analysis notebook
- Predictive maintenance model evaluation
- Explainable AI visualizations
- Operational risk segmentation
- Integrated BigQuery intelligence view
- Interactive maintenance dashboard

## Reference Implementation

ManuGuard AI demonstrates this workflow on
10,000 manufacturing observations, with 2,001
test observations, 127 high or critical alerts
and 94.12% failure detection recall.

These are reference implementation results,
not guaranteed outcomes for other datasets.
