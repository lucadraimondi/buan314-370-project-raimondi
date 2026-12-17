# Data audit

Structural audit completed December 16, 2026 before cleaning. No rows or columns were changed.

| Check | Result |
|---|---:|
| `photos.csv` rows | 3,810 |
| Days with photos | 953 |
| Days with all four frames | 951 |
| Days missing only the -5 frame | 2 |
| Duplicate photo IDs | 0 |
| Duplicate date/offset pairs | 0 |
| Null cells in `photos.csv` | 0 |
| `weather.csv` rows | 959 |
| `weather.csv` columns | 78 |
| Photo dates without a weather row | 0 |
| Weather-only full-outage days | 6 |
| Day-score first quartile | 2.38 |
| Day-score median | 54.82 |
| Day-score third quartile | 70.37 |

## Missing weather values

| Column | Missing rows |
|---|---:|
| `cape` and `cape_avg_pm30` | 959 each |
| `freezing_level_height` and `freezing_level_height_avg_pm30` | 959 each |
| `visibility` and `visibility_avg_pm30` | 959 each |
| `boundary_layer_height` and `boundary_layer_height_avg_pm30` | 68 each |
| `total_column_integrated_water_vapour` and `total_column_integrated_water_vapour_avg_pm30` | 68 each |

## Interpretation guardrails

- The day score is strongly bimodal; a single mean will not describe it well.
- Interim correlations from the 91-day screen are not final findings.
- `_avg_pm30` variables include post-sunset information and cannot be treated as known before sunset without an explicit limitation.
