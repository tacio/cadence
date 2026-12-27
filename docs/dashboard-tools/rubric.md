# Rubric

Fixed before any tool was scored. Every evaluator worked from this text. One sentence was added after the first 18 fact
files and before any scoring: a permission point that comes from a generic host or proxy counts as half.

## The use case

A public GitHub analytics dashboard with three pages (Growth, Retention, Depth). A dbt project builds small
summary tables in BigQuery, and the dashboard only reads those tables. One person owns it, coding agents write
most of the code, and every change goes through a pull request. Visitors are recruiters and hiring managers
who open a public link.

Each tool is judged twice:

- **Portfolio case:** the cheapest edition that lets one author publish the dashboard to the public.
  If no edition can do that, the cheapest edition one author can use.
- **Company case:** the cheapest edition a company would need for 5 authors and 50 signed-in viewers, with
  permissions that matter to a company. The same tool can use a different edition here.

## Gate

**BigQuery support is pass or fail.** Pass: an official connector, or for code libraries, a normal documented way
to load BigQuery query results (client library, build-time query). A tool that fails is listed but not ranked.

## Measured criteria

Scores follow from recorded facts by these rules. No judgment is applied.

| Id | Criterion | Fact | 5 | 4 | 3 | 2 | 1 |
| --- | --- | --- | --- | --- | --- | --- | --- |
| `charts` | Chart coverage | How many of the 5 needed visuals are built in (list below) | 5 | 4 | 3 | 2 | 0 to 1 |
| `price` | License or hosting-plan price, USD a month | Portfolio case | 0 | up to 10 | up to 50 | up to 300 | over 300, or quote only |
| | | Company case | up to 100 | up to 500 | up to 1,200 | up to 3,000 | over 3,000, or quote only |
| `services` | Services the owner must keep running | Count, portfolio case | 0 | 1 | 2 | 3 | 4 or more |
| `permissions` | Permission model | Points out of 4 (list below), per case | 4 | 3 | 2 | 1 | 0 |
| `agent_support` | Official agent support | How many of: MCP server, agent skill, docs for LLMs | 3 | 2 | 1 | - | 0 |
| `maturity` | Maturity and liveness | Mean of age, activity and adoption, each 1 to 5 (below) | | | | | |
| `public_link` | Opens from a public link, no login | Portfolio case | yes, no limits | yes, with limits | - | - | no |

**The 5 needed visuals:** (1) KPI tile with change against a previous period; (2) multi-series time line;
(3) stacked columns with a series below zero; (4) cohort retention triangle with the value printed in each colored cell;
(5) ordered histogram with 28 bars. "Built in" means configuration or a documented component, without drawing
shapes by hand. A pivot or table with color scales counts for (4).

**The 4 permission points:** (1) public and private dashboards can live side by side; (2) roles or groups decide who
sees which dashboard; (3) row-level security, so two people see different rows on the same dashboard; (4) different
filters, fields or components can appear depending on the user. A point that needs the owner to write the code
for sign-in or for the check counts as half. So does a point that comes from a generic host or proxy in
front of the page (for example one cloud service per dashboard) and not from the tool or its vendor's own hosting.

**Limits on a public link** are things a visitor notices: the app sleeps, filters do not work, a login or
cookie wall, or data that can only be a manual snapshot.

**Maturity:** age since first public release: 8+ years 5, 5+ 4, 3+ 3, 1+ 2, under 1 year 1.
Activity: for open source, commits in the last 90 days: 200+ 5, 50+ 4, 10+ 3, 1+ 2, none 1; for closed products,
a release in the last 90 days 5, last 180 days 3, otherwise 1.
Adoption: for open source, GitHub stars: 20,000+ 5, 5,000+ 4, 1,000+ 3, 200+ 2, fewer 1; for closed products, share of
data engineer job postings naming it: 5%+ 5, 1%+ 4, named but lower 3, not measured 2.

## Judged criteria

An evaluator scores these from the recorded facts and must give a reason for each. 2 and 4 are for cases in between.

| Id | Criterion | 5 | 3 | 1 |
| --- | --- | --- | --- | --- |
| `interactivity` | Filters and tooltips a visitor gets (portfolio case) | Tooltips plus filters that update several charts, no limits | Tooltips, but filters limited or hand-built | A static picture |
| `text_in_git` | The dashboard is reviewable text in git | Short, readable files are the source of truth; a diff shows what changed | Text export or generated files that are noisy, partial, or a paid sync | Lives only in a UI |
| `dbt_integration` | Works with dbt | Reads dbt models by `ref()` or uses dbt metadata, and appears in lineage | Partial: imports metadata, or needs a plugin or a hand-written exposure | Only sees warehouse tables |
| `ci_checks` | CI can fail a pull request on a broken dashboard | A documented command validates definitions and queries | Possible with a self-made script or general code tests | No practical way |
| `agent_loop` | An agent can write, check and look at the result without a person clicking | Whole loop from the command line, on Linux, with errors it can act on | Possible through an API, or with one manual or desktop step | A person must build it in a UI |
| `default_look` | Default look, before any styling | Looks designed: type, spacing, color and labels work together | Clean but generic | Dated or cluttered |
| `design_control` | Control over layout, type, color and chart detail | Anything on the page can be changed | Themes and per-chart options within a fixed frame | Little beyond colors |
| `recognition` | Value to a recruiter or hiring manager for a data engineer | A tool named often in data engineer postings, or clear proof of a skill they name | Known in the field, seldom named in postings | Unknown, or proves nothing relevant |
