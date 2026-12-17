# Wrangling log

No cleaning or joining has been done yet.

| Step | Change | Reason | Rows before | Rows after | Script |
|---:|---|---|---:|---:|---|

## Visibility supplement

- Decision (King, 2026-12-16): use SAN visibility from the Iowa Environmental
  Mesonet ASOS/METAR archive.
- Rule: for each of the 959 weather-file dates, take the latest nonmissing SAN
  observation at or before local sunset.
- Retained fields: observation time, lag in minutes, visibility in statute
  miles, whether the report is capped at 10 miles, and present-weather codes.
- Script: `scripts/02_prepare_visibility.R`.
- Output: `data/processed/visibility_san_daily.csv`.
- The raw ERA5 `visibility` column remains untouched in `data/raw/weather.csv`
  and is not used as the analysis visibility measure.
