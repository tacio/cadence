#!/usr/bin/env bash
# Run one SQL file against BigQuery with two guardrails:
#   1. a dry run first, printing the bytes it would scan
#   2. a hard cap (maximum_bytes_billed) so a mistake fails instead of billing
# Usage: scripts/run_sql.sh sql/01_user_day.sql [max_gib, default 20]
set -euo pipefail
file="$1"; max_gib="${2:-20}"
project="${GCP_PROJECT:?set GCP_PROJECT to your project id}"
max_bytes=$(( max_gib * 1024 * 1024 * 1024 ))

bytes=$(bq --project_id="$project" query --use_legacy_sql=false --dry_run --format=json < "$file" 2>/dev/null \
  | python3 -c 'import sys,json; print(json.load(sys.stdin)["statistics"]["totalBytesProcessed"])')
echo "dry run: $file would scan $(python3 -c "print(f'{$bytes/2**30:.3f}')") GiB (cap ${max_gib} GiB)"
if (( bytes > max_bytes )); then echo "over the cap, not running"; exit 1; fi

[[ "${DRY_RUN_ONLY:-0}" == 1 ]] && exit 0
bq --headless --project_id="$project" query --use_legacy_sql=false --maximum_bytes_billed="$max_bytes" < "$file"
