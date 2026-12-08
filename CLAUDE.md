# GH Cadence

User lifecycle analytics for GitHub, built on the public GH Archive dataset in BigQuery.
Every GitHub account is treated as a "user" of GitHub, and the project measures it the way a
startup growth team would: DAU, WAU, MAU, stickiness, and new / retained / resurrected / churned users.

Current version: **v1**. Hypothesis: dbt makes the metric logic testable and documented without
changing a single number (v0 held: three slim columns gave credible KPIs for 4% of the free 1 TiB).
Later versions move the logic into dbt (v1), incremental models (v2), CI (v3), Terraform (v4).

## Layout
- `sql/01_user_day.sql` hand-run ingest from GH Archive (the dbt source); `sql/checks.sql` raw DAU hand check
- `models/` dbt models: `staging/` (stg_), `intermediate/` (int_), `marts/core` (dim_, fct_), `marts/growth` (mart_)
- `tests/` singular dbt tests (business rules); `analyses/` one-off SQL compiled by dbt (not run by `dbt build`)
- `docs/dbt/index.html` static dbt docs site (`dbt docs generate --target prod --static`, then copy target/static_index.html)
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

## dbt rules
- Run dbt from `.venv/bin/dbt` with `GCP_PROJECT` set. Develop with the default `dev` target (`cadence_dev`); `--target prod` only for release builds.
- Every model has a YAML entry with a description, column descriptions and primary-key tests at its stated grain.
- `ref()` and `source()` only, no hard-coded table names. Window bounds come from the `window_start` / `window_end` vars.
- Filter partitioned tables on the partition column, not on a derived flag.
- Use the `arguments:` syntax for generic tests; keep `dbt parse` free of deprecation warnings.

## Git
Branch per brief, conventional commits, never push to main without review,
never commit credentials, keys or `profiles.yml`.

## Definition of done
`dbt build` green, `sql/checks.sql` matches, cost logged, dbt docs regenerated if models changed, README updated if user-visible.
