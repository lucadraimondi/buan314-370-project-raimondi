# Wrangling log

| Step | Change | Reason | Rows before | Rows after | Script |
|---:|---|---|---:|---:|---|
| 1 | Validate raw photo and weather files without changing them | Confirm structure, coverage, duplicates, and missingness | 3,810 photo rows; 959 weather rows | unchanged | `scripts/01_validate_raw_data.R` |
| 2 | Prepare separate daily SAN visibility | ERA5 visibility is completely empty; SAN is complete and pre-sunset | 959 weather dates | 959 visibility days | `scripts/02_prepare_visibility.R` |
| 3 | Collapse photos to one row per photographed day | Analysis unit is one sunset/day; retain frame scores and missing-frame flag | 3,810 photo rows | 953 days | `scripts/03_clean_join.R` |
| 4 | Keep both days missing only the −5 frame | Day score uses sunset, +10, and +20, so outcome is intact | 953 days | 953 days | `scripts/03_clean_join.R` |
| 5 | Exclude six weather-only days from analysis | No photographed sunset outcome | 959 weather days | 953 analysis days | `scripts/03_clean_join.R` |
| 6 | Exclude six completely empty ERA5 columns | No information; visibility replaced by SAN ASOS | 78 weather columns | 72 before partial-variable exclusion | `scripts/03_clean_join.R` |
| 7 | Exclude boundary-layer height and total-column water vapour, plus `_avg_pm30` versions, from main file | First 68 days are missing as one consecutive block; deleting those days would remove 7.1% and distort seasonal coverage | 953 days | 953 main days | `scripts/03_clean_join.R` |
| 8 | Join photo days, weather, and SAN visibility by `date` | Create reproducible day-level analysis file; Luca runs the join himself | 953 photo days; 959 weather days; 959 visibility days | 953 analysis days | `scripts/03_clean_join.R` |
| 9 | Derive year, month, day of year, and meteorological season | Descriptive and seasonal analysis | 953 days | 953 days | `scripts/03_clean_join.R` |
| 10 | Create sensitivity file adding the four partly missing variables | Later check whether boundary-layer/water-vapour variables change conclusions without sacrificing main-sample coverage | 953 main days | 886 sensitivity days | `scripts/03_clean_join.R` |
| 11 | Derive Part 8 model variables: `beautiful` (1 if day score ≥ 70, else 0), `temperature_f` (°C × 9/5 + 32), and `sun_descent_deg` (sun elevation at sunset minus elevation at +20 minutes, merged from raw photos by date) | Luca chose the 70 cutoff (2026-12-16), Fahrenheit reporting, and sun-descent angle as seventh predictor (2026-12-17); all three are known before sunset or are the outcome coding | 953 analysis days | 953 model days; no rows excluded | `scripts/06_fit_models.R` |

## Timing rule

- Sunset-time weather variables are candidate predictors.
- `_avg_pm30` variables average sunset −30 to +30 minutes. Cloud cover and the other evening averages are retained for descriptive comparison, not treated as information available before sunset.
- ERA5 is reanalysis, not an operational pre-sunset forecast; this limitation belongs in the report.

## Visibility supplement

- Decision (Luca, 2026-12-16): use SAN visibility from the Iowa Environmental Mesonet ASOS/METAR archive.
- Rule: for each of the 959 weather-file dates, take the latest nonmissing SAN observation at or before local sunset.
- Retained fields: observation time, lag in minutes, visibility in statute miles, whether the report is capped at 10 miles, and present-weather codes.
- Script: `scripts/02_prepare_visibility.R`.
- Output: `data/processed/visibility_san_daily.csv`.
- The raw ERA5 `visibility` column remains untouched in `data/raw/weather.csv` and is not used as the analysis visibility measure.
