#!/usr/bin/env bash
# Export the mart_ tables the dashboard reads into dashboard/src/data/*.csv (totals only, no accounts).
# Run it after a prod build that changes the marts, then rebuild the page (docs/dashboard.md).
# Each query is capped, so a mistake fails instead of billing. A full run bills about 60 MiB (10 MiB per table).
# Usage: scripts/export_dashboard_data.sh [dataset, default cadence]
set -euo pipefail
project="${GCP_PROJECT:?set GCP_PROJECT to your project id}"
dataset="${1:-cadence}"
out="$(cd "$(dirname "$0")/.." && pwd)/dashboard/src/data"
cap=$(( 20 * 1024 * 1024 ))
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

# name, then the query. Every file lands in $tmp first, so a failed query never leaves half of the data updated.
export_csv() {
  bq --headless --quiet --project_id="$project" query --use_legacy_sql=false --format=csv --max_rows=100000 \
    --maximum_bytes_billed="$cap" "$2" > "$tmp/$1.csv"
  local rows=$(( $(wc -l < "$tmp/$1.csv") - 1 ))
  (( rows > 0 )) || { echo "$1: no rows, nothing was replaced" >&2; exit 1; }
  echo "$1: $rows rows"
}

export_csv kpi_daily "
  select metric_date, dau, wau, mau
  from \`$project.$dataset.mart_kpi_daily\`
  order by metric_date"
export_csv kpi_monthly "
  select month, avg_dau, mau_28d_month_end, avg_stickiness, quick_ratio
  from \`$project.$dataset.mart_kpi_monthly\`
  order by month"
export_csv lifecycle_monthly "
  select month, lifecycle_state, users
  from \`$project.$dataset.mart_lifecycle_monthly\`
  order by month, lifecycle_state"
export_csv cohort_retention "
  select cohort_month, months_since_first, cohort_size, retention_rate
  from \`$project.$dataset.mart_cohort_retention\`
  order by cohort_month, months_since_first"
export_csv l28_month_end "
  select metric_date, l28_days, users, share_of_mau
  from \`$project.$dataset.mart_l28_histogram\`
  where is_month_end
  order by metric_date, l28_days"
export_csv bot_share_monthly "
  select month, account_type, is_likely_bot, accounts, events
  from \`$project.$dataset.mart_bot_share_monthly\`
  order by month, account_type"

mv "$tmp"/*.csv "$out/"
