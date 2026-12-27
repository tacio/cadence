# Which dashboard tool?

A comparison of 34 dashboard tools for this project, scored on 15 criteria. Measured and scored on 2026-12-27.

**Status: proposal.** The live dashboard is still Data Studio.

## Result

- **Data Studio, used today, ranks 32nd of 34 for this project and last for a company.** It is free and easy to
  share, but nothing about it lives in git, CI can't check it, and an agent can't build it.
- **For this project the matrix ends in a tie: Plotly Dash 4.25, dbt Charts 4.24, Power BI 4.17.** Gaps this
  small are noise. The recommendation is **dbt Charts**, because it is the only one of the three that reads this repo's dbt
  models with `ref()` and puts each dashboard in dbt lineage. It also checks dashboards and their queries in a pull request.
- **For a company, Lightdash, Panel and Rill lead (4.30, 4.27, 4.27).** Lightdash and Rill have all four
  permission features built in. Panel leaves most of them to your own code. The cheapest published price for all four is Power BI at $770
  a month for 55 people.

**Main risk of dbt Charts:** it is four months old, still called beta, and its prices are marked as
estimates. No page confirms that the free plan includes public links, so that is the first thing to test with a free account. If it
fails, Dash is the fallback: more mature, but every filter is hand-written code, and free apps sleep after 15 minutes.

## The five branches

| Branch | What it is | Best for this project | Best for a company |
| --- | --- | --- | --- |
| Enterprise | Bought platforms, built mostly in a UI | Power BI (4.17) | Power BI (4.19) |
| Self-service | A server where people query and build charts | Metabase (4.07) | Metabase (4.14) |
| Data science | Python apps and notebooks | Plotly Dash (4.25) | Panel (4.27) |
| Build your own | JavaScript chart libraries in a hand-made page | Apache ECharts (3.77) | Apache ECharts (3.77) |
| BI as code | Dashboards as short text files next to the SQL | dbt Charts (4.24) | Lightdash (4.30) |

"BI as code" is a branch of its own because its tools are configured, not programmed, yet the files in git
are the source of truth. Evidence and dbt Charts belong here.

BloodQL was also considered. It has no BigQuery connector, so it fails the one hard requirement and is not ranked.

## Matrix: this project

One author, public link, cheapest edition that does the job. Scores run from 1 to 5. Every single criterion is in [matrix.csv](matrix.csv).

