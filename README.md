# GH Cadence

**GitHub, measured like a startup.** Every GitHub account in GH Archive is treated as a user of
GitHub, and this project tracks it the way a growth team would: DAU, WAU, MAU, stickiness, and
how many users are new, retained, resurrected or churned each month.

**Live dashboard:** [Data Studio report](https://datastudio.google.com/reporting/58b14bde-d917-4609-bb66-40aceed57d6e) (Google Data Studio, formerly Looker Studio)
**Data model docs:** [dbt docs site](https://tacio.github.io/cadence/dbt/) (every model, column, test and the lineage graph)

![Dashboard, page 1](docs/dashboard.png)

## What it answers (Dec 2025 to Jun 2026, public events, bots removed)

- **Growth peaked in spring and reversed.** 28-day MAU rose from 5.36M at the end of December to 6.38M at the end of April, then fell to 5.68M by the end of June (-11%). The quick ratio, (new + resurrected) / churned, peaked at 1.27 in March and was 0.86 in June. Below 1 means shrinking.
- **Most "new" users aren't new.** Measured against the window alone, 3.0M accounts looked new in December. Looked up in all of GH Archive since 2011, only 1.0M were: the other 2.0M were returning accounts, so resurrected users outnumber new ones every month (1.9M vs 1.3M in June). The quick ratio is unchanged, because both count as arrivals.
- **Two in three new users don't come back.** Of the 1.0M accounts whose first public event ever was in December, 21% were active in January and 12% in March. Later cohorts hold slightly better (Feb and Mar: 27% after one month).
- **Engagement is shallow, and has been all along.** On any month-end, about 48% of the 28-day MAU were active on exactly one of those 28 days, and only ~3% on half of them or more. Stickiness (DAU / MAU) holds between 10% and 11%.
- **42% of public events are automation.** Fewer than 0.5% of accounts are flagged as bots (by [bot] login, a known-bots list, a bot-like login or more than 500 events in a day), and they produce 42% of the events in both December and June. Without the flag, "activity" would mostly measure CI pipelines.
- **The archive leans ever more toward code.** The share of MAU that did a contributor action (push, pull request, review, issue, comment) rose from 85% in December to 95% in June, as stars and forks nearly vanished from the event stream. Treat light activity as undercounted.

**Why not newer data?** GH Archive has been losing events since 24 May 2025, so newer months show the archive shrinking, not GitHub. [The evidence is here](docs/source-gap/README.md).

## Metric definitions

A user is a GitHub account (`actor.id`) that `dim_users` does not flag as a likely bot. Active means at least one public event that UTC day. A contributor action is any event the [`event_type_tiers`](seeds/event_type_tiers.csv) seed marks as contributor (push, pull request, review, issue, comment, create, release, discussion); stars, forks and housekeeping are light.

| KPI | Definition | Table |
| --- | --- | --- |
| DAU | Distinct users active on a day | `mart_kpi_daily` |
| WAU | Distinct users active in the 7 days ending that day | `mart_kpi_daily` |
| MAU | Distinct users active in the 28 days ending that day | `mart_kpi_daily` |
| Stickiness | DAU / MAU, averaged over the month | `mart_kpi_daily`, `mart_kpi_monthly` |
| Contributor MAU | Distinct users with a contributor action in the 28 days ending that day | `mart_kpi_daily` |
| L28 | On how many of the last 28 days a user was active; the histogram of MAU by L28 | `mart_l28_histogram` |
| New | Active this month, and this month holds their first public event ever (GH Archive since 2011) | `mart_lifecycle_monthly` |
| Retained | Active this month and last month | `mart_lifecycle_monthly` |
| Resurrected | Active this month, not last month, seen before | `mart_lifecycle_monthly` |
| Churned | Active last month, not this month (negative bar) | `mart_lifecycle_monthly` |
| Quick ratio | (new + resurrected) / churned | `mart_kpi_monthly` |
| Cohort retention | Share of a cohort of new users (first public event that month) active N months later | `mart_cohort_retention` |
| Bot share | Share of accounts and events removed by the bot flag, by rule | `mart_bot_share_monthly` |

Why 28 days for MAU: it holds exactly four of each weekday, so weekend dips cancel out.
"New" depends on how far back history goes, so v2 looks it up in all of GH Archive: a one-time backfill reads two columns of every event since 2011 (146.6 GiB) to find each account's first public event. September 2024 is still loaded as a hidden warm-up month, because "retained" and "churned" need a previous month.

## How it works (v2)

```
githubarchive.day.20*  (public, ~5.2M events/day)        githubarchive.year.2011 … month.202510
   │  4 columns, incremental: one run reads 1 to 2 day tables     │  2 columns, once by hand (sql/02, 146.6 GiB)
   ▼                                                              ▼
base_user_day        155M rows, user × day, insert_overwrite   user_first_seen   first event per account, all years
   ▼                                                              │
stg_gharchive__user_day  (view)                                   │
   ▼                                                              │
int_user_activity_daily  user × day, contributor / light counts (seed), incremental
   ├─────────────────────────────► dim_users ◄────────────────────┘  first_seen_date, is_likely_bot (seed + rules)
   │                                   │
   ├─► mart_bot_share_monthly ◄────────┤
   ▼                                   ▼
int_human_activity_daily  (view: bots removed)
   ├─► mart_kpi_daily (DAU, WAU, MAU, contributor MAU) ─► mart_kpi_monthly
   ├─► mart_l28_histogram
   └─► int_user_activity_monthly ─► fct_user_lifecycle_monthly ─► mart_lifecycle_monthly, mart_kpi_monthly
                                └─► mart_cohort_retention
```

All transformation logic lives in [dbt](https://www.getdbt.com/) models under [`models/`](models), in layers:
`base_` is the only model that reads GH Archive, `stg_` cleans it, `int_` holds reusable building blocks,
`dim_` and `fct_` are the dimensional model, and `mart_` tables are small and dashboard-ready.
The dashboard reads only `mart_` tables. Dashboard build steps: [docs/dashboard-guide.html](docs/dashboard-guide.html),
and for the Depth page, [docs/dashboard-depth-page.md](docs/dashboard-depth-page.md).

## Engineering highlights

- **Incremental, and measured.** `base_user_day` is an incremental dbt model with `insert_overwrite` on daily partitions. A nightly run reloads yesterday and the day before and bills 0.73 GiB in total, 0.30 GiB of it from GH Archive: about 2% of the free tier a month. Load ranges are computed in Jinja and rendered as literal dates, because BigQuery only prunes tables and partitions on constants. Details in [docs/cost-log.md](docs/cost-log.md).
- **Guarded partitions.** The two big tables have `require_partition_filter`: a query, test or `merge` without a date bound fails instead of reading all 155M rows. Comparing incremental strategies, `merge` without a target predicate was refused by that guard.
- **Raw stays raw.** `base_user_day` keeps bots and event types as they come. The event taxonomy is a seed and the bot rule lives in `dim_users`, so changing either never means reloading GH Archive.
- **Cost control from v0 on.** Reading 3 columns instead of `select *` cut the first scan from 443 GiB to 16 GiB (-96%). v0 and v1 together used 59 GiB; v2 used 306 GiB, including the 146.6 GiB all-years backfill: 30% of the free 1 TiB, $0.
- **Exact rolling distinct counts without a row explosion.** Each active day adds +1 to a user's window and removes it 7 or 28 days later (or at their next active day); a running sum gives exact WAU and MAU in one pass. The L28 histogram uses the same idea one level deeper: at each change point a user moves from one bucket to another, so a running sum per bucket gives every day's histogram without expanding 155M user-days into 4.3B rows.
- **Tested, not assumed.** `dbt build` runs 71 tests: keys are unique and not null at every model's stated grain; states and ranges are valid; tiers add up to the event total; and five business rules hold (active this month = active last month + new + resurrected - churned; DAU ≤ WAU ≤ MAU; the L28 histogram sums to MAU every day; every cohort is 100% at month 0; a "new" user's first event falls in that month). A data-quality test fails any day whose DAU is more than 50% off its trailing week, which is how a GH Archive collection gap would show up. [`sql/checks.sql`](sql/checks.sql) matches account counts against a direct count from GH Archive.
- **Guardrails in config.** Each dbt target has `maximum_bytes_billed` (5 GiB dev, 10 GiB prod), so a bad query fails instead of billing; the full refresh runs in monthly batches to stay under it. Dev tables expire after 7 days.
- **A broken source, caught and measured.** GH Archive's daily total looked steady in 2026, but the event mix, a missing weekend dip and independent star counts showed it was losing most events: 1.7% of stars captured in late June 2026. v2 moved to the last months before the break. See [why v2 uses Sep 2024 to Apr 2025](docs/source-gap/README.md).

## Versions

| Version | Hypothesis | Status |
| --- | --- | --- |
| v0 | Three slim columns are enough for credible KPIs at under 10% of the free tier | Held: 4% used |
| v1 | dbt makes the logic testable and documented without changing a number | Held: 0 rows differ, 34 tests |
| v2 | Incremental models cover the full usable window plus all-years history for under 25% of the free tier | Missed: 306 GiB, 30%, $0. Daily run 0.73 GiB, 71 tests |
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
3. Install dbt: `python -m venv .venv && .venv/bin/pip install -r requirements.txt`, copy [`profiles.example.yml`](profiles.example.yml) to `~/.dbt/profiles.yml`, then `.venv/bin/dbt deps`
4. Build the all-years first-seen table once (146.6 GiB, about 14% of the free tier): `scripts/run_sql.sh sql/02_user_first_seen.sql 150`
5. Load GH Archive month by month (about 67 GiB): `scripts/backfill_base_user_day.sh prod`
6. Build and test everything else: `.venv/bin/dbt build --target prod` (about 33 GiB). After that, the daily incremental load (`dbt run -s base_user_day int_user_activity_daily`) costs 0.73 GiB.
7. Optional: `dbt docs generate --static` and open `target/static_index.html`
8. Clean up: `bq rm -r -d $GCP_PROJECT:cadence` and `bq rm -r -d $GCP_PROJECT:cadence_dev`
