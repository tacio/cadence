# Speed test

The same page in six tools: a month filter, one number (average DAU) and a line chart with three lines. The rows are invented, 13 months of
them. A Postgres view that waits one second per query stands in for BigQuery, so nothing here touches the real warehouse.

`bench.mjs` opens each page five times in Chrome with an empty cache on a 20 Mbit/s, 40 ms connection, changes the month three times per visit,
and writes the medians to `result.json`. Everything ran on one 4-core machine on 2026-12-27. Page weights are gzipped.

| Tool | Version | How it was set up |
| --- | --- | --- |
| ECharts | 6.1.0 | Static page, rows baked into a JSON file |
| Dash | 4.5.2 | Rows loaded into memory at start, two workers |
| Streamlit | 1.69.0 | Rows kept in memory with `st.cache_data`, behind a gzip proxy |
| dbt Charts | 1.0.0 | `dct serve` on this machine, once with its cache and once without. The hosted version was tested later, on the real page (see the [study](../../README.md#speed-test)) |
| Evidence | 0.18.0 | Official container, default settings |
| Metabase | `latest` image of 2026-12-27 | Official container, default settings, public link |

To run it again:

1. `python make_data.py`, then `npm install`, then `python echarts/build.py`.
2. `docker network create bench`, start `postgres:17-alpine` on it as `pg` with port 5439, password `bench` and `data/` mounted at `/data`, and load `warehouse.sql`.
3. Start one tool on the port in its `bench.config.mjs`. Set `BENCH_PASSWORD=bench` for dbt Charts and Evidence. `metabase/setup.py` prints the id for `METABASE_LINK`.
4. `node bench.mjs dash/bench.config.mjs`