<!-- matrix_portfolio:start -->
| # | Tool | Branch | Total | Features | Cost | Governance | AI-readiness | Visual appeal | Maturity and liveness | Portfolio fit |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 1 | Plotly Dash | Data science | **4.25** | 4.5 | 5.0 | 3.1 | 5.0 | 3.9 | 5.0 | 3.5 |
| 2 | dbt Charts | BI as code | **4.24** | 4.5 | 5.0 | 4.4 | 5.0 | 4.0 | 2.3 | 3.5 |
| 3 | Power BI | Enterprise | **4.17** | 5.0 | 3.8 | 3.8 | 3.8 | 3.5 | 5.0 | 5.0 |
| 4 | Panel | Data science | **4.16** | 4.5 | 5.0 | 2.9 | 5.0 | 3.9 | 4.7 | 3.5 |
| 5 | marimo | Data science | **4.12** | 5.0 | 5.0 | 2.9 | 5.0 | 3.5 | 4.3 | 3.5 |
| 6 | Streamlit | Data science | **4.10** | 4.5 | 5.0 | 3.4 | 4.4 | 3.5 | 4.7 | 3.5 |
| 7 | Metabase | Self-service | **4.07** | 5.0 | 4.2 | 3.0 | 4.4 | 3.5 | 5.0 | 4.0 |
| 8 | Apache Superset | Self-service | **4.06** | 5.0 | 4.2 | 3.5 | 3.8 | 3.5 | 5.0 | 4.0 |
| 9 | Evidence | BI as code | **4.06** | 5.0 | 4.6 | 3.0 | 4.4 | 4.0 | 4.0 | 3.5 |
| 10 | Grafana | Self-service | **4.05** | 4.1 | 5.0 | 3.6 | 4.4 | 3.0 | 5.0 | 3.5 |
| 11 | Rill | BI as code | **4.05** | 5.0 | 3.2 | 4.2 | 4.4 | 4.0 | 3.7 | 3.5 |
| 12 | Vizro | Data science | **4.04** | 5.0 | 4.6 | 3.2 | 5.0 | 4.0 | 3.0 | 3.0 |
| 13 | Shiny for Python | Data science | **4.03** | 5.0 | 5.0 | 2.9 | 4.6 | 3.9 | 3.3 | 3.5 |
| 14 | Lightdash | BI as code | **3.99** | 5.0 | 2.6 | 4.5 | 4.4 | 3.0 | 4.3 | 4.0 |
| 15 | Visivo | BI as code | **3.93** | 4.5 | 5.0 | 3.0 | 5.0 | 3.5 | 2.7 | 3.5 |
| 16 | Quarto | Data science | **3.87** | 4.1 | 5.0 | 2.9 | 4.0 | 3.9 | 4.0 | 3.5 |
| 17 | Tableau | Enterprise | **3.78** | 5.0 | 3.2 | 3.3 | 3.8 | 3.5 | 5.0 | 3.0 |
| 18 | Apache ECharts | Build your own | **3.77** | 3.5 | 5.0 | 2.4 | 4.0 | 3.9 | 4.7 | 3.5 |
| 19 | Malloy Publisher | BI as code | **3.77** | 4.5 | 4.6 | 3.5 | 4.4 | 2.9 | 2.7 | 3.5 |
| 20 | Sigma | Enterprise | **3.76** | 5.0 | 2.6 | 3.8 | 4.4 | 3.0 | 4.0 | 3.5 |
| 21 | AG Charts | Build your own | **3.66** | 3.0 | 5.0 | 2.6 | 4.6 | 3.5 | 3.7 | 3.5 |
| 22 | Looker | Enterprise | **3.63** | 3.6 | 2.6 | 4.0 | 4.4 | 3.0 | 5.0 | 3.0 |
| 23 | Observable Framework | BI as code | **3.61** | 4.0 | 5.0 | 2.9 | 2.8 | 4.5 | 2.0 | 4.0 |
| 24 | Observable Plot | Build your own | **3.54** | 3.5 | 5.0 | 2.6 | 2.8 | 3.9 | 3.7 | 3.5 |
| 25 | Omni | Enterprise | **3.53** | 4.5 | 2.6 | 3.8 | 4.4 | 3.5 | 3.3 | 2.0 |
| 26 | Recharts | Build your own | **3.52** | 3.0 | 5.0 | 2.6 | 3.4 | 2.9 | 5.0 | 3.5 |
| 27 | Qlik Cloud Analytics | Enterprise | **3.51** | 4.5 | 2.6 | 3.4 | 3.8 | 3.0 | 4.0 | 3.5 |
| 28 | AnyChart | Build your own | **3.46** | 3.5 | 3.8 | 2.4 | 3.6 | 3.9 | 4.0 | 3.5 |
| 29 | Voila | Data science | **3.45** | 4.1 | 5.0 | 2.1 | 2.8 | 3.5 | 3.7 | 3.5 |
| 30 | Bruin DAC | BI as code | **3.42** | 3.1 | 5.0 | 2.8 | 4.0 | 3.5 | 2.7 | 2.5 |
| 31 | Hex | Data science | **3.40** | 3.5 | 5.0 | 2.5 | 4.4 | 3.0 | 3.7 | 1.5 |
| 32 | Data Studio (today) | Self-service | **3.37** | 4.0 | 5.0 | 2.1 | 1.8 | 3.5 | 4.0 | 4.0 |
| 33 | Redash | Self-service | **3.36** | 4.5 | 3.4 | 2.6 | 2.2 | 3.0 | 4.7 | 4.0 |
| 34 | D3 | Build your own | **3.25** | 1.9 | 5.0 | 2.4 | 2.8 | 3.4 | 4.0 | 4.0 |
<!-- matrix_portfolio:end -->

## Matrix: a company

Five authors and 50 signed-in viewers. Permissions and maturity weigh more; public link and recruiter value weigh nothing.

