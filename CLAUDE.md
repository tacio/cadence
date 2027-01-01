# GH Cadence

User lifecycle analytics for GitHub, built on the public GH Archive dataset in BigQuery.
Every GitHub account is treated as a "user" of GitHub, and the project measures it the way a
startup growth team would: DAU, WAU, MAU, stickiness, and new / retained / resurrected / churned users.

Current version: **v2**. Hypothesis: incremental, partition-aware models cover the full usable window
(Sep 2024 to Apr 2025) plus an all-years first-seen history for under 25% of the free 1 TiB
(v1 held: dbt moved the logic with 0 rows changed). Later versions: CI (v3), Terraform (v4).

## Layout
- `sql/02_user_first_seen.sql` one-time all-years backfill (146.6 GiB, ask before running); `sql/checks.sql` hand check against GH Archive
- `models/` dbt models: `base/` (base_user_day, the only model that reads GH Archive, incremental), `staging/` (stg_), `intermediate/` (int_), `marts/core` (dim_, fct_), `marts/growth` (mart_)
- `seeds/` event_type_tiers (contributor vs light) and known_bots; `macros/` load-range and rolling-count helpers
- `scripts/backfill_base_user_day.sh` full refresh of base_user_day in monthly batches (each under the 10 GiB prod cap)
- `tests/` singular dbt tests (business rules); `analyses/` one-off SQL compiled by dbt (not run by `dbt build`)
- `dashboard/` Observable Framework source of the dashboard; `npm run build` writes `docs/dashboard` (see `docs/dashboard.md`). `scripts/export_dashboard_data.sh` refreshes its CSV files from the marts
- `charts/`, `dbt_charts.yml` the earlier dbt Charts page, kept online for contrast only
- `docs/dbt/index.html` static dbt docs site (`dbt docs generate --target prod --static`, then copy target/static_index.html)
- `docs/cost-log.md` every query against GH Archive with measured bytes
- `docs/decisions.md` one line per decision, newest first
- `docs/source-gap/` why the data stops in April 2025; `docs/dashboard-tools/` the dashboard tool study;
  `docs/bot-cutoff/` why an account over 500 events in a day counts as a bot

## Agentic development
Claude Code writes the code; the owner is the tech lead and reviews every change.
One task brief, one branch, one pull request. The owner writes the metric definitions,
approves every query that costs money, and writes the "What I learned" section.

## Cost rules (non-negotiable)
- Never query `githubarchive` without `_TABLE_SUFFIX` bounds (or a single named day table).
- Dry-run every new query and report the bytes before running it.
- Stop and ask if a query would scan more than 20 GiB.
- Never `select *`. Never read `payload` or `other` unless the brief says so.
- Never build metrics on commit counts (payload commit fields were removed in Oct 2025). Use event counts.
- GH Archive has been losing events since 2025-05-24 (see docs/source-gap/README.md). Do not use data after 2025-05-23 without a brief that addresses it.

## SQL style
Lowercase keywords, CTEs over subqueries, one CTE per logical step, explicit column lists,
snake_case, dates in UTC. Every table states its grain in a header comment.

## dbt rules
- Run dbt from `.venv/bin/dbt` with `GCP_PROJECT` set. Develop with the default `dev` target (`cadence_dev`); `--target prod` only for release builds.
- Every model has a YAML entry with a description, column descriptions and primary-key tests at its stated grain.
- `ref()` and `source()` only, no hard-coded table names. Window bounds come from the `window_start` / `window_end` vars.
- Filter partitioned tables on the partition column, not on a derived flag. base_user_day and int_user_activity_daily have `require_partition_filter`: every read (and every test, via `config: where:`) needs an activity_date bound.
- Incremental models use `insert_overwrite` and incremental_load_range(); never compute a _TABLE_SUFFIX or partition bound with a subquery (no pruning).
- Use the `arguments:` syntax for generic tests; keep `dbt parse` free of deprecation warnings.

## Git
Branch per brief, conventional commits, never push to main without review,
never commit credentials, keys or `profiles.yml`.

## Definition of done
`dbt build` green, `sql/checks.sql` matches, cost logged, dbt docs regenerated if models changed,
dashboard data exported and page rebuilt if mart numbers changed (check its fixed headings too), README updated if user-visible.
