# Which dashboard tool?

A comparison of 34 dashboard tools for this project, scored on 18 criteria. Measured and scored on 2026-12-27.

**Status: decided on 2026-12-28, against this ranking.** The dashboard is built with [Observable Framework](../dashboard.md), 18th in the matrix.

1. dbt Charts replaced Data Studio first, on one condition: a filter change on its hosted page had to take about a second. It took 12.
2. The same page was then built in Observable Framework. A month change took about 0.04 seconds, and it looked far better side by side.

Both are still online to compare: [Observable Framework](https://tacio.github.io/cadence/dashboard/), the dashboard, and
[dbt Charts](https://dbtcharts.com/ubiquiser/cadence/d/user-growth), kept for contrast and built from [`charts/`](../../charts/user-growth.yml).

**Why the ranking missed it: the AI scoring wasn't good enough.** Agents scored each tool from facts, documentation and a few screenshots, which was
probably too little evidence to judge how a tool looks and feels in use. They gave dbt Charts 4.0 for visual appeal and Framework 4.5, a gap far
smaller than the one between the two finished pages. Different weights would not have fixed it: with visual appeal counting four times as much,
dbt Charts and Dash still tied for first.

Better scoring is out of scope for this project, so the scores below stay as they were. Don't rule a tool out because of
its rank; build a page in the ones that interest you. The measured facts (prices, permissions, repository activity, speed test) don't depend on the scoring.

## Result of the ranking, 2026-12-27

- **Data Studio, used until 2026-12-28, ranks 31st of 34 for this project and 32nd for a company.** It is free and easy to
  share, but nothing about it lives in git, CI can't check it, and an agent can't build it.
- **For this project the matrix ends in a tie: Plotly Dash 4.21, dbt Charts 4.20, Power BI 4.14.** Gaps this small are noise,
  so the choice comes down to what matters most:
  - **dbt Charts** fits the repo best. It reads the dbt models with `ref()`, puts each dashboard in dbt lineage, and checks dashboards and their queries in a pull request.
  - **Plotly Dash** is faster. In the [speed test](#speed-test) a filter change took 0.3 seconds, against 1.2 to 3 seconds in dbt Charts. But every filter is hand-written code, and free apps sleep after 15 minutes.
- **Recommendation at the time: try dbt Charts first, on one page, and keep it only if it passes two tests.** Its free plan must allow a public link, and a filter
  change on the hosted page must take about a second or less. If either fails, use Dash. dbt Charts is also four months old, and its prices are still marked as estimates.
- **For a company, Rill leads (4.31), then Power BI and Panel (both 4.20).** Rill and Power BI have all four permission features built in.
  Panel leaves most of them to your own code. The cheapest published price for all four is Power BI at $770 a month for 55 people.
- **Building your own is the fastest to use and the most work.** The best stack, with Apache ECharts, ranks 16th here and 22nd for a company.

## The five branches

| Branch | What it is | Best for this project | Best for a company |
| --- | --- | --- | --- |
| Enterprise | Bought platforms, built mostly in a UI | Power BI (4.14) | Power BI (4.20) |
| Self-service | A server where people query and build charts | Metabase (3.98) | Metabase (4.13) |
| Data science | Python apps and notebooks | Plotly Dash (4.21) | Panel (4.20) |
| Build your own | A whole home-made stack around a JavaScript chart library | Apache ECharts (3.85) | Apache ECharts (3.61) |
| BI as code | Dashboards as short text files next to the SQL | dbt Charts (4.20) | Rill (4.31) |

"BI as code" is a branch of its own because its tools are configured, not programmed, yet the files in git
are the source of truth. Evidence and dbt Charts belong here.

**Build your own** is scored as a complete stack, because a chart library is only one part of a dashboard. The same BigQuery connection,
filters, refresh, sign-in, permissions and hosting are assumed around each library. See [build-your-own-stack.md](build-your-own-stack.md).

BloodQL was also considered. It has no BigQuery connector, so it fails the one hard requirement and is not ranked.

## Matrix: this project

One author, public link, cheapest edition that does the job. Scores run from 1 to 5. Every single criterion is in [matrix.csv](matrix.csv).

<!-- matrix_portfolio:start -->
| # | Tool | Branch | Total | Features | Speed | Cost and effort | Governance | AI-readiness | Visual appeal | Maturity and liveness | Portfolio fit |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 1 | Plotly Dash | Data science | **4.21** | 4.5 | 4.0 | 4.7 | 3.2 | 5.0 | 3.9 | 5.0 | 3.5 |
| 2 | dbt Charts | BI as code | **4.20** | 4.5 | 3.5 | 5.0 | 4.4 | 5.0 | 4.0 | 2.3 | 3.5 |
| 3 | Power BI | Enterprise | **4.14** | 5.0 | 3.5 | 4.2 | 3.8 | 3.8 | 3.5 | 5.0 | 5.0 |
| 4 | Rill | BI as code | **4.11** | 5.0 | 4.0 | 3.9 | 4.2 | 4.4 | 4.0 | 3.7 | 3.5 |
| 5 | Streamlit | Data science | **4.09** | 4.5 | 4.0 | 4.7 | 3.4 | 4.4 | 3.5 | 4.7 | 3.5 |
| 6 | Panel | Data science | **4.03** | 4.5 | 3.4 | 4.6 | 2.9 | 5.0 | 3.9 | 4.7 | 3.5 |
| 7 | Metabase | Self-service | **3.98** | 5.0 | 3.1 | 4.3 | 3.0 | 4.4 | 3.5 | 5.0 | 4.0 |
| 8 | marimo | Data science | **3.98** | 5.0 | 3.4 | 4.4 | 2.9 | 5.0 | 3.5 | 4.3 | 3.5 |
| 9 | Vizro | Data science | **3.98** | 5.0 | 3.5 | 4.5 | 3.2 | 5.0 | 4.0 | 3.0 | 3.0 |
| 10 | Apache Superset | Self-service | **3.90** | 5.0 | 2.5 | 4.3 | 3.5 | 3.8 | 3.5 | 5.0 | 4.0 |
| 11 | Evidence | BI as code | **3.90** | 5.0 | 2.5 | 4.6 | 3.0 | 4.4 | 4.0 | 4.0 | 3.5 |
| 12 | Quarto | Data science | **3.89** | 4.1 | 4.5 | 4.3 | 2.9 | 4.0 | 3.9 | 4.0 | 3.5 |
| 13 | Shiny for Python | Data science | **3.88** | 5.0 | 3.4 | 4.3 | 2.9 | 4.6 | 3.9 | 3.3 | 3.5 |
| 14 | Visivo | BI as code | **3.88** | 4.5 | 3.4 | 4.7 | 3.0 | 5.0 | 3.5 | 2.7 | 3.5 |
| 15 | Lightdash | BI as code | **3.87** | 5.0 | 2.5 | 3.5 | 4.5 | 4.4 | 3.0 | 4.3 | 4.0 |
| 16 | Apache ECharts | Build your own | **3.85** | 3.5 | 5.0 | 4.1 | 2.4 | 4.0 | 3.9 | 4.7 | 3.5 |
| 17 | Tableau | Enterprise | **3.83** | 5.0 | 3.5 | 3.9 | 3.3 | 3.8 | 3.5 | 5.0 | 3.0 |
| 18 | Observable Framework | BI as code | **3.78** | 4.0 | 5.0 | 4.4 | 2.9 | 2.8 | 4.5 | 2.0 | 4.0 |
| 19 | Grafana | Self-service | **3.76** | 4.1 | 1.5 | 4.9 | 3.6 | 4.4 | 3.0 | 5.0 | 3.5 |
| 20 | Sigma | Enterprise | **3.76** | 5.0 | 3.1 | 3.5 | 3.8 | 4.4 | 3.0 | 4.0 | 3.5 |
| 21 | AG Charts | Build your own | **3.76** | 3.0 | 5.0 | 4.1 | 2.6 | 4.6 | 3.5 | 3.7 | 3.5 |
| 22 | Malloy Publisher | BI as code | **3.71** | 4.5 | 3.1 | 4.5 | 3.5 | 4.4 | 2.9 | 2.7 | 3.5 |
| 23 | Observable Plot | Build your own | **3.66** | 3.5 | 5.0 | 4.1 | 2.6 | 2.8 | 3.9 | 3.7 | 3.5 |
| 24 | Looker | Enterprise | **3.65** | 3.6 | 3.1 | 3.5 | 4.0 | 4.4 | 3.0 | 5.0 | 3.0 |
| 25 | Recharts | Build your own | **3.65** | 3.0 | 5.0 | 4.1 | 2.6 | 3.4 | 2.9 | 5.0 | 3.5 |
| 26 | Omni | Enterprise | **3.64** | 4.5 | 3.5 | 3.5 | 3.8 | 4.4 | 3.5 | 3.3 | 2.0 |
| 27 | Qlik Cloud Analytics | Enterprise | **3.61** | 4.5 | 3.5 | 3.5 | 3.4 | 3.8 | 3.0 | 4.0 | 3.5 |
| 28 | AnyChart | Build your own | **3.60** | 3.5 | 5.0 | 3.4 | 2.4 | 3.6 | 3.9 | 4.0 | 3.5 |
| 29 | Redash | Self-service | **3.59** | 4.5 | 4.5 | 3.8 | 2.6 | 2.2 | 3.0 | 4.7 | 4.0 |
| 30 | Hex | Data science | **3.47** | 3.5 | 3.1 | 5.0 | 2.5 | 4.4 | 3.0 | 3.7 | 1.5 |
| 31 | Data Studio | Self-service | **3.45** | 4.0 | 3.1 | 5.0 | 2.1 | 1.8 | 3.5 | 4.0 | 4.0 |
| 32 | Bruin DAC | BI as code | **3.41** | 3.1 | 3.2 | 4.6 | 2.8 | 4.0 | 3.5 | 2.7 | 2.5 |
| 33 | Voila | Data science | **3.41** | 4.1 | 3.4 | 4.3 | 2.1 | 2.8 | 3.5 | 3.7 | 3.5 |
| 34 | D3 | Build your own | **3.40** | 1.9 | 5.0 | 4.0 | 2.4 | 2.8 | 3.4 | 4.0 | 4.0 |
<!-- matrix_portfolio:end -->

## Matrix: a company

Five authors and 50 signed-in viewers. Permissions and maturity weigh more; public link and recruiter value weigh nothing.

<!-- matrix_company:start -->
| # | Tool | Branch | Total | Features | Speed | Cost and effort | Governance | AI-readiness | Visual appeal | Maturity and liveness |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 1 | Rill | BI as code | **4.31** | 5.0 | 4.0 | 4.2 | 4.5 | 4.4 | 4.0 | 3.7 |
| 2 | Power BI | Enterprise | **4.20** | 5.0 | 3.6 | 4.4 | 4.0 | 3.8 | 3.5 | 5.0 |
| 3 | Panel | Data science | **4.20** | 4.5 | 4.0 | 4.4 | 3.5 | 5.0 | 4.0 | 4.7 |
| 4 | Lightdash | BI as code | **4.15** | 5.0 | 2.4 | 4.2 | 4.6 | 4.4 | 3.0 | 4.3 |
| 5 | dbt Charts | BI as code | **4.14** | 4.5 | 3.4 | 5.0 | 4.2 | 5.0 | 4.0 | 2.3 |
| 6 | Metabase | Self-service | **4.13** | 5.0 | 2.7 | 4.4 | 3.8 | 4.4 | 3.5 | 5.0 |
| 7 | marimo | Data science | **4.04** | 5.0 | 4.0 | 3.9 | 3.3 | 5.0 | 3.5 | 4.3 |
| 8 | Tableau | Enterprise | **4.01** | 5.0 | 3.4 | 4.4 | 3.4 | 3.8 | 3.5 | 5.0 |
| 9 | Streamlit | Data science | **4.01** | 4.5 | 3.6 | 4.1 | 3.5 | 4.4 | 3.5 | 4.7 |
| 10 | Evidence | BI as code | **4.00** | 5.0 | 2.4 | 3.9 | 4.1 | 4.4 | 4.0 | 4.0 |
| 11 | Plotly Dash | Data science | **3.98** | 4.5 | 4.4 | 2.9 | 3.4 | 5.0 | 4.0 | 5.0 |
| 12 | Apache Superset | Self-service | **3.96** | 5.0 | 2.4 | 4.5 | 3.6 | 3.8 | 3.5 | 5.0 |
| 13 | Grafana | Self-service | **3.96** | 4.1 | 2.4 | 4.7 | 3.7 | 4.4 | 3.0 | 5.0 |
| 14 | Sigma | Enterprise | **3.92** | 5.0 | 2.7 | 3.9 | 4.0 | 4.4 | 3.0 | 4.0 |
| 15 | Vizro | Data science | **3.89** | 5.0 | 4.0 | 4.0 | 3.2 | 5.0 | 4.0 | 3.0 |
| 16 | Shiny for Python | Data science | **3.88** | 5.0 | 3.6 | 3.3 | 3.7 | 4.6 | 4.0 | 3.3 |
| 17 | Looker | Enterprise | **3.86** | 3.6 | 2.7 | 3.9 | 3.9 | 4.4 | 3.0 | 5.0 |
| 18 | Omni | Enterprise | **3.84** | 4.5 | 3.4 | 3.9 | 3.8 | 4.4 | 3.5 | 3.3 |
| 19 | Qlik Cloud Analytics | Enterprise | **3.83** | 4.5 | 3.6 | 4.2 | 3.6 | 3.8 | 3.0 | 4.0 |
| 20 | Visivo | BI as code | **3.77** | 4.5 | 3.9 | 4.2 | 3.1 | 5.0 | 3.5 | 2.7 |
| 21 | Quarto | Data science | **3.71** | 4.1 | 3.6 | 2.9 | 3.7 | 4.0 | 4.0 | 4.0 |
| 22 | Apache ECharts | Build your own | **3.61** | 3.5 | 3.7 | 3.5 | 3.0 | 4.0 | 4.0 | 4.7 |
| 23 | Redash | Self-service | **3.60** | 4.5 | 4.6 | 4.1 | 2.8 | 2.2 | 3.0 | 4.7 |
| 24 | Malloy Publisher | BI as code | **3.56** | 4.5 | 2.4 | 3.7 | 3.7 | 4.4 | 3.0 | 2.7 |
| 25 | Observable Framework | BI as code | **3.54** | 4.0 | 5.0 | 3.8 | 3.3 | 2.8 | 4.5 | 2.0 |
| 26 | AG Charts | Build your own | **3.52** | 3.0 | 3.7 | 3.5 | 3.2 | 4.6 | 3.5 | 3.7 |
| 27 | Recharts | Build your own | **3.50** | 3.0 | 3.7 | 3.5 | 3.2 | 3.4 | 3.0 | 5.0 |
| 28 | AnyChart | Build your own | **3.48** | 3.5 | 3.7 | 3.5 | 3.0 | 3.6 | 4.0 | 4.0 |
| 29 | Hex | Data science | **3.46** | 3.5 | 2.7 | 3.7 | 3.2 | 4.4 | 3.0 | 3.7 |
| 30 | Bruin DAC | BI as code | **3.41** | 3.1 | 1.7 | 5.0 | 3.3 | 4.0 | 3.5 | 2.7 |
| 31 | Observable Plot | Build your own | **3.41** | 3.5 | 3.7 | 3.5 | 3.2 | 2.8 | 4.0 | 3.7 |
| 32 | Data Studio | Self-service | **3.29** | 4.0 | 2.7 | 5.0 | 2.4 | 1.8 | 3.5 | 4.0 |
| 33 | Voila | Data science | **3.27** | 4.1 | 2.6 | 3.9 | 2.8 | 2.8 | 3.5 | 3.7 |
| 34 | D3 | Build your own | **3.13** | 1.9 | 3.7 | 3.3 | 3.0 | 2.8 | 3.5 | 4.0 |
<!-- matrix_company:end -->

Prices are for licenses or the vendor's hosting plan. Servers and the staff time to run or build things are not
included, which flatters the self-hosted tools here. "Cost and effort" does count services to run and parts you must write.

## Permission model

What each tool offers in the edition priced for a company. "Own code" means that you write the sign-in or the
check yourself, or put a generic proxy in front. "Public" means a dashboard opens with no login.

<!-- permissions:start -->
| Tool | Edition for 5 authors + 50 viewers | Price a month | Public and private | Roles decide who sees what | Row-level security | Different filters or parts per user |
| --- | --- | --- | --- | --- | --- | --- |
| Power BI | Power BI Pro for all 55 users | $770 | yes | yes | yes | yes |
| Qlik Cloud Analytics | Premium, hosted by Qlik | $2,750 | yes | yes | yes | yes |
| Sigma | Paid Sigma organization: 5 Build licenses and 50 View licenses | quote / not published | yes | yes | yes | yes |
| Metabase | Pro (cloud or self-hosted, same price) | $1,115 | yes | yes | yes | yes |
| Lightdash | Cloud Pro with the embedding add-on | $3,000 | yes | yes | yes | yes |
| Rill | Rill Cloud Growth, 55 seats | $1,938 | yes | yes | yes | yes |
| Apache Superset | Open source 6.1.0, self-hosted | $0 | yes | yes | yes | own code |
| Grafana | Grafana OSS, self-hosted | $0 | yes | yes | yes | own code |
| Evidence | Evidence Studio Enterprise (vendor-hosted) | quote / not published | own code | yes | yes | yes |
| Tableau | Tableau Cloud Standard, role-based licenses | $1,125 | no | yes | yes | yes |
| Looker | Looker (Google Cloud core) Enterprise, hosted by Google | quote / not published | no | yes | yes | yes |
| Omni | Omni, vendor-hosted, quoted annual contract | quote / not published | no | yes | yes | yes |
| Redash | Open source, self-hosted with Docker Compose (the only edition) | $0 | yes | yes | no | yes |
| Data Studio | Data Studio (free). Pro adds no permission point under the rubric in the pages read. | $0 | yes | yes | yes | no |
| Plotly Dash | Dash Enterprise 6, self-hosted on the company's Kubernetes cluster | $4,167 | yes | yes | own code | own code |
| Streamlit | Streamlit in Snowflake on Snowflake Enterprise Edition, container runtime | $528 | own code | yes | yes | own code |
| Quarto | Posit Connect (self-managed, commercial), Basic tier, with the dashboard as a Shiny-backed Quarto document where rows differ by user | quote / not published | yes | yes | own code | own code |
| Shiny for Python | Posit Connect Cloud, Advanced plan (hosted by Posit) | quote / not published | yes | yes | own code | own code |
| Hex | Team, hosted by Hex | quote / not published | yes | yes | own code | own code |
| Malloy Publisher | Credible Enterprise (vendor-hosted platform built on Malloy) | quote / not published | no | yes | yes | yes |
| Panel | Open source Panel served with `panel serve` on Google Cloud Run (1 vCPU, 2 GiB, one always-on instance) with Panel's built-in OAuth sign-in (Google, Azure Entra ID, Okta, GitHub, GitLab and others) | $0 | yes | own code | own code | own code |
| marimo | Open source marimo, self-hosted as an ASGI app (create_asgi_app in FastAPI) with the company's own sign-in middleware | $0 | own code | own code | own code | own code |
| Voila | Voila server, self-hosted behind JupyterHub (for example The Littlest JupyterHub) with the third-party open source jhub-apps launcher | $0 | own code | own code | own code | own code |
| Vizro | Vizro open source on Cloud Run, one service per access group, Identity-Aware Proxy for sign-in | $0 | own code | own code | own code | own code |
| D3 | D3 7.9.2 (open source) in a self-built, self-hosted web app with sign-in and server-side checks written by the owner | $0 | own code | own code | own code | own code |
| Apache ECharts | Open source library in a self-built, served web app with own sign-in and authorization code | $0 | own code | own code | own code | own code |
| AG Charts | AG Charts Community (MIT) inside a self-built served web app with the owner's own sign-in and access code | $0 | own code | own code | own code | own code |
| AnyChart | SaaS Annual license, one product (AnyChart), self-hosted web app | $42 | own code | own code | own code | own code |
| Observable Plot | Same open source library, in a self-written web app with a server and sign-in, on the company's own host | $0 | own code | own code | own code | own code |
| Recharts | MIT library in a served React app (for example a Node server) with sign-in, roles and data filtering written by the owner | $0 | own code | own code | own code | own code |
| dbt Charts | dbt Charts Platform, Create plan (5 Create seats, 50 free viewers) | $50 | yes | yes | no | no |
| Bruin DAC | Bruin Cloud Team (pay as you go), vendor-hosted | $0 | own code | yes | own code | no |
| Observable Framework | Open source, self-hosted static build behind the company's own sign-in proxy, plus a self-written API for per-user data | $0 | own code | own code | own code | own code |
| Visivo | Open source CLI; separate static bundles behind the company's own access-controlled host or proxy | $0 | own code | own code | no | no |
<!-- permissions:end -->

**Features that need a paid tier:**

| Tool | Free or cheaper tier | What needs the dearer tier |
| --- | --- | --- |
| Metabase | Open source has public links and groups | Row and column security: Pro |
| Lightdash | Open source has roles, but no login-free dashboards | Public links: Cloud Pro plus an add-on, or a self-hosted Enterprise license |
| Rill | Starter has public projects, groups and per-user parts | Row-level security: Growth |
| Evidence | Self-hosted has one shared login or none; Studio Team ($2,500) has groups | Row-level security: Studio Enterprise |
| Malloy Publisher | Rules are in the open source model, but you supply sign-in | Row and column rules with hosted sign-in: Credible Enterprise |
| Plotly Dash | Plotly Cloud shares with named people only | Groups: Dash Enterprise |
| Streamlit | Community Cloud allows one private app and an email list | Row-level security: Snowflake Enterprise Edition |

Superset and Grafana have public dashboards, roles and row-level security in the free edition. In Grafana,
the row rules come from BigQuery itself.

## Speed test

Speed counts twice in the matrix: how fast the first chart shows, and how fast a filter change answers. Those scores follow from how each
tool works, because the hosted tools can't be timed without an account. To check them, the same small page was built in six
tools and timed in Chrome, with a stand-in warehouse that takes one second per query ([setup](speed/bench/README.md)).

<!-- bench:start -->
| Page | Size | First chart | After a filter change | First load score | Filter score |
| --- | --- | --- | --- | --- | --- |
| Apache ECharts, static page | 0.38 MB | 0.46 s | **0.03 s** | 5 | 5 |
| Streamlit | 1.55 MB | 1.08 s | **0.14 s** | 4 | 4 |
| Plotly Dash | 1.77 MB | 0.47 s | **0.3 s** | 4 | 4 |
| dbt Charts, month seen before | 0.75 MB | 1.31 s | **1.22 s** | 4 | 3 |
| Metabase | 1.81 MB | 2.72 s | **1.33 s** | 4 | 2 |
| Evidence | 1.56 MB | 2.68 s | **2.17 s** | 3 | 2 |
| dbt Charts, month not seen before | 0.75 MB | 2.22 s | **3.05 s** | 4 | 3 |
<!-- bench:end -->

- **Where the filter runs decides the speed.** In the browser or from server memory it takes 0.3 seconds or less. If the warehouse is asked again, it takes 1.3 to 3 seconds.
- **dbt Charts takes over a second even when it has the answer stored,** because its server redraws the page.
  Most of that wait came from the default labels on the lines: with a legend, a change took 0.7 seconds. The hosted version, tested later, took
  12 seconds for a month not seen before and 0.7 seconds after.
- **The test corrected the rules.** Streamlit reruns its whole script on every change, and the first rules marked it down for that. It turned out to be
  faster than Dash, so that penalty was removed. Four tools were also marked as heavy but measured under 2 MB.

## How firm is the ranking?

Weights are opinions, so the ranking was rerun with other weights ([sensitivity.csv](sensitivity.csv)). For this project, across 21 variants,
Dash came first in 11, dbt Charts in 7, Power BI in 2 and Rill in 1. For a company, Rill came first in 12 of 19. Two opinions matter most:

- If **maturity** counts double, dbt Charts drops out of the top five.
- If **governance** (git, dbt, CI, permissions) counts double, dbt Charts is first.

A harder test drew 5,000 random versions: each weight moved by up to half, and each judged score had a 50% chance of moving one point.

This project:

<!-- random_portfolio:start -->
| Tool | First | In the top five |
| --- | --- | --- |
| Plotly Dash | 34% | 91% |
| dbt Charts | 28% | 86% |
| Power BI | 16% | 72% |
| Streamlit | 10% | 66% |
| Rill | 9% | 61% |
| Panel | 1% | 29% |
| Metabase | 1% | 24% |
| marimo | 0% | 15% |
| Vizro | 0% | 13% |
| Apache Superset | 0% | 8% |
<!-- random_portfolio:end -->

A company:

<!-- random_company:start -->
| Tool | First | In the top five |
| --- | --- | --- |
| Rill | 48% | 94% |
| Power BI | 19% | 78% |
| Panel | 12% | 71% |
| Lightdash | 6% | 58% |
| Metabase | 7% | 56% |
| dbt Charts | 6% | 45% |
| Streamlit | 1% | 19% |
| marimo | 0% | 17% |
| Tableau | 0% | 16% |
| Grafana | 0% | 11% |
<!-- random_company:end -->

## Method

1. **Rules first.** The [rubric](rubric.md) and [weights](weights.csv) were written before any tool was scored. Speed and ready-made parts were
   added in a second round, again with rules first; one speed rule was then corrected by the [speed test](#speed-test). That is when home-built dashboards became whole stacks. The older weights kept their proportions.
2. **BigQuery is pass or fail.** The other 18 criteria are 10 measured (a rule turns a fact into a score) and 8 judged (scored 1 to 5 against written anchors).
3. **Separate agents per tool.** One AI agent collected [facts](facts/) with sources, and another the [speed and effort facts](speed/facts/). A different one gave the judged
   [scores](scores/), each with a reason, seeing only the rubric, that facts file and its screenshots ([briefs](agent-briefs.md)).
4. **Repository activity by script.** [measure_repos.py](measure_repos.py) read stars and commits from GitHub.
5. **One consistency pass.** Researchers sometimes counted the same thing differently. Each correction to a fact is listed with its reason in
   [adjustments.csv](adjustments.csv). No judged score was changed.
6. **Script does the math.** `python docs/dashboard-tools/build_matrix.py` rebuilds every table here.

## Limits

- **Most tools were not installed.** Six were run for the speed test. Everything else rests on documentation, source code and screenshots.
- **Hosted tools were not timed for the scores.** That includes Data Studio, Power BI and Rill. Only dbt Charts was timed later, with one click per month. When page size or a loading sign could not be confirmed, the lower score was used.
- **Each judged score is one AI opinion.** The random test above shows how much that matters.
- **Unconfirmed facts count against a tool.** They are listed in [open_points.csv](open_points.csv). If all went the tools' way, dbt Charts would come
  first in both cases. For a company that needs row-level security, which no page mentions.
- **Default look is the weakest score.** Where no official screenshot could be downloaded, it is a neutral 3.
- **Judged scores are the same in both cases.** Interactivity was scored on the public edition.
- **Recruiter value is thin.** Only Power BI, Tableau and Looker appear in the job-posting count that was found (6,877 postings, May 2026).
- Prices and features change monthly. Facts files carry the date and the links.
