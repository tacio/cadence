#!/usr/bin/env bash
# Load base_user_day (and int_user_activity_daily) month by month, from window_start to window_end.
#
# Why batches: one full refresh of Sep 2024 to Apr 2025 scans ~50 GiB of GH Archive in a single query,
# over the prod target's maximum_bytes_billed (10 GiB). Each month is 5.7 to 6.9 GiB. The first month is a
# --full-refresh (creates the table); every later month is a normal incremental run whose load_end moves
# forward, so it only reads the new days (plus the one-day lookback).
#
# Usage: scripts/backfill_base_user_day.sh [target, default prod] [first month, default window_start]
set -euo pipefail
target="${1:-prod}"
: "${GCP_PROJECT:?set GCP_PROJECT to your project id}"
dbt=".venv/bin/dbt"
window_start=$(grep -E '^\s+window_start:' dbt_project.yml | grep -oE '[0-9]{4}-[0-9]{2}-[0-9]{2}')
window_end=$(grep -E '^\s+window_end:' dbt_project.yml | grep -oE '[0-9]{4}-[0-9]{2}-[0-9]{2}')
month="${2:-$window_start}"
first=1
[[ -n "${2:-}" ]] && first=0

"$dbt" seed --target "$target"   # int_user_activity_daily joins the event_type_tiers seed

while [[ "$month" < "$window_end" || "$month" == "$window_end" ]]; do
  month_end=$(date -d "$month +1 month -1 day" +%F)
  [[ "$month_end" > "$window_end" ]] && month_end="$window_end"
  flags=()
  (( first )) && flags=(--full-refresh)
  echo "== loading up to $month_end ${flags[*]:-}"
  "$dbt" run --target "$target" -s base_user_day stg_gharchive__user_day int_user_activity_daily "${flags[@]}" \
    --vars "{load_end: '$month_end'}"
  first=0
  month=$(date -d "$month +1 month" +%F)
done