<!-- matrix_company:start -->
| # | Tool | Branch | Total | Features | Cost | Governance | AI-readiness | Visual appeal | Maturity and liveness |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 1 | Lightdash | BI as code | **4.30** | 5.0 | 3.2 | 4.6 | 4.4 | 3.0 | 4.3 |
| 2 | Panel | Data science | **4.27** | 4.5 | 5.0 | 3.5 | 5.0 | 4.0 | 4.7 |
| 3 | Rill | BI as code | **4.27** | 5.0 | 3.2 | 4.5 | 4.4 | 4.0 | 3.7 |
| 4 | Power BI | Enterprise | **4.19** | 5.0 | 3.8 | 4.0 | 3.8 | 3.5 | 5.0 |
| 5 | marimo | Data science | **4.17** | 5.0 | 5.0 | 3.3 | 5.0 | 3.5 | 4.3 |
| 6 | dbt Charts | BI as code | **4.15** | 4.5 | 5.0 | 4.2 | 5.0 | 4.0 | 2.3 |
| 7 | Metabase | Self-service | **4.14** | 5.0 | 3.0 | 3.8 | 4.4 | 3.5 | 5.0 |
| 8 | Grafana | Self-service | **4.13** | 4.1 | 5.0 | 3.7 | 4.4 | 3.0 | 5.0 |
| 9 | Apache Superset | Self-service | **4.10** | 5.0 | 4.2 | 3.6 | 3.8 | 3.5 | 5.0 |
| 10 | Evidence | BI as code | **4.07** | 5.0 | 2.2 | 4.1 | 4.4 | 4.0 | 4.0 |
| 11 | Plotly Dash | Data science | **4.02** | 4.5 | 2.6 | 3.4 | 5.0 | 4.0 | 5.0 |
| 12 | Streamlit | Data science | **4.01** | 4.5 | 3.8 | 3.5 | 4.4 | 3.5 | 4.7 |
| 13 | Tableau | Enterprise | **3.99** | 5.0 | 3.8 | 3.4 | 3.8 | 3.5 | 5.0 |
| 14 | Sigma | Enterprise | **3.96** | 5.0 | 2.6 | 4.0 | 4.4 | 3.0 | 4.0 |
| 15 | Vizro | Data science | **3.92** | 5.0 | 4.6 | 3.2 | 5.0 | 4.0 | 3.0 |
| 16 | Shiny for Python | Data science | **3.91** | 5.0 | 2.6 | 3.7 | 4.6 | 4.0 | 3.3 |
| 17 | Looker | Enterprise | **3.89** | 3.6 | 2.6 | 3.9 | 4.4 | 3.0 | 5.0 |
| 18 | Visivo | BI as code | **3.78** | 4.5 | 5.0 | 3.1 | 5.0 | 3.5 | 2.7 |
| 19 | Quarto | Data science | **3.78** | 4.1 | 2.6 | 3.7 | 4.0 | 4.0 | 4.0 |
| 20 | Omni | Enterprise | **3.78** | 4.5 | 2.6 | 3.8 | 4.4 | 3.5 | 3.3 |
| 21 | Apache ECharts | Build your own | **3.77** | 3.5 | 5.0 | 3.0 | 4.0 | 4.0 | 4.7 |
| 22 | Qlik Cloud Analytics | Enterprise | **3.72** | 4.5 | 3.2 | 3.6 | 3.8 | 3.0 | 4.0 |
| 23 | AG Charts | Build your own | **3.65** | 3.0 | 5.0 | 3.2 | 4.6 | 3.5 | 3.7 |
| 24 | Recharts | Build your own | **3.63** | 3.0 | 5.0 | 3.2 | 3.4 | 3.0 | 5.0 |
| 25 | AnyChart | Build your own | **3.61** | 3.5 | 5.0 | 3.0 | 3.6 | 4.0 | 4.0 |
| 26 | Malloy Publisher | BI as code | **3.56** | 4.5 | 2.2 | 3.7 | 4.4 | 3.0 | 2.7 |
| 27 | Observable Plot | Build your own | **3.51** | 3.5 | 5.0 | 3.2 | 2.8 | 4.0 | 3.7 |
| 28 | Bruin DAC | BI as code | **3.46** | 3.1 | 5.0 | 3.3 | 4.0 | 3.5 | 2.7 |
| 29 | Observable Framework | BI as code | **3.44** | 4.0 | 5.0 | 3.3 | 2.8 | 4.5 | 2.0 |
| 30 | Hex | Data science | **3.42** | 3.5 | 2.6 | 3.2 | 4.4 | 3.0 | 3.7 |
| 31 | Voila | Data science | **3.40** | 4.1 | 5.0 | 2.8 | 2.8 | 3.5 | 3.7 |
| 32 | Redash | Self-service | **3.33** | 4.5 | 3.4 | 2.8 | 2.2 | 3.0 | 4.7 |
| 33 | D3 | Build your own | **3.20** | 1.9 | 5.0 | 3.0 | 2.8 | 3.5 | 4.0 |
| 34 | Data Studio (today) | Self-service | **3.17** | 4.0 | 5.0 | 2.4 | 1.8 | 3.5 | 4.0 |
<!-- matrix_company:end -->

