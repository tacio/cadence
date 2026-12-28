# Trial: the dashboard in Observable Framework

One page, built to compare with the [dbt Charts dashboard](../docs/dashboard.md). This is a trial: the current dashboard is still dbt Charts.

![The trial page](../docs/observable.png)

## How it works

[`src/data/dashboard.json.js`](src/data/dashboard.json.js) turns CSV exports of six `mart_` tables into one 36 KB file when the site is built.
The page downloads it once and filters in the browser, so BigQuery is never queried when someone opens the page or picks a month.

```bash
cd observable
export OBSERVABLE_TELEMETRY_DISABLE=true   # Framework sends anonymous usage statistics unless this is set
npm ci
npm run dev      # local preview
npm run build    # writes docs/observable, which GitHub Pages serves after a merge
```

The CSV files hold totals only, no accounts. They were exported by hand on 2026-12-28 and don't go out of date, because the data window is fixed.
The export cost at most 120 MiB of BigQuery reads (its cap; the billed figure wasn't recorded).

## Compared with dbt Charts

| | dbt Charts | Observable Framework |
|---|---|---|
| Change the month on the public page | Static page: not possible. Hosted page: 12 s the first time, 0.7 s after | About 0.04 s, with no network request |
| Page download, compressed | 436 KB | 312 KB, of which 100 KB is the font |
| Code to maintain | 135 lines of YAML | About 575 lines of JavaScript, CSS and Markdown, for three more charts |
| Link to dbt | Reads models through `ref()` and checks columns | None. Someone has to export the marts again if they change |
| Look | Theme options | Anything CSS can do |

Times are from one machine, and the Framework ones from a local server. The two pages don't show the same charts: this one adds retention, days active and bot share.

## What was tested

- All seven months update the tiles and charts, and every tile matches `mart_kpi_monthly`.
- No accessibility problems found by axe-core at phone width, in light and dark. The month filter works from the keyboard.
- No sideways scrolling at 390 px and 1360 px.

## Watch out for

- The newest Framework release is 1.13.4, from March 2026, and the one before it is from April 2025. `npm audit` reports 7 vulnerabilities in the packages that build the site.
- Framework's page shell sets no language and blocks zooming on phones. `src/index.md` fixes both.
