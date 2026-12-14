#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
# Only use a trusted repository .env file. It is sourced as Bash.
if [[ -f "$ROOT/.env" ]]; then source "$ROOT/.env"; fi
: "${PROJECT_ID:?Set PROJECT_ID in the environment or repository .env}"
[[ "$PROJECT_ID" =~ ^[a-z][a-z0-9-]{4,28}[a-z0-9]$ ]] || { echo "Invalid project ID" >&2; exit 2; }
BQ_DATASET=${BQ_DATASET:-manuguard_ds}
[[ "$BQ_DATASET" =~ ^[A-Za-z_][A-Za-z0-9_]*$ ]] || { echo 'Invalid dataset name' >&2; exit 2; }
dataset="$PROJECT_ID:$BQ_DATASET"
# ManuGuard AI | Preview by default. --delete-dataset requires typed confirmation.
# This does not stop runtimes, revoke IAM grants or disable APIs.
echo "Target: $dataset"
echo "Deletion removes ALL tables, views and models in this dataset, including unrelated assets."
if [[ $# == 0 ]]; then echo "Preview only. No resources changed."; exit 0; fi
[[ $# == 1 && $1 == --delete-dataset ]] || exit 2
bq --project_id="$PROJECT_ID" show "$dataset"
bq --project_id="$PROJECT_ID" ls "$dataset"
read -r -p "Type $dataset to delete the entire dataset: " answer
if [[ "$answer" != "$dataset" ]]; then echo "Canceled."; exit 1; fi
bq --project_id="$PROJECT_ID" rm -r -f -d "$dataset"
echo "Deleted $dataset. Check notebook and Spark runtimes separately."
