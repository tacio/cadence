# Cost log

Every query against GH Archive, with bytes measured by a dry run (free) before running.
Free tier: 1 TiB of query bytes per month. On-demand price after that: $6.25 per TiB.

## Optimization evidence (dry runs, 2026-12-08)

| Query | Bytes scanned | Share of 1 TiB |
| --- | --- | --- |
| `select *` on one day (2026-11-01) | 0.591 GiB | 0.06% |
| 5 slim columns on one day (2026-11-01) | 0.006 GiB | <0.01% |
| `select *` on Mar to Jul 2026 (153 day tables) | 443.4 GiB | 43.3% |
| 5 slim columns (type, actor.id, actor.login, repo.id, created_at), Mar to Jul | 26.6 GiB | 2.6% |
| 3 columns v0 needs (actor.id, actor.login, created_at), Mar to Jul | 16.1 GiB | 1.6% |
| 3 columns, one busy day (2026-07-15) | 0.109 GiB | 0.01% |

Column pruning alone cuts the Mar to Jul scan by **96%** (443 GiB to 16 GiB).
Shard pruning with `_TABLE_SUFFIX` matters just as much: `githubarchive.day.*` covers every day since 2011,
and a dry run over all of it did not even finish in 2 minutes.

## v0 and v1 runs (2026-12-08)

### v0

| Date | File | Bytes processed | Bytes billed | Notes |
| --- | --- | --- | --- | --- |
| 2026-12-08 | sql/01_user_day.sql (first try, Mar to Jul) | 16.06 GiB | 16.06 GiB | 96.8M rows, 3.34 GiB stored, 15 s. July later dropped (see decisions) |
| 2026-12-08 | sql/01_user_day.sql (Mar to Jun) | 12.72 GiB | 12.72 GiB | 82.5M user-days, 2.84 GiB stored |
| 2026-12-08 | sql/02 to 04 (metrics tables) | 1.23 GiB each | 1.23 GiB each | Read only user_day, never GH Archive |
| 2026-12-08 | sql/checks.sql | 1.44 GiB | 1.44 GiB | Includes the raw DAU hand check on 2 days |

**v0 total, all 20 jobs: 41.6 GiB billed, about 4% of the monthly free 1 TiB, $0.**
Storage: 2.84 GiB of the 10 GiB free.
A dashboard load read only `daily_metrics`, `kpi_monthly` and `monthly_lifecycle` (each a few KB; BigQuery bills a 10 MB minimum per table).

### v1

| Date | File | Bytes processed | Bytes billed | Notes |
| --- | --- | --- | --- | --- |
| 2026-12-08 | dbt build, dev (v1, 8 models + 34 tests) | ~8.3 GiB | ~8.3 GiB | Reads only cadence.user_day. Largest: int_user_activity_monthly 1.8 GiB, mart_kpi_daily 1.2 GiB |
| 2026-12-08 | dbt build, prod (v1) | ~7.8 GiB | ~7.8 GiB | Same models into `cadence` |
| 2026-12-08 | analyses/reconcile_v0.sql (dev and prod) | <1 MiB | 20 MiB | 0 rows differ from v0 |
| 2026-12-08 | sql/checks.sql (raw DAU hand check) | 0.21 GiB | 0.21 GiB | 2 days match exactly |

**v1 total: 99 jobs, 17.3 GiB billed (1.7% of the free 1 TiB), $0.** Measured from `INFORMATION_SCHEMA.JOBS_BY_USER`.
Storage after v1: 6.5 GiB (user_day 2.8, plus int and fct tables 1.8 in each of `cadence` and `cadence_dev`). The dev copies expire after 7 days.

### v1 optimization: filter on the partition column, not on a flag
`mart_lifecycle_monthly` first excluded the warm-up month with `where not is_warm_up_month`. BigQuery cannot prune partitions on a boolean column,
so it read every month of `fct_user_lifecycle_monthly`: **586 MiB**. Filtering on the partition column instead
(`where month > date_trunc(window_start, month)`) skips the March partition: **468 MiB (-20%)**. `mart_kpi_monthly` went from 784 to 615 MiB the same way.

## v2 (2026-12-08): incremental models, Nov 2025 to Jun 2026

Measured from `INFORMATION_SCHEMA.JOBS_BY_USER`. dbt's own log line shows only the last statement of an
incremental script, so it under-reports; these numbers add up every job.

### One daily incremental run (the v2 exit criterion)
`dbt run -s base_user_day int_user_activity_daily` with nothing new to load reloads the last loaded day plus the
one-day lookback (2026-06-29 and 06-30). In production this is exactly the nightly job: yesterday plus the day before.

