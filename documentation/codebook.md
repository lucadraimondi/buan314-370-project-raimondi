# Codebook

One row per variable. Definitions will be completed and checked against the data in Part 5.

| Variable | File | Type | Units | Definition | Source | Missing | Notes |
|---|---|---|---|---|---|---:|---|
| `date` | photos/weather | date | YYYY-MM-DD | Local calendar date of the sunset | HPWREN/Open-Meteo | 0 | Join key |
| `day_score_60_30_10` | photos | numeric | 0-100 | Rank-weighted 60/30/10 score from sunset, +10, and +20 minute frames | Photo scorer | 0 | Repeated on each photo row for the day |
