# Proposal

> Status: final proposal, assembled from Luca's Dec 5, 2026 draft and updated for the completed HPWREN dataset and finished analysis.

## Decision-maker

The product team behind a consumer sunset-forecast product for beach-area users. Each afternoon, the team decides whether to alert users that tonight's sunset is worth going out for and how to describe what kind of sunset to expect. Secondary users include boat tours, beachfront restaurants, and photographers deciding which evenings to promote, staff, or discount.

## Descriptive problem statement

Using a fixed La Jolla sky camera's daily photo archive, describe how sunset appearance varied across 953 days from April 2024 through December 2026: how often sunsets were colorful, plain, or overcast; how appearance changed by season; and what weather accompanied the best and worst sunsets.

- Outcome: daily sunset score and appearance category derived from photographs.
- Unit of observation: one day.
- Value: a factual base rate for how many evenings are worth promoting.

## Predictive problem statement

Using weather and air-quality information available before sunset, predict tonight's sunset appearance for the forecast product.

- Regression target: `day_score_60_30_10`, the rank-weighted score from frames at sunset, +10 minutes, and +20 minutes.
- Classification target: a yes/no "beautiful sunset" flag. The cutoff is 70, Luca's documented decision after inspecting frames near candidate thresholds.
- Prediction moment: before sunset, when the product would send or withhold an alert.
- Models: ordinary linear regression and a linear probability model only.

## Prescriptive problem statement

Propose an afternoon alert and promotion policy that chooses a predicted-score or predicted-probability threshold by weighing false alarms against missed spectacular sunsets, subject to not alerting so often that users ignore the product. Extend the proposal to a weekly planning view for businesses deciding which evenings to promote or staff.

This version remains a proposal; it is not implemented as an optimization model.

## Data viability

| Criterion | Evidence | Status |
|---|---|---|
| Size | 953 days with scored photos; 3,810 photo records | Pass |
| Outcome | Photo-derived daily score and categories | Pass |
| Predictors | 78 weather/air-quality columns, including cloud layers, humidity, pressure, wind, and particulates | Pass |
| Independence | Outcome from photographs; predictors from weather/reanalysis, not commercial sunset scores | Pass |
| Correlation screen | Interim 91-day screen: cloud cover r ≈ -0.611 and all 10 checked weather variables cleared \|r\| ≥ 0.2 | Pass, interim |
| Documentation | Dataset README, HPWREN permission, ERA5/Open-Meteo source notes | Pass |
| Known limitations | ERA5 is reanalysis rather than an operational forecast; evening averages include post-sunset minutes; pastel-band sunsets can be underrated | Concern, disclose |

## Decisions made

- "Beautiful sunset" cutoff: day score of 70 or higher, chosen by Luca after inspecting frames near candidate thresholds (70-80 good, 80-90 excellent, 90-100 incredible, 60-70 okay, below 60 nothing to notice).
- Predictors: sunset-time weather and air quality only; evening averages that include post-sunset minutes are descriptive only, never predictors.
- Final predictor list, chosen before fitting: low cloud, high cloud, relative humidity, temperature in Fahrenheit, aerosol optical depth, season, and sun-descent angle.
- Alert threshold: 0.40 predicted probability, framed as "worth a look," chosen by Luca after reviewing false alarms.
