# Codebook

Main processed file: `data/processed/analysis_daily.csv` (953 photographed days).
Sensitivity file: `data/processed/analysis_daily_sensitivity.csv` (886 days; adds the four partly missing boundary-layer/water-vapour variables).

Sunset-time weather variables are candidate predictors. Variables ending in `_avg_pm30` average sunset −30 to +30 minutes and are retained for descriptive comparison only, because part of that window occurs after sunset. Photo scores are outcomes/descriptive variables, never weather predictors.

| Variable | File | Type | Units | Definition | Source | Missing in main file | Notes |
|---|---|---|---|---|---|---:|---|
| `date` | analysis_daily | date | YYYY-MM-DD | Local calendar date of sunset | HPWREN/Open-Meteo | 0 | Join key |
| `year` | analysis_daily | integer | year | Calendar year derived from date | Derived in R | 0 | Descriptive/time control |
| `month` | analysis_daily | integer | 1-12 | Calendar month derived from date | Derived in R | 0 | Descriptive/seasonality |
| `day_of_year` | analysis_daily | integer | 1-366 | Day of year derived from date | Derived in R | 0 | Seasonality |
| `season` | analysis_daily | string | category | Meteorological season derived from month | Derived in R | 0 | Winter Dec-Feb; Spring Mar-May; Summer Jun-Aug; Fall Sep-Nov |
| `sunset_time_local` | analysis_daily | string | HH:MM:SS local | Computed local sunset time | NOAA solar algorithm | 0 | America/Los_Angeles |
| `day_score_60_30_10` | analysis_daily | numeric | 0-100 | Rank-weighted 60/30/10 score from sunset, +10, and +20 minute frames | HPWREN photo scorer | 0 | Primary outcome |
| `score_minus_5` | analysis_daily | numeric | 0-100 | Photo beauty score five minutes before sunset | HPWREN photo scorer | 2 | Descriptive only; not a weather predictor |
| `score_sunset` | analysis_daily | numeric | 0-100 | Photo beauty score at sunset | HPWREN photo scorer | 0 | Descriptive only; component of outcome |
| `score_plus_10` | analysis_daily | numeric | 0-100 | Photo beauty score ten minutes after sunset | HPWREN photo scorer | 0 | Descriptive only; component of outcome |
| `score_plus_20` | analysis_daily | numeric | 0-100 | Photo beauty score twenty minutes after sunset | HPWREN photo scorer | 0 | Descriptive only; component of outcome |
| `frames_present` | analysis_daily | integer | count | Number of photographed frames available that day | HPWREN photos.csv | 0 | 951 days have 4; 2 days have 3 |
| `missing_minus_5` | analysis_daily | logical | TRUE/FALSE | Whether the -5 minute frame is missing | Derived in R | 0 | Outcome remains intact |
| `temperature_2m` | analysis_daily | numeric | °C | Air temperature two metres above ground at sunset | Open-Meteo ERA5/air quality | 0 | Candidate predictor; ERA5 reanalysis, not an operational forecast |
| `relative_humidity_2m` | analysis_daily | numeric | % | Relative humidity two metres above ground at sunset | Open-Meteo ERA5/air quality | 0 | Candidate predictor; ERA5 reanalysis, not an operational forecast |
| `dew_point_2m` | analysis_daily | numeric | °C | Dew point two metres above ground at sunset | Open-Meteo ERA5/air quality | 0 | Candidate predictor; ERA5 reanalysis, not an operational forecast |
| `apparent_temperature` | analysis_daily | numeric | °C | Apparent/feels-like temperature at sunset | Open-Meteo ERA5/air quality | 0 | Candidate predictor; ERA5 reanalysis, not an operational forecast |
| `precipitation` | analysis_daily | numeric | mm | Precipitation amount at sunset | Open-Meteo ERA5/air quality | 0 | Candidate predictor; ERA5 reanalysis, not an operational forecast |
| `rain` | analysis_daily | numeric | mm | Rain amount at sunset | Open-Meteo ERA5/air quality | 0 | Candidate predictor; ERA5 reanalysis, not an operational forecast |
| `snowfall` | analysis_daily | numeric | cm | Snowfall amount at sunset | Open-Meteo ERA5/air quality | 0 | Candidate predictor; ERA5 reanalysis, not an operational forecast |
| `weather_code` | analysis_daily | numeric | WMO code | Categorical weather condition code at sunset | Open-Meteo ERA5/air quality | 0 | Candidate predictor; ERA5 reanalysis, not an operational forecast |
| `pressure_msl` | analysis_daily | numeric | hPa | Mean sea-level pressure at sunset | Open-Meteo ERA5/air quality | 0 | Candidate predictor; ERA5 reanalysis, not an operational forecast |
| `surface_pressure` | analysis_daily | numeric | hPa | Surface pressure at sunset | Open-Meteo ERA5/air quality | 0 | Candidate predictor; ERA5 reanalysis, not an operational forecast |
| `cloud_cover` | analysis_daily | numeric | % | Total cloud cover at sunset | Open-Meteo ERA5/air quality | 0 | Candidate predictor; ERA5 reanalysis, not an operational forecast |
| `cloud_cover_low` | analysis_daily | numeric | % | Low-level cloud cover at sunset | Open-Meteo ERA5/air quality | 0 | Candidate predictor; ERA5 reanalysis, not an operational forecast |
| `cloud_cover_mid` | analysis_daily | numeric | % | Mid-level cloud cover at sunset | Open-Meteo ERA5/air quality | 0 | Candidate predictor; ERA5 reanalysis, not an operational forecast |
| `cloud_cover_high` | analysis_daily | numeric | % | High-level cloud cover at sunset | Open-Meteo ERA5/air quality | 0 | Candidate predictor; ERA5 reanalysis, not an operational forecast |
| `et0_fao_evapotranspiration` | analysis_daily | numeric | mm | FAO reference evapotranspiration at sunset | Open-Meteo ERA5/air quality | 0 | Candidate predictor; ERA5 reanalysis, not an operational forecast |
| `vapour_pressure_deficit` | analysis_daily | numeric | kPa | Vapour pressure deficit at sunset | Open-Meteo ERA5/air quality | 0 | Candidate predictor; ERA5 reanalysis, not an operational forecast |
| `wind_speed_10m` | analysis_daily | numeric | km/h | Wind speed ten metres above ground at sunset | Open-Meteo ERA5/air quality | 0 | Candidate predictor; ERA5 reanalysis, not an operational forecast |
| `wind_speed_100m` | analysis_daily | numeric | km/h | Wind speed 100 metres above ground at sunset | Open-Meteo ERA5/air quality | 0 | Candidate predictor; ERA5 reanalysis, not an operational forecast |
| `wind_direction_10m` | analysis_daily | numeric | degrees | Wind direction ten metres above ground at sunset | Open-Meteo ERA5/air quality | 0 | Candidate predictor; ERA5 reanalysis, not an operational forecast |
| `wind_direction_100m` | analysis_daily | numeric | degrees | Wind direction 100 metres above ground at sunset | Open-Meteo ERA5/air quality | 0 | Candidate predictor; ERA5 reanalysis, not an operational forecast |
| `wind_gusts_10m` | analysis_daily | numeric | km/h | Wind gust speed ten metres above ground at sunset | Open-Meteo ERA5/air quality | 0 | Candidate predictor; ERA5 reanalysis, not an operational forecast |
| `soil_temperature_0_to_7cm` | analysis_daily | numeric | °C | Soil temperature from surface to 7 cm at sunset | Open-Meteo ERA5/air quality | 0 | Candidate predictor; ERA5 reanalysis, not an operational forecast |
| `soil_moisture_0_to_7cm` | analysis_daily | numeric | m³/m³ | Soil moisture from surface to 7 cm at sunset | Open-Meteo ERA5/air quality | 0 | Candidate predictor; ERA5 reanalysis, not an operational forecast |
| `shortwave_radiation` | analysis_daily | numeric | W/m² | Shortwave solar radiation at sunset | Open-Meteo ERA5/air quality | 0 | Candidate predictor; ERA5 reanalysis, not an operational forecast |
| `direct_radiation` | analysis_daily | numeric | W/m² | Direct solar radiation at sunset | Open-Meteo ERA5/air quality | 0 | Candidate predictor; ERA5 reanalysis, not an operational forecast |
| `diffuse_radiation` | analysis_daily | numeric | W/m² | Diffuse solar radiation at sunset | Open-Meteo ERA5/air quality | 0 | Candidate predictor; ERA5 reanalysis, not an operational forecast |
| `direct_normal_irradiance` | analysis_daily | numeric | W/m² | Direct normal irradiance at sunset | Open-Meteo ERA5/air quality | 0 | Candidate predictor; ERA5 reanalysis, not an operational forecast |
| `terrestrial_radiation` | analysis_daily | numeric | W/m² | Terrestrial radiation at sunset | Open-Meteo ERA5/air quality | 0 | Candidate predictor; ERA5 reanalysis, not an operational forecast |
| `sunshine_duration` | analysis_daily | numeric | seconds | Sunshine duration in the source interval at sunset | Open-Meteo ERA5/air quality | 0 | Candidate predictor; ERA5 reanalysis, not an operational forecast |
| `pressure_3h_change` | analysis_daily | numeric | hPa | Pressure change over three hours before sunset at sunset | Open-Meteo ERA5/air quality | 0 | Candidate predictor; ERA5 reanalysis, not an operational forecast |
| `temperature_3h_change` | analysis_daily | numeric | °C | Temperature change over three hours before sunset at sunset | Open-Meteo ERA5/air quality | 0 | Candidate predictor; ERA5 reanalysis, not an operational forecast |
| `pm2_5` | analysis_daily | numeric | µg/m³ | Fine particulate matter concentration at sunset | Open-Meteo ERA5/air quality | 0 | Candidate predictor; ERA5 reanalysis, not an operational forecast |
| `pm10` | analysis_daily | numeric | µg/m³ | Coarse particulate matter concentration at sunset | Open-Meteo ERA5/air quality | 0 | Candidate predictor; ERA5 reanalysis, not an operational forecast |
| `aerosol_optical_depth` | analysis_daily | numeric | unitless | Aerosol optical depth at sunset | Open-Meteo ERA5/air quality | 0 | Candidate predictor; ERA5 reanalysis, not an operational forecast |
| `dust` | analysis_daily | numeric | µg/m³ | Dust concentration at sunset | Open-Meteo ERA5/air quality | 0 | Candidate predictor; ERA5 reanalysis, not an operational forecast |
| `ozone` | analysis_daily | numeric | µg/m³ | Ozone concentration at sunset | Open-Meteo ERA5/air quality | 0 | Candidate predictor; ERA5 reanalysis, not an operational forecast |
| `nitrogen_dioxide` | analysis_daily | numeric | µg/m³ | Nitrogen dioxide concentration at sunset | Open-Meteo ERA5/air quality | 0 | Candidate predictor; ERA5 reanalysis, not an operational forecast |
| `temperature_2m_avg_pm30` | analysis_daily | numeric | °C | Air temperature two metres above ground, averaged from 30 minutes before to 30 minutes after sunset | Open-Meteo ERA5/air quality | 0 | Descriptive only; includes post-sunset conditions |
| `relative_humidity_2m_avg_pm30` | analysis_daily | numeric | % | Relative humidity two metres above ground, averaged from 30 minutes before to 30 minutes after sunset | Open-Meteo ERA5/air quality | 0 | Descriptive only; includes post-sunset conditions |
| `dew_point_2m_avg_pm30` | analysis_daily | numeric | °C | Dew point two metres above ground, averaged from 30 minutes before to 30 minutes after sunset | Open-Meteo ERA5/air quality | 0 | Descriptive only; includes post-sunset conditions |
| `apparent_temperature_avg_pm30` | analysis_daily | numeric | °C | Apparent/feels-like temperature, averaged from 30 minutes before to 30 minutes after sunset | Open-Meteo ERA5/air quality | 0 | Descriptive only; includes post-sunset conditions |
| `precipitation_avg_pm30` | analysis_daily | numeric | mm | Precipitation amount, averaged from 30 minutes before to 30 minutes after sunset | Open-Meteo ERA5/air quality | 0 | Descriptive only; includes post-sunset conditions |
| `rain_avg_pm30` | analysis_daily | numeric | mm | Rain amount, averaged from 30 minutes before to 30 minutes after sunset | Open-Meteo ERA5/air quality | 0 | Descriptive only; includes post-sunset conditions |
| `snowfall_avg_pm30` | analysis_daily | numeric | cm | Snowfall amount, averaged from 30 minutes before to 30 minutes after sunset | Open-Meteo ERA5/air quality | 0 | Descriptive only; includes post-sunset conditions |
| `weather_code_avg_pm30` | analysis_daily | numeric | WMO code | Categorical weather condition code, averaged from 30 minutes before to 30 minutes after sunset | Open-Meteo ERA5/air quality | 0 | Descriptive only; includes post-sunset conditions |
| `pressure_msl_avg_pm30` | analysis_daily | numeric | hPa | Mean sea-level pressure, averaged from 30 minutes before to 30 minutes after sunset | Open-Meteo ERA5/air quality | 0 | Descriptive only; includes post-sunset conditions |
| `surface_pressure_avg_pm30` | analysis_daily | numeric | hPa | Surface pressure, averaged from 30 minutes before to 30 minutes after sunset | Open-Meteo ERA5/air quality | 0 | Descriptive only; includes post-sunset conditions |
| `cloud_cover_avg_pm30` | analysis_daily | numeric | % | Total cloud cover, averaged from 30 minutes before to 30 minutes after sunset | Open-Meteo ERA5/air quality | 0 | Descriptive only; includes post-sunset conditions |
| `cloud_cover_low_avg_pm30` | analysis_daily | numeric | % | Low-level cloud cover, averaged from 30 minutes before to 30 minutes after sunset | Open-Meteo ERA5/air quality | 0 | Descriptive only; includes post-sunset conditions |
| `cloud_cover_mid_avg_pm30` | analysis_daily | numeric | % | Mid-level cloud cover, averaged from 30 minutes before to 30 minutes after sunset | Open-Meteo ERA5/air quality | 0 | Descriptive only; includes post-sunset conditions |
| `cloud_cover_high_avg_pm30` | analysis_daily | numeric | % | High-level cloud cover, averaged from 30 minutes before to 30 minutes after sunset | Open-Meteo ERA5/air quality | 0 | Descriptive only; includes post-sunset conditions |
| `et0_fao_evapotranspiration_avg_pm30` | analysis_daily | numeric | mm | FAO reference evapotranspiration, averaged from 30 minutes before to 30 minutes after sunset | Open-Meteo ERA5/air quality | 0 | Descriptive only; includes post-sunset conditions |
| `vapour_pressure_deficit_avg_pm30` | analysis_daily | numeric | kPa | Vapour pressure deficit, averaged from 30 minutes before to 30 minutes after sunset | Open-Meteo ERA5/air quality | 0 | Descriptive only; includes post-sunset conditions |
| `wind_speed_10m_avg_pm30` | analysis_daily | numeric | km/h | Wind speed ten metres above ground, averaged from 30 minutes before to 30 minutes after sunset | Open-Meteo ERA5/air quality | 0 | Descriptive only; includes post-sunset conditions |
| `wind_speed_100m_avg_pm30` | analysis_daily | numeric | km/h | Wind speed 100 metres above ground, averaged from 30 minutes before to 30 minutes after sunset | Open-Meteo ERA5/air quality | 0 | Descriptive only; includes post-sunset conditions |
| `wind_direction_10m_avg_pm30` | analysis_daily | numeric | degrees | Wind direction ten metres above ground, averaged from 30 minutes before to 30 minutes after sunset | Open-Meteo ERA5/air quality | 0 | Descriptive only; includes post-sunset conditions |
| `wind_direction_100m_avg_pm30` | analysis_daily | numeric | degrees | Wind direction 100 metres above ground, averaged from 30 minutes before to 30 minutes after sunset | Open-Meteo ERA5/air quality | 0 | Descriptive only; includes post-sunset conditions |
| `wind_gusts_10m_avg_pm30` | analysis_daily | numeric | km/h | Wind gust speed ten metres above ground, averaged from 30 minutes before to 30 minutes after sunset | Open-Meteo ERA5/air quality | 0 | Descriptive only; includes post-sunset conditions |
| `soil_temperature_0_to_7cm_avg_pm30` | analysis_daily | numeric | °C | Soil temperature from surface to 7 cm, averaged from 30 minutes before to 30 minutes after sunset | Open-Meteo ERA5/air quality | 0 | Descriptive only; includes post-sunset conditions |
| `soil_moisture_0_to_7cm_avg_pm30` | analysis_daily | numeric | m³/m³ | Soil moisture from surface to 7 cm, averaged from 30 minutes before to 30 minutes after sunset | Open-Meteo ERA5/air quality | 0 | Descriptive only; includes post-sunset conditions |
| `shortwave_radiation_avg_pm30` | analysis_daily | numeric | W/m² | Shortwave solar radiation, averaged from 30 minutes before to 30 minutes after sunset | Open-Meteo ERA5/air quality | 0 | Descriptive only; includes post-sunset conditions |
| `direct_radiation_avg_pm30` | analysis_daily | numeric | W/m² | Direct solar radiation, averaged from 30 minutes before to 30 minutes after sunset | Open-Meteo ERA5/air quality | 0 | Descriptive only; includes post-sunset conditions |
| `diffuse_radiation_avg_pm30` | analysis_daily | numeric | W/m² | Diffuse solar radiation, averaged from 30 minutes before to 30 minutes after sunset | Open-Meteo ERA5/air quality | 0 | Descriptive only; includes post-sunset conditions |
| `direct_normal_irradiance_avg_pm30` | analysis_daily | numeric | W/m² | Direct normal irradiance, averaged from 30 minutes before to 30 minutes after sunset | Open-Meteo ERA5/air quality | 0 | Descriptive only; includes post-sunset conditions |
| `terrestrial_radiation_avg_pm30` | analysis_daily | numeric | W/m² | Terrestrial radiation, averaged from 30 minutes before to 30 minutes after sunset | Open-Meteo ERA5/air quality | 0 | Descriptive only; includes post-sunset conditions |
| `sunshine_duration_avg_pm30` | analysis_daily | numeric | seconds | Sunshine duration in the source interval, averaged from 30 minutes before to 30 minutes after sunset | Open-Meteo ERA5/air quality | 0 | Descriptive only; includes post-sunset conditions |
| `visibility_station` | analysis_daily | string | station code | Airport station used for visibility | Iowa Environmental Mesonet ASOS | 0 | SAN for every row |
| `visibility_observed_at` | analysis_daily | datetime | local timestamp | Time of latest SAN observation at or before sunset | Iowa Environmental Mesonet ASOS | 0 | Quality assurance |
| `visibility_lag_minutes` | analysis_daily | numeric | minutes | Minutes from SAN observation to sunset | Derived in R | 0 | Maximum 60 minutes |
| `visibility_miles_san` | analysis_daily | numeric | statute miles | Prevailing visibility at SAN | Iowa Environmental Mesonet ASOS | 0 | Capped at 10; 10 means 10 or more |
| `visibility_capped_at_10` | analysis_daily | logical | TRUE/FALSE | Whether SAN visibility is reported at the 10-mile cap | Derived in R | 0 | Interpret 10 as at least 10 |
| `present_weather_codes_san` | analysis_daily | string | METAR codes | Present-weather codes in selected SAN report | Iowa Environmental Mesonet ASOS | 906 blank | Descriptive/quality assurance |
| `boundary_layer_height` | analysis_daily_sensitivity | numeric | m | Depth of the atmospheric boundary layer at sunset | Open-Meteo ERA5 | not in main file | Sensitivity file only; first 68 photographed-period days missing in raw weather |
| `total_column_integrated_water_vapour` | analysis_daily_sensitivity | numeric | kg/m² | Total water vapour in the atmospheric column at sunset | Open-Meteo ERA5 | not in main file | Sensitivity file only; first 68 photographed-period days missing in raw weather |
| `boundary_layer_height_avg_pm30` | analysis_daily_sensitivity | numeric | m | Depth of the atmospheric boundary layer, averaged from 30 minutes before to 30 minutes after sunset | Open-Meteo ERA5 | not in main file | Sensitivity file only; first 68 photographed-period days missing in raw weather; descriptive only |
| `total_column_integrated_water_vapour_avg_pm30` | analysis_daily_sensitivity | numeric | kg/m² | Total water vapour in the atmospheric column, averaged from 30 minutes before to 30 minutes after sunset | Open-Meteo ERA5 | not in main file | Sensitivity file only; first 68 photographed-period days missing in raw weather; descriptive only |

