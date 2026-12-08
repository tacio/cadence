# Building the v0 dashboard in Looker Studio

About 45 minutes. Charts read only the small metric tables, never `user_day`,
so a public viewer costs a few MB per load (Looker Studio queries with the owner's credentials).

## 1. Connect the data
1. Open https://lookerstudio.google.com and choose **Blank report**.
2. Add data: **BigQuery**, then *My projects*, your project, dataset `cadence`, table `daily_metrics`. Add.
3. **Resource > Manage added data sources > Add a data source**, and add `kpi_monthly` and `monthly_lifecycle` the same way.
4. For each data source, open **Edit**, set **Data freshness** to 12 hours.

## 2. Page 1, Growth (Apr to Jun 2026)
**KPI tiles** (Scorecard, source `kpi_monthly`, filter `month = 2026-06-01`, comparison: previous row via a second scorecard or a calculated field):
- MAU (28d, month end): `mau_28d_month_end`
- Average DAU: `avg_dau`
- Stickiness: `avg_stickiness`, shown as percent
- Quick ratio: `quick_ratio`, 2 decimals

Under each tile, a text box with the one-line definition from the README metric table.

**Line chart**, source `daily_metrics`: dimension `metric_date`, metrics `dau`, `wau`, `mau`.
Date range Mar 28 to Jun 30 2026 (MAU starts once a full 28 days are loaded).

**Stacked bar**, source `monthly_lifecycle`: dimension `month`, breakdown dimension `lifecycle_state`,
metric `users` (SUM), Stacked. Churned is stored negative, so it draws below zero.
Colours: new, resurrected and retained in one hue family, churned in red.

## 3. Titles that state the finding
Name each chart after what it shows once the numbers are in, for example
"MAU fell 11% from April to June while stickiness held near 11%", not "DAU/WAU/MAU".

## 4. Share
**Share > Manage access > Anyone with the link can view.** Test the link in a private browser window.
