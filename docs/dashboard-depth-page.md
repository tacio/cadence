# Dashboard update for v2: longer history and a Depth page

About 30 minutes. Menu names are in Portuguese, as Data Studio shows them; everything a viewer sees stays in English.
The tables keep their v1 names in the `cadence` dataset, so nothing needs repointing.

> **SUM vs MAX.** Data Studio adds a metric up (SUM) by default. For a tile that should show one stored
> value (a MAU, a rate), click the metric's aggregation and pick **Máx.**; otherwise a range of several
> days or months adds them together. The only SUM below is on purpose (bot share, where the rows are parts of a whole).

## 1. Refresh the existing data sources
1. **Recurso → Gerenciar fontes de dados adicionadas.**
2. On the `mart_kpi_daily` source click **Editar**, then **Atualizar campos** (bottom left). It picks up `contributor_dau` and `contributor_mau`. Click **Concluído**.
3. Do the same on `mart_kpi_monthly` and `mart_cohort_retention` (their definitions changed, not their columns).

## 2. Add the two new tables
1. **Recurso → Gerenciar fontes de dados adicionadas → Adicionar uma fonte de dados → BigQuery**.
2. Pick `gh-cadence-517102 → cadence → mart_l28_histogram`, click **Adicionar**.
3. Repeat for `mart_bot_share_monthly`.
4. In each new source, set **Atualização dos dados** to **12 horas**, keep **Credenciais da fonte de dados** on **Proprietário**, and on `mart_bot_share_monthly` set `share_of_events` and `share_of_accounts` to **Numérico → Porcentagem**. On `mart_l28_histogram` set `share_of_mau` to **Porcentagem**.

## 3. Page 1 (Growth): widen the dates to Dec 2025
| Chart | Change |
| --- | --- |
| DAU / WAU / MAU line | **Período padrão → Personalizado: 1 dez 2025 to 30 jun 2026** |
| KPI tiles | Keep June vs May. Check each metric's aggregation is **Máx.** (see the note above) |
| Lifecycle bars, retention | If they use a fixed **Período padrão**, set it to **1 dez 2025 to 30 jun 2026**; on **Automático** they already show every month |

Page title:
`GitHub users, Dec 2025 to Jun 2026: MAU peaked in April, and churn has outpaced arrivals since May`

If the lifecycle chart has a subtitle about "new", replace it with:
`New = first public event ever (GH Archive since 2011). Resurrected = seen before, inactive last month.`

## 3b. Page 2 (Retention): seven cohorts instead of three
v2 changed what a cohort is: every account whose **first public event ever** falls in that month (looked up in
GH Archive since 2011), not the first month it showed up in our window. Cohorts now run from December 2025 to
June 2026, so December can be followed for 6 months. The page still shows only April to June because its
charts have a fixed date range.

### Heatmap (Tabela dinâmica) and the line per cohort (Gráfico de linhas)
Select each chart and change only these:
| Campo | Value |
| --- | --- |
| Período padrão | **Personalizado: 1 dez 2025 to 30 jun 2026** (filters on `cohort_month`) |
| Métrica `retention_rate` | aggregation **Máx.** (one stored rate per cell; SUM is only right by luck) |
| Line chart, Dimensão detalhada | `cohort_month`, and in **Estilo** raise **Número de séries** to **7** |

Rename the headers while you are there: click the pencil next to each field and type
`Months since first activity` for `months_since_first`, `Retention` for `retention_rate`, `Cohort` for `cohort_month`.

Check: the heatmap should be a triangle, 7 rows by 7 columns (0 to 6). Spot values:
| Cohort | Month 1 | Month 3 | Month 6 |
| --- | --- | --- | --- |
| Dec 2025 | 20.8% | 12.2% | 8.7% |
| Feb 2026 | 26.6% | 13.8% | - |
| Apr 2026 | 25.5% | - | - |

### KPI tiles (Visão geral)
The three existing tiles already show v2 numbers (25%, 16%, 1.29M); just set each metric's aggregation to **Máx.**
Add a fourth tile, copy of the first:
| Campo | Value |
| --- | --- |
| Métrica | `retention_rate`, **Máx.** |
| Filtro | **Adicionar um filtro → Incluir** `months_since_first` **Igual a** `6` |
| Período padrão | **Personalizado: 1 dez 2025 to 31 dez 2025** |
| Label | `Month-6 retention (Dec cohort)` |

