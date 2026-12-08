# Decisions

Newest first. One line each: date, decision, why.

- 2026-12-08: Cut the v0 window to Mar to Jun 2026 (Apr to Jun visible). From ~2026-07-09 accounts with >100 events a day rise from ~2k to ~12k and take 66% of events, while distinct actors fall ~40% and total events rise. That looks like the archive capturing heavy automation at the expense of everyone else, not a real drop in users.
- 2026-12-08: Billing is enabled on gh-cadence-517102 (not the sandbox), so user_day is date-partitioned.

- 2026-12-08: Store user-days, not events, from v0. A 5-column event copy for Mar to Jul would be ~28 GiB, over the 10 GiB free storage; user-days hold every v0 metric at a fraction of the size.
- 2026-12-08: Rolling WAU and MAU computed with +1/-1 deltas and a running sum instead of expanding each user-day into 7 or 28 rows. Exact, and linear in the number of user-days.
- 2026-12-08: v0 window was first Mar to Jul 2026, with March as a hidden warm-up month. GH Archive's daily row count falls from ~3.6M (Jan to Jul) to ~120k (Nov to Dec), a ~97% collection gap, not a user trend. Measured with `bq show` on every 2026 day table.
- 2026-12-08: Only event counts, never commit counts: GitHub removed commit details from Events API payloads in Oct 2025.
- 2026-12-08: Bots excluded by `[bot]` login suffix only in v0; a seed list and volume heuristic come in v2.
