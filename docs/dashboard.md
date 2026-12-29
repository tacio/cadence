# Dashboard

**Public page:** [tacio.github.io/cadence/dashboard](https://tacio.github.io/cadence/dashboard/)

One static page built with [Observable Framework](https://observablehq.com/framework/), source in [`dashboard/`](../dashboard). It replaced a
dbt Charts page, which had replaced Data Studio ([why](dashboard-tools/README.md)).

## How it works

```
mart_ tables ─► scripts/export_dashboard_data.sh ─► dashboard/src/data/*.csv ─► npm run build ─► docs/dashboard ─► GitHub Pages
```

- Six small CSV exports of the marts are in git. They hold totals only, no accounts.
- [`dashboard.json.js`](../dashboard/src/data/dashboard.json.js) turns them into one 36 KB file when the page is built.
- The page downloads that file once and filters in the browser. Opening the page or changing the month never queries BigQuery.
- The data window is fixed (Sep 2024 to Apr 2025), so the page doesn't go out of date.
- dbt knows the page as the exposure `user_growth_dashboard`, so `dbt ls -s +exposure:user_growth_dashboard` lists what it depends on.

## Change the page

Needs Node 20 or newer.

```bash
cd dashboard
export OBSERVABLE_TELEMETRY_DISABLE=true   # Framework sends anonymous usage statistics unless this is set
npm ci
npm run dev      # local preview, reloads as you edit
npm run build    # writes docs/dashboard; commit it, and the public page updates after the merge
```

| File | What it holds |
|---|---|
| `src/index.md` | The page: text and where each chart goes |
| `src/components/charts.js` | Tiles and charts |
| `src/components/calendar.js` | The calendar and the month filter |
| `src/style.css` | Colours for light and dark, type and layout |

The headings state findings as fixed text. If the data changes, check them against the new numbers.

## Refresh the data

Only needed when a mart changes. From the repo root, with `GCP_PROJECT` set:

```bash
scripts/export_dashboard_data.sh           # about 60 MiB of BigQuery reads
cd dashboard && npm run build
```

## What was tested

- All seven months update the tiles and charts, and every tile matches `mart_kpi_monthly`.
- A month change took about 0.04 seconds on one machine, from a local server, with no network request.
- axe-core finds no accessibility problems at phone width, in light and dark. The month filter works from the keyboard.
- No sideways scrolling at 390 px and 1360 px.

## Watch out for

- The newest Framework release is 1.13.4, from March 2026, and the one before it is from April 2025. The built page is plain HTML and JavaScript,
  so it keeps working if the project stops.
- `npm audit` reports 7 vulnerabilities in the packages that build the page.
- Framework's page shell sets no language and blocks zooming on phones. `src/index.md` fixes both.
