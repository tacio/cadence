# dbt Charts trial

Page 1 of the Data Studio dashboard, rebuilt as [`charts/user-growth.yml`](../charts/user-growth.yml). It reads the `mart_` tables and
`dim_date` through `ref()`, and adds a month filter. The Data Studio dashboard stays the live one.

**Keep dbt Charts only if both are true:**

1. The hosted page can be public on the free plan. The pricing page doesn't say.
2. A filter change on the hosted page takes about a second or less, and the page doesn't go blank.

If either fails, delete `charts/`, `dbt_charts.yml` and this file, and use Dash ([study](dashboard-tools/README.md)).

## Tested so far

With stand-in data in the same tables, on one machine:

- `dct validate --strict` passes, and it checks every table and column against the dbt models.
- The month filter updates all four tiles and both charts.
- A filter change took 0.7 seconds with stored query results. With the default labels on the lines it took 3 to 4 seconds, so the chart uses a legend.

The page also runs on the real BigQuery tables (2026-12-28). On this local server it goes blank for over a second on each filter change,
because `dct serve` reloads the whole page. The dbt Charts source code says the hosted version updates the page in place instead.

The April 2025 tiles should read 6.41M MAU, 741K average DAU, 11.6% stickiness and a 0.98 quick ratio. They differ a little from this repo's README because
the `cadence` tables already hold v2 ([pull request 3](https://github.com/tacio/cadence/pull/3)), which removes more bots and covers October 2024 to April 2025.

**Until pull request 3 is merged, don't run `dbt build --target prod` from this branch or `main`.** It would replace the v2 tables with v1.
After the merge, `dct validate` warns that it can't read the columns of `mart_kpi_daily`, because v2 builds them with a loop. The warning is harmless.

Not tested: the hosted version.

## 1. See it with real data

```bash
git fetch origin && git switch feat/dbt-charts-trial   # until the pull request is merged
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

## 2. Put it online

Do this after the branch is merged, because the platform reads the default branch.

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
.venv/bin/dct cloud status --org <org>     # says what is still missing

# test 1: public link
.venv/bin/dct cloud public allow --org <org>
.venv/bin/dct cloud public allow --org <org> --project <project>
.venv/bin/dct cloud access general public --org <org> --project <project>
```

Then open the link in a private window (test 1) and change the month a few times (test 2).
