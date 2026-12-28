# Dashboard

One page, [`charts/user-growth.yml`](../charts/user-growth.yml), built with [dbt Charts](https://docs.dbtcharts.com). It reads the `mart_` tables and
`dim_date` through `ref()`. It replaced the Data Studio dashboard on 2026-12-28 ([why](dashboard-tools/README.md)).

**Public page:** [tacio.github.io/cadence/dashboard](https://tacio.github.io/cadence/dashboard/). It is a snapshot, so the month filter works only
locally or on the hosted version. The data window is fixed (Sep 2024 to Apr 2025), so the snapshot doesn't go out of date.

**Not on the page yet:** retention, L28 and bot share. Their marts exist (`mart_cohort_retention`, `mart_l28_histogram`, `mart_bot_share_monthly`).

## What was tested

- `dct validate` passes, and it checks every table and column against the dbt models. With `--strict` it fails, only because of the warning below.
- The month filter updates all four tiles and both charts. With stored query results a change took 0.7 seconds on one machine.
- On the local server the page goes blank for over a second on each filter change, because `dct serve` reloads the whole page.
- The April 2025 tiles should read 6.41M MAU, 741K average DAU, 11.6% stickiness and a 0.98 quick ratio, matching the README.
- `dct validate` warns that it can't read the columns of `mart_kpi_daily`, because the model builds them with a loop. The warning is harmless.

**Hosted version, tested on 2026-12-28:**

- The free plan allows a public link, and the page doesn't go blank: each widget shows a spinner.
- The first choice of each month takes 12 seconds, and 0.7 seconds once its result is stored. Of the 12 seconds, 10.5 pass before
  dbt Charts sends any query; BigQuery needs about 1.

It misses the target of about a second per filter change, so the static page stays the public one.

## 1. See it locally, with the month filter

```bash
export GCP_PROJECT=<your project id>
export DO_NOT_TRACK=1                      # dct sends anonymous usage statistics unless this is set
uv pip install -p .venv/bin/python "dbt-charts[bigquery]~=1.0"   # without uv, see below
.venv/bin/dbt deps                         # installs exactly the packages the project lists
.venv/bin/dbt parse --target prod          # dct reads table names from this
.venv/bin/dct validate --warehouse charts  # BigQuery dry run, not billed
.venv/bin/dct serve
```

If uv says no version matches because of `exclude-newer`, your uv setup skips recent releases, and 1.0.0 came out on 2026-12-22.
Allow this one package by adding `--exclude-newer-package dbt-charts=2026-12-23` to that command, or wait until 2027-01-01.

Without uv, run `.venv/bin/python -m ensurepip` and then `.venv/bin/python -m pip install "dbt-charts[bigquery]~=1.0"`.

BigQuery bills at least 10 MB per table read, so a view that isn't stored yet costs about 50 MB of the free 1 TiB.

## 2. Publish it

The public page is a static file that GitHub Pages serves from `docs/`. With the setup from step 1:

```bash
.venv/bin/dct render charts/user-growth.yml --no-cache --format html -o docs/dashboard/index.html
.venv/bin/dct render charts/user-growth.yml --format png -o docs/dashboard.png
```

Commit both files; the page updates after the merge. It costs about 50 MB of BigQuery reads.

## 3. Optional: the hosted version

This brings the month filter to the public page. It needs a dbt Charts account and a read-only BigQuery key.
The platform reads the default branch.

```bash
# a read-only key that can see only the cadence dataset
gcloud iam service-accounts create dbt-charts --project $GCP_PROJECT
SA=dbt-charts@$GCP_PROJECT.iam.gserviceaccount.com
gcloud projects add-iam-policy-binding $GCP_PROJECT --member serviceAccount:$SA --role roles/bigquery.jobUser
bq show --format=prettyjson $GCP_PROJECT:cadence > /tmp/ds.json
# add {"role": "READER", "userByEmail": "<the $SA address>"} to "access" in /tmp/ds.json, then:
bq update --source /tmp/ds.json $GCP_PROJECT:cadence
gcloud iam service-accounts keys create /tmp/dct-key.json --iam-account $SA

.venv/bin/dct cloud login                  # sign up or sign in, and create an organization
.venv/bin/dct cloud project connect git --org <org> --git-url https://github.com/tacio/cadence
.venv/bin/dct cloud connection create --org <org> --type bigquery --keyfile /tmp/dct-key.json \
  --set project=$GCP_PROJECT --set dataset=cadence --project <project> --map-all-sources
rm /tmp/dct-key.json /tmp/ds.json
.venv/bin/dct cloud render user-growth --org <org> --project <project>   # the first render can fail if it ran before the connection
.venv/bin/dct cloud status --org <org>     # says what is still missing

# public link
.venv/bin/dct cloud public allow --org <org>
.venv/bin/dct cloud public allow --org <org> --project <project>
.venv/bin/dct cloud access general public --org <org> --project <project>
```

Connecting writes a `published_to` line into `dbt_charts.yml`; commit it. After a push, `dct cloud project sync` updates the hosted page right away.