Check: 8.7%. The cohort-size tile reads "1,29 mi" because Data Studio formats numbers in the viewer's language; English-language viewers see 1.29M.

### Text
Title (keep): `Retention: Only 1 in 5 brand-new GitHub users is back the next month; by month 3, about 1 in 8`
Replace the source line with:
`Source: GH Archive public events. Bots removed: [bot] logins, a known-bots list, bot-like logins, and accounts with more than 500 events in a day.`
Keep the footnote; add one sentence to it:
`Cohorts Dec 2025 to Jun 2026. Later cohorts have fewer months to show.`

## 4. Page 3, Depth
**Página → Nova página**, rename it `Depth` (**Página → Gerenciar páginas**, three dots → **Renomear**).

### 4a. Title
`Most monthly users show up once: 48% of June's MAU were active on 1 of 28 days`
Small text under it:
`L28 = active days in the 28 days ending that day. Bots removed: [bot] logins, a known-bots list, bot-like logins, and accounts with more than 500 events in a day.`

### 4b. L28 histogram (Gráfico de colunas)
**Adicionar um gráfico → Coluna** (the first column chart).
| Campo | Value |
| --- | --- |
| Fonte de dados | `mart_l28_histogram` |
| Dimensão do período | `metric_date` |
| Dimensão | `l28_days` |
| Métrica | `users` (SUM is fine: one day is selected) |
| Classificar | `l28_days`, **Crescente** |
| Período padrão | **Personalizado: 30 jun 2026 to 30 jun 2026** |
| Estilo → Barras | **28** (the default 10 folds the rest into "Outros"); turn off **Agrupar outros** |

Check: 28 bars, 1 to 28 left to right, about 2.7M at 1 falling to a few thousand at 25 to 28.

Title above the chart: `L28 on Jun 30, 2026: a long tail of one-day users, a small daily core`
Optional: **Adicionar um controle → Lista suspensa** with control field `metric_date` and, under **Filtro**, `is_month_end` equals `true`, so viewers can pick any month-end. Set **Seleção única** on.

### 4c. Contributor MAU vs MAU (Série temporal)
| Campo | Value |
| --- | --- |
| Fonte de dados | `mart_kpi_daily` |
| Dimensão | `metric_date` |
| Métricas | `mau`, `contributor_mau` (rename them `MAU` and `Contributor MAU`) |
| Período padrão | **Personalizado: 1 dez 2025 to 30 jun 2026** |
| Estilo → Dados ausentes | **Quebras de linha** |

Title: `Contributors went from 85% to 95% of MAU as stars and forks faded from the archive`

### 4d. Bot share (Colunas 100% empilhadas)
**Adicionar um gráfico → Gráfico de colunas 100% empilhadas.**
| Campo | Value |
| --- | --- |
| Fonte de dados | `mart_bot_share_monthly` |
| Dimensão do período | `month` |
| Dimensão | `month` |
| Dimensão detalhada | `account_type` |
| Métrica | `events` (SUM) |
| Período padrão | **Automático** |

Title: `42% of public events come from fewer than 0.5% of accounts, flagged as bots`

### 4e. One KPI tile: bot share in June (Visão geral)
| Campo | Value |
| --- | --- |
| Fonte de dados | `mart_bot_share_monthly` |
| Dimensão do período | `month` |
| Métrica | `share_of_events`, aggregation **Soma** (the bot rows add up to the total share) |
| Filtro | **Adicionar um filtro → Incluir** `is_likely_bot` **Igual a** `true` |
| Período padrão | **Personalizado: 1 jun 2026 to 30 jun 2026** |
| Período de comparação | **Personalizado: 1 dez 2025 to 31 dez 2025** |

Label: `Events from bots`. Check: it should read about 42%.

## 5. Share and screenshot
**Visualizar**, check the three pages, then take a new `docs/dashboard.png` of the Growth page if it changed.
