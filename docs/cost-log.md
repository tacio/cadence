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

## Runs

| Date | File | Bytes processed | Bytes billed | Notes |
| --- | --- | --- | --- | --- |
| 2026-12-08 | sql/01_user_day.sql (first try, Mar to Jul) | 16.06 GiB | 16.06 GiB | 96.8M rows, 3.34 GiB stored, 15 s. July later dropped (see decisions) |
| 2026-12-08 | sql/01_user_day.sql (Mar to Jun) | 12.72 GiB | 12.72 GiB | 82.5M user-days, 2.84 GiB stored |
| 2026-12-08 | sql/02 to 04 (metrics tables) | 1.23 GiB each | 1.23 GiB each | Read only user_day, never GH Archive |
| 2026-12-08 | sql/checks.sql | 1.44 GiB | 1.44 GiB | Includes the raw DAU hand check on 2 days |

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

**v0 total, all 20 jobs tonight: 41.6 GiB billed, about 4% of the monthly free 1 TiB, $0.**
Storage: 2.84 GiB of the 10 GiB free.
A dashboard load reads only `daily_metrics`, `kpi_monthly` and `monthly_lifecycle` (each a few KB; BigQuery bills a 10 MB minimum per table).