## Derived in the Part 8 model script

These variables are created in `scripts/06_fit_models.R` from the processed analysis file and raw photo file; they are not columns in `analysis_daily.csv`.

| Variable | File | Type | Units | Definition | Source | Missing | Notes |
|---|---|---|---|---|---|---:|---|
| `beautiful` | model data (script 06) | integer | 1/0 | 1 if `day_score_60_30_10` is 70 or higher, otherwise 0 | Derived in R from day score; cutoff chosen by King, 2026-12-16 | 0 | Yes/no outcome for the linear probability model; 254 of 953 days coded 1 |
| `temperature_f` | model data (script 06) | numeric | °F | `temperature_2m` converted from Celsius: °F = °C × 9/5 + 32 | Derived in R from Open-Meteo ERA5 temperature | 0 | Part 8 predictor; same information as `temperature_2m`, reported in Fahrenheit |
| `sun_descent_deg` | model data (script 06) | numeric | degrees | Drop in sun elevation from sunset to 20 minutes after sunset: `sun_elevation_deg` at offset 0 minus `sun_elevation_deg` at offset +20 | Derived in R from `data/raw/photos.csv` solar positions | 0 | Part 8 predictor chosen by King, 2026-12-17; known in advance from date and location; observed range about 3.62 to 4.21 degrees |

## Excluded from processed analysis files

- `cape`, `cape_avg_pm30`: completely empty in the ERA5 feed.
- `freezing_level_height`, `freezing_level_height_avg_pm30`: completely empty in the ERA5 feed.
- `visibility`, `visibility_avg_pm30`: completely empty in the ERA5 feed; replaced by SAN ASOS visibility.
- The six weather-only days with no photographed sunset are excluded from the 953-day analysis sample.