| Step | Billed |
| --- | --- |
| base_user_day: INFORMATION_SCHEMA.PARTITIONS lookup (last loaded day) | 10 MiB (minimum bill) |
| base_user_day: temp table from GH Archive, 2 day tables, 4 columns | 306 MiB |
| base_user_day: list of partitions to replace | 10 MiB |
| base_user_day: MERGE (reads temp table, deletes and inserts 2 partitions) | 153 MiB |
| int_user_activity_daily: same four steps | 10 + 77 + 10 + 153 MiB |
| **Total** | **0.73 GiB**, of which 0.30 GiB is GH Archive |

At one run a day that is ~22 GiB a month (2% of the free tier). A run that loads only one new day
(lookback 0) would be about half.

### insert_overwrite versus merge (dry runs of the same 2-day load into the 155M-row table)
| Strategy | Bytes |
| --- | --- |
| `insert_overwrite` (what runs): temp table + MERGE that replaces whole partitions | 306 + 153 MiB = 459 MiB |
| `merge` on (actor_id, activity_date) with a 2-day predicate on the target | 382 MiB |
| `merge` with no predicate on the target | refused: `require_partition_filter` blocks it. Without the guard it would read every partition of the 9.2 GiB table on every run |

At this size the two are close; the difference is safety. insert_overwrite cannot touch a partition it did not
rebuild, and needs no key. `merge` is only cheap if every run remembers the target predicate, which is exactly the
mistake `require_partition_filter` exists to catch. Possible v3 saving: static `partitions` would skip the temp table.

### Full refresh (documented, run once)
| Run | Billed | Notes |
| --- | --- | --- |
| scripts/backfill_base_user_day.sh, base_user_day, 8 monthly batches | 47.0 GiB | 34 GiB of GH Archive (~140 MiB a day) plus ~1.3 GiB of temp-table reads per batch |
| same script, int_user_activity_daily | 19.8 GiB | reads base_user_day, never GH Archive |
| dbt build, prod, all other models + 71 tests | 24.3 + 8.6 GiB | dim_users 5.3, int_user_activity_monthly 4.8, mart_kpi_daily 3.7 |
| sql/checks.sql (GH Archive vs base_user_day vs dim_users, 2 days) | 0.31 GiB | all three counts match on both days |
| dbt build, dev, 2-week window | 5.7 GiB | logic check before touching prod |
| Ad hoc (dry runs are free; event-type and top-login samples on one day, metadata) | ~1 GiB | |
| **v2 before the backfill** | **127 GiB** (12.4% of the free 1 TiB), $0 | |

Lesson: batching cost ~11 GiB extra in temp-table reads. A one-off full load is cheaper as a single
`create table as select` with the bytes cap raised for that one run; batches only pay off when a cap or a
quota forces them, as it did here (10 GiB prod cap, ~0.2 TiB daily quota).

### All-years first-seen backfill (sql/02_user_first_seen.sql)
| Query | Dry run | Notes |
| --- | --- | --- |
| actor.id, created_at over `githubarchive.year.2011` to `2024` and `month.202501` to `202510` | **146.6 GiB** | ~10B events x 16 bytes. Under the plan's 500 GiB stop line; run once, by hand, after the owner's OK |

| Date | Run | Billed | Notes |
| --- | --- | --- | --- |
| 2026-12-09 | sql/02_user_first_seen.sql | 146.63 GiB | 86 s, 83.9M accounts, 1.25 GiB stored. Ran the morning after, when the daily quota reset |
| 2026-12-09 | dbt build, prod, everything downstream of dim_users + 71 tests | 32.03 GiB | all pass |
| 2026-12-09 | sql/checks.sql | 0.31 GiB | match |

**First build of v2: 306 GiB, 30% of the free tier, $0** (465 GiB after the move to the new window, below). The hypothesis (under 25%) missed by 5 points. Where it went:
the backfill (147) was planned; batching overhead (~11) and building the marts twice, before and after the
backfill (~32), were not. Running the backfill first would have kept v2 near 26%.

### Bot cutoff analysis (analyses/bot_cutoff.sql)
| Query | Billed | Notes |
| --- | --- | --- |
| Histograms of events per user, by month and by day | **4.43 GiB** | dry run 4.43 GiB, on the damaged months Dec 2025 to Jun 2026, replaced by the run below; never reads GH Archive |
| The same query on Oct 2024 to Apr 2025 (2026-12-29) | 4.67 GiB (dry run) | capped at 5 GiB |
| `analyses/bot_cutoff_impact.sql` (2026-12-29) | 0.82 GiB (dry run) | capped at 2.5 GiB; brings the reload and its checks to 148 of the 150 GiB approved |

## Bot heuristic pilot, June 2026 (2026-12-28)
Only the first query reads GH Archive; the rest read its temporary copy (`cadence_dev.bot_pilot_events_202606`, expires after 7 days) or prod tables. `sql/04` and `sql/05` are on branch `analysis/bot-features`.

