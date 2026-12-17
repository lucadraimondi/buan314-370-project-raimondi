# Part 6 exploration plan

Descriptive statement: Using a fixed La Jolla sky camera's daily photo archive, describe how sunset appearance varied across 953 days from April 2024 through December 2026: how often sunsets were colorful, plain, or overcast; how appearance changed by season; and what weather accompanied the best and worst sunsets.

King fills in **What I expect** before the exploration script is run. **What I found** stays blank until he interprets the tables.

| # | Sub-question | Variables involved | Summary or comparison | Chart form for Part 7 | What I expect | What I found |
|---:|---|---|---|---|---|---|
| 1 | What does the overall distribution of sunset quality look like? | `day_score_60_30_10` | Count, mean, median, quartiles, range, shares below 15, 15–39, 40–59, 60–74, and 75+ | Histogram with median and category bands | I think it will be a lot of high and a lot of low. I do not know how much middle there will be. |  |
| 2 | How often was a sunset plain, colorful, or exceptional under candidate cutoffs? | `day_score_60_30_10` | Counts and percentages at candidate thresholds 40, 50, 60, 70, and 75 | Threshold/base-rate bar chart | I expect many high and many low scores; I do not know how many will fall in the middle. |  |
| 3 | Which frame usually carried the sunset: sunset, +10, or +20 minutes? | `score_sunset`, `score_plus_10`, `score_plus_20`, `score_minus_5` | Median score by offset and share of days each offset was highest | Small-multiple distributions or slope chart | I think the +10 frame will win. |  |
| 4 | How did sunset quality change by season and month? | `day_score_60_30_10`, `season`, `month` | Count, median, mean, quartiles, and share scoring 60+ by season/month | Seasonal box/strip plot and month line | Spring best, then fall, then summer, then winter. |  |
| 5 | Did sunset quality trend or shift across the 2024–2026 period? | `date`, `year`, `day_score_60_30_10` | Monthly median and share scoring 60+, with counts; annual summaries flagged for partial years | Time-series line with rolling median | I do not think there is going to be a trend between 2024 and 2026. |  |
| 6 | What weather accompanied the best and worst sunsets? | Top and bottom score deciles; cloud layers, humidity, temperature, pressure change, wind, visibility, PM2.5, aerosol optical depth | Median and quartiles for each weather variable in bottom decile, middle, and top decile, with counts | Weather-profile comparison chart | Not too hot; a nice fresh temperature could be best. |  |
| 7 | How is sunset score related to total, low, mid, and high cloud cover separately? | `day_score_60_30_10`, `cloud_cover`, `cloud_cover_low`, `cloud_cover_mid`, `cloud_cover_high` | Median score within cloud-cover bins and correlations, with counts | Four scatterplots with smoothers or binned medians | Less cloud cover is better in general. |  |
| 8 | How are humidity, dew point, temperature, pressure change, and wind related to sunset score? | `day_score_60_30_10`, `relative_humidity_2m`, `dew_point_2m`, `temperature_2m`, `pressure_3h_change`, `wind_speed_10m` | Binned medians and correlations, with counts | Small-multiple scatterplots | I do not know how humidity, dew point, temperature, pressure change, and wind are going to play. |  |
| 9 | How are visibility and particulates related to sunset score? | `day_score_60_30_10`, `visibility_miles_san`, `pm2_5`, `pm10`, `aerosol_optical_depth`, `dust` | Median score by visibility band and particulate bins; correlations, with counts | Binned-median charts | Better visibility helps and lower particulates help. |  |
| 10 | Does the cloud-cover relationship hold within every season, or is it mainly seasonal confounding? | `day_score_60_30_10`, cloud layers, `season` | Cloud-score correlations and binned medians overall and within each season, with counts | Faceted scatterplots by season | Less cloud will help in every season, maybe less in summer. |  |
| 11 | Does temperature still track sunset score within seasons? | `day_score_60_30_10`, `temperature_2m`, `season`, `month` | Overall and within-season correlations; monthly temperature and score medians | Faceted scatterplot and monthly comparison | Temperature still matters within seasons. |  |
| 12 | Are score bands distributed differently across seasons? | Derived score band, `season` | Counts and row percentages for dull/muted/mild/good/vivid bands by season; flag groups under 30 | 100% stacked bars | Spring has the most high-scoring days. |  |
| 13 | Do missing frames, unusual scores, or extreme weather values move the main summaries? | `missing_minus_5`, frame scores, main weather drivers | Compare summaries with and without the two missing-−5 days; list extreme score/weather days and counts | Outlier table; no chart unless a pattern matters | Missing frames or extremes do not matter. |  |
| 14 | Which numeric variables move together, and which are most strongly related to sunset score? | All numeric processed variables; yes/no beautiful-sunset target after King chooses cutoff | Full correlation matrix, strongest absolute pairs, and target correlations; state rows used | Correlation heat map | Humidity, visibility, and cloud cover will correlate most strongly with score. |  |

## Guardrails

- Numbers only in the first exploration script; interpretation stays King's.
- Show the count behind every mean, median, and percentage.
- Flag groups with fewer than 30 rows.
- `_avg_pm30` variables may be compared descriptively, but they include post-sunset conditions and must not be described as pre-sunset predictors.
- Photo-derived score components are not weather predictors.
- The beautiful-sunset cutoff remains King's decision after inspecting candidate thresholds and frames near them.
