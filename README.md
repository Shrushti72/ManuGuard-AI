# ManuGuard AI

### Enterprise Predictive Maintenance & Manufacturing Risk Intelligence

Built for Google Cloud Code Vipassana — Skill Ville Challenge.

## Overview

ManuGuard AI is an end-to-end manufacturing intelligence
application that combines machine learning, explainable AI,
operational risk segmentation and interactive dashboards
to support proactive equipment maintenance.

## Live Dashboard

[Open ManuGuard AI Dashboard](https://datastudio.google.com/reporting/70c2ac3e-4bd1-4d3e-8603-fc2d96098793)

## Key Results

| Metric | Result |
|---|---:|
| Manufacturing observations | 10,000 |
| Scored test observations | 2,001 |
| Failure detection recall | 94.12% |
| PR-AUC | 0.9382 |
| High-risk observations | 51 |
| Critical-risk observations | 76 |
| Total active risk alerts | 127 |
| Operational clusters | 3 |

## Technology Stack

- Google Cloud BigQuery
- BigQuery Studio Notebooks
- Gemini
- Python and Pandas
- Scikit-learn and XGBoost
- PySpark K-Means
- SHAP Explainable AI
- Google Data Studio

## Architecture

```text
Manufacturing Sensor Dataset
            |
     Data Preprocessing
            |
     Google Cloud BigQuery
            |
   Exploratory Data Analysis
            |
      Feature Engineering
            |
   +--------+---------+
   |                  |
 XGBoost         PySpark K-Means
   |                  |
 SHAP            Risk Segmentation
   |                  |
   +--------+---------+
            |
 Integrated Intelligence View
            |
 Interactive Data Studio Dashboard
```

## Implementation

1. Manufacturing data ingestion and validation.
2. Exploratory analysis and feature engineering.
3. Warehouse-native stratified train-test splitting.
4. Classification and imbalanced failure prediction.
5. SHAP-based model explainability.
6. PySpark operational risk clustering.
7. BigQuery metadata and data governance.
8. Integrated manufacturing intelligence.
9. Interactive maintenance dashboard.

## BigQuery Assets

- manufacturing
- manufacturing_predictions
- manufacturing_risk_segments
- manufacturing_cluster_profiles
- manufacturing_integrated_intelligence

## Reusable Agent Skill

The repository includes a reusable manufacturing
predictive maintenance Agent Skill.

[View Agent Skill](skills/manufacturing-predictive-maintenance/SKILL.md)

The skill guides agents through data ingestion,
feature engineering, predictive modeling,
explainability, clustering, governance and
dashboard development.

Example invocation:

"Analyze my manufacturing sensor dataset using
the manufacturing-predictive-maintenance skill
and generate equipment risk intelligence."

The skill instructions are provided for reuse.
Independent agent execution testing is pending.

## Repository Structure

```text
ManuGuard-AI/
├── data/
├── notebooks/
│   ├── ManuGuard_AI.ipynb
│   └── ManuGuard_AI_Original.ipynb
├── src/
│   └── prepare_data.py
├── skills/
│   └── manufacturing-predictive-maintenance/
│       └── SKILL.md
└── README.md
```

## Getting Started

1. Create a Google Cloud project with BigQuery enabled.
2. Create a BigQuery dataset named manuguard_ds.
3. Prepare and upload the manufacturing dataset.
4. Import ManuGuard_AI.ipynb into BigQuery Studio.
5. Update project identifiers and dataset references.
6. Execute notebook stages sequentially.
7. Connect Data Studio to the integrated intelligence view.

## Dataset

AI4I 2020 Predictive Maintenance Dataset.

Source:
https://archive.ics.uci.edu/dataset/601/ai4i+2020+predictive+maintenance+dataset

The dataset contains synthetic manufacturing observations.

## Dashboard Features

- Dynamic KPI scorecards
- Equipment risk distribution
- Product type filtering
- Risk category filtering
- Equipment risk registry
- High and critical risk identification

## Deployment Note

Native BigQuery Data App publishing returned repeated
errors. An alternative Data Studio dashboard was
implemented directly using the BigQuery integrated
intelligence view.

## Limitations

- Results are based on a synthetic benchmark dataset.
- Class-weighted model scores are not calibrated
  failure probabilities.
- Production deployment requires real-world validation.
- Dashboard availability depends on cloud access
  and billing configuration.

## Author

Shrushti Wakchaure

Vishwakarma Institute of Technology, Pune

Mechanical Engineering | Data Analytics | AI/ML

Developed for Google Cloud Code Vipassana
Skill Ville Challenge.
