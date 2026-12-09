# Decisions

Newest first. One line each: date, decision, why.

- 2026-12-09 (v2): Ran the all-years backfill the morning after the build, once the ~0.2 TiB daily quota reset, instead of raising the quota. Cost: the marts were built twice (+32 GiB). With full history, December's "new" users fell from 3.0M to 1.0M; the other 2.0M are resurrected. Quick ratio is unchanged.
- 2026-12-08 (v2): Window is Nov 2025 to Jun 2026, shown from Dec 2025 (Nov is the warm-up that lifecycle states need as "last month"). The plan said 13 months; `githubarchive.day.__TABLES__` shows Nov 2025 to Jun 2026 steady at ~3.5M events/day, a near-empty day in Oct 2025, and the July bot flood and Aug to Nov collapse after June, so 7 visible months is what the data supports.
- 2026-12-08 (v2): base_user_day is incremental with `insert_overwrite` on daily partitions, not `merge`. GH Archive data for a past day never changes, so whole-partition replacement is exact, and it never reads the target table to match keys (merge would). Late events are handled by reloading the last loaded day (`lookback_days: 1`).
- 2026-12-08 (v2): base_user_day stays raw: bots kept, event types kept as an array of (type, count). The bot rule (dim_users) and the event-type taxonomy (seed) can change without reloading GH Archive.
- 2026-12-08 (v2): Load ranges are computed in Jinja (macros/incremental_load_range.sql) and rendered as literal dates, because BigQuery only prunes wildcard tables and partitions on constants. The last loaded day comes from INFORMATION_SCHEMA.PARTITIONS (metadata) instead of `max(activity_date)`.
- 2026-12-08 (v2): The full refresh runs in monthly batches (scripts/backfill_base_user_day.sh): one query for 8 months would scan ~34 GiB, over the prod target's 10 GiB `maximum_bytes_billed`. The cap stays; the load adapts to it.
- 2026-12-08 (v2): `githubarchive.day.20*`, not `day.*`: the day dataset also holds a view (`yesterday`) and wildcard queries cannot read views.
- 2026-12-08 (v2): "New" means first public event ever (all-years backfill, sql/02_user_first_seen.sql, 2 columns since 2011). It is a hand-run table, not a dbt model: it runs once, costs 146.6 GiB, and would trip every target's bytes cap.
- 2026-12-08 (v2): Bot flag rules, strongest first: [bot] login, known_bots seed, -bot/_bot login, more than 500 events in a day. Flagged accounts stay in base and dim_users and are filtered in one place (int_human_activity_daily), so the Depth page can show what was removed.
- 2026-12-08 (v2): Dropped dbt-expectations' moving-stdev test for DAU: it anchors on today's date, and this window ends in June. The plan's ±50%-of-trailing-week rule is a singular test instead.
- 2026-12-08 (v2): L28 histogram uses per-bucket moves (+1 into the new bucket, -1 out of the old one at each change point) and a running sum, not a users x 28 days expansion (~4.6B rows). A singular test checks it adds up to MAU every day.
- 2026-12-08 (v1): After the dashboard moved to the dbt marts, dropped the v0 tables (daily_metrics, monthly_lifecycle, kpi_monthly) and the one-off reconciliation query. Both stay reproducible from the v0.1.0 and v1.0.0 tags.
- 2026-12-08 (v1): dbt Core 1.12 (open source, `pip install dbt-bigquery`), not dbt v2. v2 runs on the dbt platform; Core is what the plan's CI and Terraform phases assume. Tests use the `arguments:` syntax so the project has no deprecation warnings, which would become errors on v2.
- 2026-12-08 (v1): `cadence.user_day` stays a hand-built source (sql/01) in v1; dbt starts at staging. v2 turns ingest into an incremental model. This keeps v1 to "move logic, change no number".
- 2026-12-08 (v1): Dev and prod are two datasets in one project: `cadence_dev` (tables expire after 7 days, so dev copies never eat free storage) and `cadence`. Each target has `maximum_bytes_billed` (5 GiB dev, 10 GiB prod).
- 2026-12-08 (v1): Added dbt_utils now rather than in v2: compound-key uniqueness (`unique_combination_of_columns`) is the main test on user-by-month tables, and dbt has no built-in for it.
- 2026-12-08 (v1): `mart_kpi_daily` is a table, not incremental as the plan sketched. Rolling 28-day windows make incremental logic subtle, and incremental is v2's topic. The +1/-1 running-sum method from v0 is kept, not the row expansion the plan described.
- 2026-12-08 (v1): Lifecycle states are stored per user (`fct_user_lifecycle_monthly`, with churn rows) and the dashboard marts are plain group-bys on it. Cohorts are first active month since 1 Mar 2026; March is not a cohort because it mixes new and long-time users.
- 2026-12-08: Cut the v0 window to Mar to Jun 2026 (Apr to Jun visible). From ~2026-07-09 accounts with >100 events a day rise from ~2k to ~12k and take 66% of events, while distinct actors fall ~40% and total events rise. That looks like the archive capturing heavy automation at the expense of everyone else, not a real drop in users.
- 2026-12-08: Billing is enabled on gh-cadence-517102 (not the sandbox), so user_day is date-partitioned.

- 2026-12-08: Store user-days, not events, from v0. A 5-column event copy for Mar to Jul would be ~28 GiB, over the 10 GiB free storage; user-days hold every v0 metric at a fraction of the size.
- 2026-12-08: Rolling WAU and MAU computed with +1/-1 deltas and a running sum instead of expanding each user-day into 7 or 28 rows. Exact, and linear in the number of user-days.
- 2026-12-08: v0 window was first Mar to Jul 2026, with March as a hidden warm-up month. GH Archive's daily row count falls from ~3.6M (Jan to Jul) to ~120k (Nov to Dec), a ~97% collection gap, not a user trend. Measured with `bq show` on every 2026 day table.
- 2026-12-08: Only event counts, never commit counts: GitHub removed commit details from Events API payloads in Oct 2025.
- 2026-12-08: Bots excluded by `[bot]` login suffix only in v0; a seed list and volume heuristic come in v2.
