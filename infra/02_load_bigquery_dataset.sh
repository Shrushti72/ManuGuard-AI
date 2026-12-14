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
# ManuGuard AI | bash infra/02_load_bigquery_dataset.sh [--check-local|--replace]
# Optional BQ_LOCATION sets the location for a NEW dataset (default US).
mode=${1:---load}
[[ $# -le 1 && "$mode" =~ ^--(check-local|load|replace)$ ]] || exit 2
csv="$ROOT/data/manufacturing.csv"
schema="$ROOT/data/manufacturing_schema.json"
if [[ ! -s "$csv" || ! -s "$schema" ]]; then
  echo "Missing input. Run python3 data/prepare_data.py from the repository root." >&2
  exit 1
fi
python3 - "$csv" "$schema" <<'PY'
import csv, json, sys, math
with open(sys.argv[2],encoding="utf-8") as f:
    schema=json.load(f)
names="udi product_id product_type air_temperature_k process_temperature_k rotational_speed_rpm torque_nm tool_wear_min machine_failure twf hdf pwf osf rnf".split()
with open(sys.argv[1],encoding="utf-8-sig",newline="") as f:
    reader=csv.reader(f)
    if next(reader,None)!=names or [x["name"] for x in schema]!=names:
        sys.exit("CSV and schema must match the ManuGuard column order")
    ids=set()
    failures=0
    for line,row in enumerate(reader,2):
        if (len(row)!=14 or not all(row) or int(row[0]) in ids or
            row[2] not in {"L","M","H"} or
            any(not math.isfinite(float(v)) or float(v)<0 for v in row[3:8]) or
            any(v not in {"0","1"} for v in row[8:])):
            sys.exit(f"Invalid or duplicate record at line {line}")
        ids.add(int(row[0]))
        failures+=int(row[8])
if (len(ids),failures)!=(10000,339):
    sys.exit("Expected 10,000 unique observations and 339 failures")
print("ManuGuard inputs verified: 14 columns, 10,000 rows, 339 failures.")
PY
if [[ $mode == --check-local ]]; then exit 0; fi
bqcmd=(bq --project_id="$PROJECT_ID")
if info=$("${bqcmd[@]}" --format=json show "$dataset" 2>&1); then
  location=$(python3 -c 'import json,sys; print(json.load(sys.stdin)["location"])' <<<"$info")
else
  if [[ "$info" != *"Not found: Dataset"* ]]; then echo "$info" >&2; exit 1; fi
  location=${BQ_LOCATION:-US}
  "${bqcmd[@]}" --location="$location" mk --dataset --description="ManuGuard AI predictive maintenance" "$dataset"
fi
bqcmd+=(--location="$location")
target="$dataset.manufacturing"
echo "Target: $target ($location)"
load=no
if info=$("${bqcmd[@]}" --format=json show "$target" 2>&1); then
  if [[ $mode == --replace ]]; then
    read -r -p "Type $target to overwrite the source table: " answer
    [[ "$answer" == "$target" ]] || exit 1
    load=yes
  else
    echo "Existing table retained. Checking its counts only."
  fi
elif [[ "$info" == *"Not found: Table"* ]]; then
  load=yes
else
  echo "$info" >&2; exit 1
fi
if [[ $load == yes ]]; then
  flags=()
  if [[ $mode == --replace ]]; then flags+=(--replace); fi
  "${bqcmd[@]}" load --source_format=CSV --skip_leading_rows=1 "${flags[@]}" "$target" "$csv" "$schema"
fi
"${bqcmd[@]}" query --use_legacy_sql=false "
ASSERT (SELECT COUNT(*) = 10000 AND COUNT(DISTINCT udi) = 10000
 AND COUNTIF(machine_failure = 1) = 339 AND COUNTIF(machine_failure = 0) = 9661
 FROM \`$PROJECT_ID.$BQ_DATASET.manufacturing\`) AS 'Unexpected ManuGuard counts';"
echo "Verified $target. Run the notebook to create models, predictions, segments and the integrated view."
