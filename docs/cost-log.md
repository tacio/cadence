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

**v0 total, all 20 jobs tonight: 41.6 GiB billed, about 4% of the monthly free 1 TiB, $0.**
Storage: 2.84 GiB of the 10 GiB free.
A dashboard load reads only `daily_metrics`, `kpi_monthly` and `monthly_lifecycle` (each a few KB; BigQuery bills a 10 MB minimum per table).
