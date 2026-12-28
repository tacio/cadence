// Grain: one JSON file for the page. Runs at build time, never in the browser.
// The CSV files beside it are exports of the mart_ tables (aggregates only, scripts/export_dashboard_data.sh). Nothing is recalculated here:
// the loader renames columns, drops the ones the page doesn't draw, and leaves out the warm-up month.
import {readFileSync} from "node:fs";

const firstDay = "2024-10-01";

function rows(name) {
  const [head, ...lines] = readFileSync(new URL(`${name}.csv`, import.meta.url), "utf8").trim().split(/\r?\n/);
  const cols = head.split(",");
  return lines.map((line) => {
    const cells = line.split(",");
    if (cells.length !== cols.length) throw new Error(`${name}: expected ${cols.length} cells in "${line}"`);
    return Object.fromEntries(cols.map((c, i) => [c, cells[i]]));
  });
}

const data = {
  daily: rows("kpi_daily")
    .filter((d) => d.metric_date >= firstDay)
    .map((d) => ({date: d.metric_date, dau: +d.dau, wau: +d.wau, mau: +d.mau})),
  monthly: rows("kpi_monthly").map((d) => ({
    month: d.month,
    mau: +d.mau_28d_month_end,
    dau: +d.avg_dau,
    stickiness: +d.avg_stickiness,
    quick: +d.quick_ratio
  })),
  lifecycle: rows("lifecycle_monthly").map((d) => ({month: d.month, state: d.lifecycle_state, users: +d.users})),
  retention: rows("cohort_retention").map((d) => ({
    month: d.cohort_month,
    after: +d.months_since_first,
    size: +d.cohort_size,
    rate: +d.retention_rate
  })),
  l28: rows("l28_month_end")
    .filter((d) => d.metric_date >= firstDay)
    .map((d) => ({month: `${d.metric_date.slice(0, 7)}-01`, days: +d.l28_days, users: +d.users, share: +d.share_of_mau})),
  accounts: rows("bot_share_monthly").map((d) => ({
    month: d.month,
    type: d.account_type,
    bot: d.is_likely_bot === "true",
    accounts: +d.accounts,
    events: +d.events
  }))
};

process.stdout.write(JSON.stringify(data));
