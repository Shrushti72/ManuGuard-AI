#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
# Only use a trusted repository .env file. It is sourced as Bash.
if [[ -f "$ROOT/.env" ]]; then source "$ROOT/.env"; fi
: "${PROJECT_ID:?Set PROJECT_ID in the environment or repository .env}"
[[ "$PROJECT_ID" =~ ^[a-z][a-z0-9-]{4,28}[a-z0-9]$ ]] || { echo "Invalid project ID" >&2; exit 2; }
# ManuGuard AI | Preview with no arguments. --apply enables APIs.
# Add --grant to bind project roles to PRINCIPAL_EMAIL=user:you@example.com.
# Optional --spark enables Dataproc. Runtime-specific permissions stay separate.
apply=no; grant=no; spark=no
for option in "$@"; do
  case "$option" in
    --apply) apply=yes ;;
    --grant) grant=yes ;;
    --spark) spark=yes ;;
    *) echo "Usage: $0 [--apply] [--grant] [--spark]" >&2; exit 2 ;;
  esac
done
apis=(bigquery bigquerystorage cloudaicompanion dataform aiplatform compute dataplex storage)
if [[ $spark == yes ]]; then apis+=(dataproc); fi
services=()
for api in "${apis[@]}"; do services+=("$api.googleapis.com"); done
roles=(roles/bigquery.studioUser roles/aiplatform.colabEnterpriseUser roles/cloudaicompanion.user)
echo "ManuGuard project: $PROJECT_ID"
echo "Enable: ${services[*]}"
if [[ $grant == yes ]]; then
  : "${PRINCIPAL_EMAIL:?Set PRINCIPAL_EMAIL to user:you@example.com}"
  [[ "$PRINCIPAL_EMAIL" =~ ^(user|serviceAccount):[^[:space:]@]+@[^[:space:]@]+$ ]] || exit 2
  echo "Project-level grants for $PRINCIPAL_EMAIL: ${roles[*]}"
fi
if [[ $apply != yes ]]; then echo "Preview only. Add --apply to proceed."; exit 0; fi
gcloud services enable "${services[@]}" --project="$PROJECT_ID"
if [[ $grant == yes ]]; then
  for role in "${roles[@]}"; do
    gcloud projects add-iam-policy-binding "$PROJECT_ID" --member="$PRINCIPAL_EMAIL" \
      --role="$role" --condition=None --quiet >/dev/null
  done
fi
echo "Check dataset write access and runtime service-account permissions separately."