| Query | Billed | Notes |
| --- | --- | --- |
| June 2026 event copy (type, account, repo, time) from `githubarchive.month.202606` | 3.70 GiB | 112.2M events, dry run 3.70 GiB |
| Stars table, account features, star totals (first draft) | 3.67 + 4.57 + 0.01 GiB | the features draft was replaced by `sql/04` |
| Events by type, June | 2.87 GiB | |
| Events by type per month, then per day, Nov 2025 to Jun 2026 | 5.05 + 5.05 GiB | base_user_day |
| `sql/04` account features | 4.35 GiB | 1,261,895 accounts |
| `sql/05` stars | 4.06 GiB | 310,023 stars |
| **Total** | **33.3 GiB** | |

### Push-only check (2026-12-28)
| Query | Billed | Notes |
| --- | --- | --- |
| Push, create and delete times, 22 to 26 June, from the June copy | 0.48 GiB | compared with GitHub's own last-push times |
| Active accounts on any event vs pushes only, by month | 4.87 GiB | base_user_day, dim_users |

## Source gap and new window (2026-12-28)
| Query | Billed | Notes |
| --- | --- | --- |
| Events by day and type, Sep 2024 to Apr 2025, GH Archive (`type` only) | 14.70 GiB | dry run 14.70 GiB |
| Stars per repo per day, 21 sample days, GH Archive (`type`, `repo.id`) | 2.07 GiB | for a comparison with GitHub's star dates that its API did not allow |
| Dry run only: base_user_day's four columns, Sep 2024 to Apr 2025 | (50.16 GiB) | 5.7 to 6.9 GiB a month |

### Reload of v2 onto Sep 2024 to Apr 2025
| Step | Billed |
| --- | --- |
| Backup of the 2026 months, `base_user_day` to `base_user_day_2026` (copy job) | 0 |
| 8 monthly batches: base_user_day (50.16 GiB of it from GH Archive) and int_user_activity_daily | 86.47 GiB |
| Tests on those two tables, dbt build of the rest (82 steps) | 51.54 GiB |
| One test rerun, sql/checks.sql, KPI reads, issue events on 30 Nov 2024 | 3.40 GiB |
| Issue-only accounts, November 2024 | 1.03 GiB |
| dbt docs and metadata | 0.11 GiB |
| **Total** | **142.55 GiB** (approved stop: 150) |

Checks: 1,245,610,089 events loaded, equal to the day-table count on all 242 days; all tests pass; the hand check matches
on both days (770,128 and 791,967 accounts). **v2 total: 465 GiB, 45% of the free tier, $0** (306 + 16.8 + 142.6;
the bot pilot is counted apart). The reload hit the ~0.2 TiB daily quota at the end of the day.

### Storage after the reload (2026-12-28)
| Table | Rows | Logical | Physical |
| --- | --- | --- | --- |
| base_user_day | 165.3M | 10.61 GiB | 3.75 GiB |
| int_user_activity_daily | 165.3M | 9.27 GiB | 3.46 GiB |
| base_user_day_2026 (backup of the damaged months) | 155.4M | 9.22 GiB | 1.78 GiB |
| user_day (v1 source, no longer read) | 82.5M | 2.84 GiB | 0.89 GiB |
| fct_user_lifecycle_monthly | 70.7M | 2.20 GiB | 0.47 GiB |
| int_user_activity_monthly | 49.3M | 2.20 GiB | 0.36 GiB |
| dim_users | 21.4M | 1.57 GiB | 0.55 GiB |
| user_first_seen (backfill) | 83.9M | 1.25 GiB | 0.24 GiB |
| **Total** | | **39.16 GiB** | **11.5 GiB** |

Logical storage is over the 10 GiB free tier: about $0.58 a month at $0.02/GiB. Dropping the unused `user_day` would save 2.84 GiB.
Physical size was read right after the reload and may still include old versions of the rewritten tables.

## Dashboard
None of these read GH Archive. Opening the Observable Framework page or changing its month costs nothing.

| Step | Billed |
| --- | --- |
| Render the dbt Charts page (charts/user-growth.yml) as a static page and image (2026-12-28) | 50 MiB |
| Check that a cached-rows version of the dbt Charts page gives the same output (2026-12-28, version not used) | 120 MiB |
| Each new month chosen on the hosted dbt Charts page, still online for contrast | 40 MiB |
| First export of the marts for the Observable Framework page (2026-12-28) | 60 MiB |
| Test of scripts/export_dashboard_data.sh: same values (2026-12-28) | 60 MiB |
| dbt docs regenerated twice (2026-12-28) | 240 MiB |