Prices are for licenses or the vendor's hosting plan. Servers and the staff time to run or build things are not
included, which flatters Panel, marimo, Grafana, Superset and the chart libraries here.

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
| Data Studio (today) | Data Studio (free). Pro adds no permission point under the rubric in the pages read. | $0 | yes | yes | yes | no |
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

## How firm is the ranking?

Weights are opinions, so the ranking was rerun with other weights ([sensitivity.csv](sensitivity.csv)). For this project, across 19 variants,
Dash came first in 10, dbt Charts in 5, Power BI in 2, Lightdash and Grafana in 1 each. The result depends on two opinions:

- If **maturity** counts double, dbt Charts drops out of the top five.
- If **governance** (git, dbt, CI, permissions) counts double, dbt Charts is first.

A harder test drew 5,000 random versions: each weight moved by up to half, and each judged score had a 50% chance of moving one point.

This project:

<!-- random_portfolio:start -->
| Tool | First | In the top five |
| --- | --- | --- |
| Plotly Dash | 26% | 77% |
| dbt Charts | 23% | 67% |
| Power BI | 14% | 56% |
| Panel | 6% | 44% |
| Streamlit | 7% | 43% |
| marimo | 3% | 33% |
| Grafana | 5% | 32% |
| Metabase | 5% | 30% |
| Apache Superset | 4% | 29% |
| Rill | 2% | 21% |
<!-- random_portfolio:end -->

A company:

<!-- random_company:start -->
| Tool | First | In the top five |
| --- | --- | --- |
| Lightdash | 29% | 78% |
| Panel | 18% | 69% |
| Rill | 16% | 67% |
| Power BI | 10% | 53% |
| Grafana | 8% | 43% |
| Metabase | 6% | 39% |
| marimo | 3% | 36% |
| dbt Charts | 4% | 30% |
| Apache Superset | 3% | 29% |
| Evidence | 1% | 13% |
<!-- random_company:end -->

## Method

1. **Rules first.** The [rubric](rubric.md) and [weights](weights.csv) were written before any tool was scored.
2. **BigQuery is pass or fail.** The other 15 criteria are 7 measured (a rule turns a fact into a score) and 8 judged (scored 1 to 5 against written anchors).
3. **Separate agents per tool.** One AI agent collected [facts](facts/) with sources. A different one gave the judged
   [scores](scores/), each with a reason, seeing only the rubric, that facts file and its screenshots ([briefs](agent-briefs.md)).
4. **Repository activity by script.** [measure_repos.py](measure_repos.py) read stars and commits from GitHub.
5. **One consistency pass.** Researchers sometimes counted the same thing differently. Each correction to a fact is listed with its reason in
   [adjustments.csv](adjustments.csv). No judged score was changed.
6. **Script does the math.** `python docs/dashboard-tools/build_matrix.py` rebuilds every table here.

## Limits

- **Nothing was installed for the scores.** They rest on documentation, source code and screenshots. Test before you commit to a tool.
- **Each judged score is one AI opinion.** The random test above shows how much that matters.
- **Unconfirmed facts count against a tool.** They are listed in [open_points.csv](open_points.csv). If all went the tools' way, the first three places for this
  project stay the same, and dbt Charts moves to first for a company, but only if it has row-level security, which no page mentions.
- **Default look is the weakest score.** Where no official screenshot could be downloaded, it is a neutral 3.
- **Judged scores are the same in both cases.** Interactivity and services to run were scored on the public edition.
- **Recruiter value is thin.** Only Power BI, Tableau and Looker appear in the job-posting count that was found (6,877 postings, May 2026).
- Prices and features change monthly. Facts files carry the date and the links.
