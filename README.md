# GH Cadence

**GitHub, measured like a startup.** Every GitHub account in GH Archive is treated as a user of
GitHub, and this project tracks it the way a growth team would: DAU, WAU, MAU, stickiness, and
how many users are new, retained, resurrected or churned each month.

**Live dashboard:** [Data Studio report](https://datastudio.google.com/reporting/58b14bde-d917-4609-bb66-40aceed57d6e) (Google Data Studio, formerly Looker Studio)

![Dashboard, page 1](docs/dashboard.png)

## What it answers (Apr to Jun 2026, public events, bots removed)

- **Monthly users are shrinking.** 28-day MAU fell from 6.40M at the end of April to 5.69M at the end of June (-11%).
- **More users leave than arrive.** The quick ratio, (new + resurrected) / churned, was 0.94 in May and 0.86 in June. Below 1 means shrinking.
- **Most activity is one-off.** 55% to 57% of a month's active accounts are gone the next month, and stickiness (DAU / MAU) holds near 11%: the average active account shows up about 3 days in 28.

## Metric definitions

A user is a GitHub account (`actor.id`), excluding logins ending in `[bot]`. Active means at least one public event that UTC day.

| KPI | Definition | Table |
| --- | --- | --- |
| DAU | Distinct users active on a day | `daily_metrics` |
| WAU | Distinct users active in the 7 days ending that day | `daily_metrics` |
| MAU | Distinct users active in the 28 days ending that day | `daily_metrics` |
| Stickiness | DAU / MAU, averaged over the month | `daily_metrics`, `kpi_monthly` |
| New | Active this month, never seen before (since 1 Mar 2026) | `monthly_lifecycle` |
| Retained | Active this month and last month | `monthly_lifecycle` |
| Resurrected | Active this month, not last month, seen before | `monthly_lifecycle` |
| Churned | Active last month, not this month (negative bar) | `monthly_lifecycle` |
| Quick ratio | (new + resurrected) / churned | `kpi_monthly` |

Why 28 days for MAU: it holds exactly four of each weekday, so weekend dips cancel out.
"New" depends on how far back history goes. March is loaded only as a warm-up and hidden, and v2 replaces it with a full-history first-seen date.

## How it works (v0)

```
githubarchive.day.2026*  (public, ~3.7M events/day)
   │  3 columns, 122 day tables, 12.7 GiB scanned once
   ▼
cadence.user_day          82.5M rows, one per user per day, partitioned by date
   ▼
daily_metrics · monthly_lifecycle · kpi_monthly   (tiny tables the dashboard reads)
```

The dashboard reads only the three small tables. Build steps: [docs/dashboard-guide.html](docs/dashboard-guide.html).

Four SQL files in [`sql/`](sql), run in order with [`scripts/run_sql.sh`](scripts/run_sql.sh), which dry-runs every query and refuses to run past a byte cap.

## Engineering highlights

- **Cost control, measured.** Reading 3 columns instead of `select *` cut the scan from 443 GiB to 16 GiB (-96%). The whole v0 build used 41.6 GiB, about 4% of the free monthly 1 TiB. Details in [docs/cost-log.md](docs/cost-log.md).
- **Aggregate at the edge.** The project stores one row per user per day, not raw events, so every metric reads 2.8 GiB instead of GH Archive.
- **Exact rolling distinct counts without a row explosion.** Each active day adds +1 to a user's window and removes it 7 or 28 days later (or at their next active day). A running sum gives exact WAU and MAU in one pass, instead of expanding 82M rows into 2.3B.
- **Checked, not assumed.** [`sql/checks.sql`](sql/checks.sql) verifies the lifecycle identity (active this month = active last month + new + resurrected - churned) for every month, DAU ≤ WAU ≤ MAU every day, and DAU against a direct count from GH Archive. MAU and WAU were also checked against a brute-force distinct count.
- **Data quality caught before it became a chart.** GH Archive's daily volume drops ~97% between August and November 2026, and in July heavy automated accounts crowd out everyone else. The v0 window stops at June 30; see [docs/decisions.md](docs/decisions.md).

## Versions

| Version | Hypothesis | Status |
| --- | --- | --- |
| v0 | Three slim columns are enough for credible KPIs at under 10% of the free tier | Held: 4% used |
| v1 | dbt makes the logic testable and documented without changing a number | Next |
| v2 | Incremental models cover 13 months plus full history for under 25% of the free tier | Planned |
| v3 | The pipeline runs unattended for 7 days, every change checked in CI | Planned |
| v4 | The platform rebuilds in a new project from the repo in under 30 minutes (Terraform) | Planned |
| v5 | Production readiness: alerts, SLAs, contracts, semantic layer | Planned |

## How it was built

Claude Code wrote the code from short task briefs; I acted as tech lead, owning the metric definitions,
approving every query that costs money and reviewing every change. Conventions live in [CLAUDE.md](CLAUDE.md).

## What I learned

* Configuring a GCP project from the web console from scratch
* Main engagement KPIs used by companies with consumer facing products
* Connecting BigQuery to Looker / DataStudio
* Steering the model to get the updated interface information for Google DataStudio
* Some interesting insights about Github user engagement in the past few months

## Run it yourself

1. A GCP project with BigQuery enabled and a dataset `cadence` in location `US`.
2. `export GCP_PROJECT=<your project id>`
3. `for f in sql/0*.sql; do scripts/run_sql.sh "$f" 20; done` (about 16 GiB scanned, within the free tier)
4. `bq query --use_legacy_sql=false < sql/checks.sql` and confirm the first two checks return no rows.
5. Clean up: `bq rm -r -d $GCP_PROJECT:cadence`
