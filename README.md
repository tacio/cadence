# GH Cadence

**GitHub, measured like a startup.** Every GitHub account in GH Archive is treated as a user of
GitHub, and this project tracks it the way a growth team would: DAU, WAU, MAU, stickiness, and
how many users are new, retained, resurrected or churned each month.

**Dashboard:** [tacio.github.io/cadence/dashboard](https://tacio.github.io/cadence/dashboard/) (Observable Framework, source in [`dashboard/`](dashboard))  
**Data model docs:** [dbt docs site](https://tacio.github.io/cadence/dbt/) (every model, column, test and the lineage graph)  
**Dashboard tool study:** [34 tools scored on 18 criteria](docs/dashboard-tools/README.md) (and why the choice went against the ranking)  

![Dashboard](docs/dashboard.png)

## What it answers (Oct 2024 to Apr 2025, public events, bots removed)

- **GitHub dips for the holidays, then grows.** 28-day MAU went from 5.72M at the end of October to 5.44M at the end of December and 6.41M at the end of April. The quick ratio, (new + resurrected) / churned, fell to 0.94 in December and peaked at 1.18 in March. In April it was 0.98: just below 1, so growth had stalled.
- **Most arrivals aren't new.** Every month, more users come back after a month or more away than join for the first time (2.1M resurrected against 1.2M new in April). "New" means first public event ever, looked up in all of GH Archive since 2011.
- **Four in five new users don't come back the next month.** Between 18% and 24% of a cohort is active one month later. Of the accounts that joined in October, 11% were active in April.
- **Engagement is shallow.** At every month end, 46 to 48% of the 28-day MAU were active on exactly one of those 28 days, and under 4% on half of them or more. Stickiness (DAU / MAU) holds between 11% and 12%.
- **GitHub keeps office hours.** Weekend DAU is 24 to 29% below weekday DAU in every month.
- **Over 40% of public events are automation.** About 0.2% of accounts are flagged as bots (by [bot] login, a known-bots list, a bot-like login or [more than 500 events in a day](docs/bot-cutoff/README.md)), and they produce 41 to 46% of the events each month. Without the flag, "activity" would mostly measure CI pipelines.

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
base_user_day        165M rows, user × day, insert_overwrite   user_first_seen   first event per account, all years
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
The dashboard reads only `mart_` tables. It is a static page built with Observable Framework that ships its data with it, so opening it or
changing the month never queries BigQuery. [docs/dashboard.md](docs/dashboard.md) has the steps, [docs/dashboard-tools](docs/dashboard-tools/README.md) the tool study,
and [docs/decisions.md](docs/decisions.md) every decision with its reason.

## Engineering highlights

- **Incremental, and measured.** `base_user_day` is an incremental dbt model with `insert_overwrite` on daily partitions. A nightly run reloads yesterday and the day before and bills 0.73 GiB in total, 0.30 GiB of it from GH Archive: about 2% of the free tier a month. Load ranges are computed in Jinja and rendered as literal dates, because BigQuery only prunes tables and partitions on constants. Details in [docs/cost-log.md](docs/cost-log.md).
- **Guarded partitions.** The two big tables have `require_partition_filter`: a query, test or `merge` without a date bound fails instead of reading all 165M rows. Comparing incremental strategies, `merge` without a target predicate was refused by that guard.
- **Raw stays raw.** `base_user_day` keeps bots and event types as they come. The event taxonomy is a seed and the bot rule lives in `dim_users`, so changing either never means reloading GH Archive.
- **Cost control from v0 on.** Reading 3 columns instead of `select *` cut the first scan from 443 GiB to 16 GiB (-96%). v0 and v1 together used 59 GiB; v2 used 465 GiB: 306 GiB for the first build, including the 146.6 GiB all-years backfill, and 159 GiB to check and load the new window. That is 45% of the free 1 TiB, $0.
- **Exact rolling distinct counts without a row explosion.** Each active day adds +1 to a user's window and removes it 7 or 28 days later (or at their next active day); a running sum gives exact WAU and MAU in one pass. The L28 histogram uses the same idea one level deeper: at each change point a user moves from one bucket to another, so a running sum per bucket gives every day's histogram without expanding 165M user-days into 4.6B rows.
- **Tested, not assumed.** `dbt build` runs 68 tests: keys are unique and not null at every model's stated grain; states and ranges are valid; tiers add up to the event total; and five business rules hold (active this month = active last month + new + resurrected - churned; DAU ≤ WAU ≤ MAU; the L28 histogram sums to MAU every day; every cohort is 100% at month 0; a "new" user's first event falls in that month). A data-quality test fails any day whose DAU is more than 50% off its trailing week, which catches a sudden collection failure. It can't see a slow loss like the one below. [`sql/checks.sql`](sql/checks.sql) matches account counts against a direct count from GH Archive.
- **Guardrails in config.** Each dbt target has `maximum_bytes_billed` (5 GiB dev, 10 GiB prod), so a bad query fails instead of billing; the full refresh runs in monthly batches to stay under it. Dev tables expire after 7 days.
- **A broken source, caught and measured.** GH Archive's daily total looked steady in 2026, but the event mix, a missing weekend dip and independent star counts showed it was losing most events: 1.7% of stars captured in late June 2026. v2 moved to the last months before the break. See [why v2 uses Sep 2024 to Apr 2025](docs/source-gap/README.md).

## Versions

| Version | Hypothesis | Status |
| --- | --- | --- |
| v0 | Three slim columns are enough for credible KPIs at under 10% of the free tier | Held: 4% used |
| v1 | dbt makes the logic testable and documented without changing a number | Held: 0 rows differ, 34 tests |
| v2 | Incremental models cover the full usable window plus all-years history for under 25% of the free tier | Missed: 306 GiB (30%) for the first build, 465 GiB (45%) after moving the window, $0. Daily run 0.73 GiB, 68 tests |
| v3 | The pipeline runs unattended for 7 days, every change checked in CI | Planned |
| v4 | The platform rebuilds in a new project from the repo in under 30 minutes (Terraform) | Planned |
| v5 | Production readiness: alerts, SLAs, contracts, semantic layer | Planned |
| Later | GitHub activity can be measured after May 2025 despite the [events GH Archive is missing](docs/source-gap/README.md) | Idea |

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
5. Load GH Archive month by month (about 86 GiB): `scripts/backfill_base_user_day.sh prod`
6. Build and test everything else: `.venv/bin/dbt build --target prod` (about 52 GiB). After that, the daily incremental load (`dbt run -s base_user_day int_user_activity_daily`) costs 0.73 GiB.
7. Optional: `dbt docs generate --static` and open `target/static_index.html`
8. Clean up: `bq rm -r -d $GCP_PROJECT:cadence` and `bq rm -r -d $GCP_PROJECT:cadence_dev`
