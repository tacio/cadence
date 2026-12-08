# GH Cadence

User lifecycle analytics for GitHub, built on the public GH Archive dataset in BigQuery.
Every GitHub account is treated as a "user" of GitHub, and the project measures it the way a
startup growth team would: DAU, WAU, MAU, stickiness, and new / retained / resurrected / churned users.

Current version: **v0**. Hypothesis: three slim columns of GH Archive are enough to compute
credible startup KPIs for a few months of data while spending less than 10% of the free 1 TiB.
Later versions move the logic into dbt (v1), incremental models (v2), CI (v3), Terraform (v4).

## Layout
- `sql/` numbered SQL files, run in order with `scripts/run_sql.sh`
- `docs/cost-log.md` every query against GH Archive with measured bytes
- `docs/decisions.md` one line per decision, newest first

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
- GH Archive is incomplete from Aug 2026 on (see docs/decisions.md). Do not use data after 2026-06-30 without a brief that addresses it.

## SQL style
Lowercase keywords, CTEs over subqueries, one CTE per logical step, explicit column lists,
snake_case, dates in UTC. Every table states its grain in a header comment.

## Git
Branch per brief, conventional commits, never push to main without review,
never commit credentials, keys or `profiles.yml`.

## Definition of done
Checks in `sql/checks.sql` pass, cost logged, README updated if user-visible.
