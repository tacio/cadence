# GH Cadence

**GitHub, measured like a startup.** Every GitHub account in GH Archive is treated as a user of
GitHub, and this project tracks it the way a growth team would: DAU, WAU, MAU, stickiness, and
how many users are new, retained, resurrected or churned each month.

**Live dashboard:** [Data Studio report](https://datastudio.google.com/reporting/58b14bde-d917-4609-bb66-40aceed57d6e) (Google Data Studio, formerly Looker Studio)
**Data model docs:** [dbt docs site](https://tacio.github.io/cadence/dbt/) (every model, column, test and the lineage graph)  
**Dashboard tool study:** [34 tools scored on 18 criteria](docs/dashboard-tools/README.md) (decision matrix, permissions, speed test)  
**Dashboard as code, on trial:** [dbt Charts page](docs/dbt-charts-trial.md)

![Dashboard, page 1](docs/dashboard.png)

## What it answers (Apr to Jun 2026, public events, bots removed)

- **Monthly users are shrinking.** 28-day MAU fell from 6.40M at the end of April to 5.69M at the end of June (-11%).
- **More users leave than arrive.** The quick ratio, (new + resurrected) / churned, was 0.94 in May and 0.86 in June. Below 1 means shrinking.
- **Two in three new users don't come back.** Of the accounts first seen in April, 32% were active in May and 22% in June.
- **Most activity is one-off.** 55% to 57% of a month's active accounts are gone the next month, and stickiness (DAU / MAU) holds near 11%: the average active account shows up about 3 days in 28.

## Metric definitions

A user is a GitHub account (`actor.id`), excluding logins ending in `[bot]`. Active means at least one public event that UTC day.

| KPI | Definition | Table |
| --- | --- | --- |
| DAU | Distinct users active on a day | `mart_kpi_daily` |
| WAU | Distinct users active in the 7 days ending that day | `mart_kpi_daily` |
| MAU | Distinct users active in the 28 days ending that day | `mart_kpi_daily` |
| Stickiness | DAU / MAU, averaged over the month | `mart_kpi_daily`, `mart_kpi_monthly` |
| New | Active this month, never seen before (since 1 Mar 2026) | `mart_lifecycle_monthly` |
| Retained | Active this month and last month | `mart_lifecycle_monthly` |
| Resurrected | Active this month, not last month, seen before | `mart_lifecycle_monthly` |
| Churned | Active last month, not this month (negative bar) | `mart_lifecycle_monthly` |
| Quick ratio | (new + resurrected) / churned | `mart_kpi_monthly` |
| Cohort retention | Share of a first-active-month cohort active N months later | `mart_cohort_retention` |

Why 28 days for MAU: it holds exactly four of each weekday, so weekend dips cancel out.
"New" depends on how far back history goes. March is loaded only as a warm-up and hidden, and v2 replaces it with a full-history first-seen date.

## How it works (v1)

```
githubarchive.day.2026*  (public, ~3.7M events/day)
   │  3 columns, 122 day tables, 12.7 GiB scanned once (sql/01_user_day.sql)
   ▼
cadence.user_day                    82.5M rows, one per user per day   ── dbt source
   ▼
stg_gharchive__user_day             view, renames only
   ▼
int_user_activity_monthly           25.8M rows, one per user per month
   ├─► fct_user_lifecycle_monthly   36.8M rows, one per user per month, churn rows included
   │      ├─► mart_lifecycle_monthly
   │      └─► mart_kpi_monthly ◄── mart_kpi_daily ◄── stg + dim_date
   └─► mart_cohort_retention
```

All transformation logic lives in [dbt](https://www.getdbt.com/) models under [`models/`](models), in layers:
`stg_` cleans a source, `int_` holds reusable building blocks, `dim_` and `fct_` are the dimensional model,
and `mart_` tables are small and dashboard-ready. The dashboard reads only `mart_` tables.
Dashboard build steps: [docs/dashboard-guide.html](docs/dashboard-guide.html).
Ingest is still one hand-run query; v2 turns it into an incremental dbt model.

## Engineering highlights

- **Cost control, measured.** Reading 3 columns instead of `select *` cut the scan from 443 GiB to 16 GiB (-96%). The whole v0 build used 41.6 GiB, about 4% of the free monthly 1 TiB. Details in [docs/cost-log.md](docs/cost-log.md).
- **Aggregate at the edge.** The project stores one row per user per day, not raw events, so every metric reads 2.8 GiB instead of GH Archive.
- **Exact rolling distinct counts without a row explosion.** Each active day adds +1 to a user's window and removes it 7 or 28 days later (or at their next active day). A running sum gives exact WAU and MAU in one pass, instead of expanding 82M rows into 2.3B.
- **Tested, not assumed.** `dbt build` runs 34 tests: keys are unique and not null at every model's stated grain, states and ranges are valid, and three business rules hold (active this month = active last month + new + resurrected - churned; DAU ≤ WAU ≤ MAU; every cohort is 100% at month 0). [`sql/checks.sql`](sql/checks.sql) still matches DAU against a direct count from GH Archive.
- **Refactored without changing a number.** Moving v0's SQL into dbt was checked with a one-off symmetric-difference query (kept in the [v1.0.0 tag](https://github.com/tacio/cadence/blob/v1.0.0/analyses/reconcile_v0.sql)): 0 rows differ between the v1 marts and the v0 tables.
- **Guardrails in config.** Each dbt target has `maximum_bytes_billed` (5 GiB dev, 10 GiB prod), so a bad query fails instead of billing, and dev tables expire after 7 days so they never use up free storage. A full `dbt build` with tests scans about 8 GiB.
- **Data quality caught before it became a chart.** GH Archive's daily volume drops ~97% between August and November 2026, and in July heavy automated accounts crowd out everyone else. The v0 window stops at June 30; see [docs/decisions.md](docs/decisions.md).

## Versions

| Version | Hypothesis | Status |
| --- | --- | --- |
| v0 | Three slim columns are enough for credible KPIs at under 10% of the free tier | Held: 4% used |
| v1 | dbt makes the logic testable and documented without changing a number | Held: 0 rows differ, 34 tests |
| v2 | Incremental models cover 13 months plus full history for under 25% of the free tier | Next |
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

1. A GCP project with BigQuery enabled, and datasets `cadence` and `cadence_dev` in location `US`.
2. `export GCP_PROJECT=<your project id>` and `gcloud auth application-default login`
3. Build the source table once (about 13 GiB scanned, within the free tier): `scripts/run_sql.sh sql/01_user_day.sql 20`
4. Install dbt: `python -m venv .venv && .venv/bin/pip install -r requirements.txt`
5. Copy [`profiles.example.yml`](profiles.example.yml) to `~/.dbt/profiles.yml`, then `dbt deps` and `dbt build --target prod` (about 8 GiB)
6. Optional: `dbt docs generate --static` and open `target/static_index.html`
7. Clean up: `bq rm -r -d $GCP_PROJECT:cadence` and `bq rm -r -d $GCP_PROJECT:cadence_dev`
