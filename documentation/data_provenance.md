# Data provenance

## Sunset photographs and scores

- Source: HPWREN Theatre District LLN west camera (`tdlln-w-mobo-c`), La Jolla.
- Coverage: April 23, 2024-December 7, 2026.
- Frames: four per day at -5, sunset, +10, and +20 minutes.
- Records: 3,810 photo records across 953 days; 26 of 3,836 expected frame slots missing and none fabricated.
- Access: HPWREN archive restored after Luca's request. Greg Hidley approved usage on December 7, 2026 and asked for acknowledgement and digital copies of resulting publications.
- License/permission note: archived HPWREN data older than 24 hours is CC BY-NC 4.0; project acknowledgement is required.
- Local archive: approximately 1.2 GB of JPEGs, intentionally not stored in Git.
- Derived file: `data/raw/photos.csv`.
- Scoring: locked December 9, 2026 formula documented in `data/raw/DATASET_README.md`.

## Weather and air quality

- Source: Open-Meteo archive using ERA5 reanalysis, plus its air-quality API.
- Location: latitude 32.85, longitude -117.27; timezone America/Los_Angeles.
- Coverage: 959 daily rows, April 23, 2024-December 7, 2026.
- Timing: sunset-time interpolated values and `_avg_pm30` evening averages from 30 minutes before to 30 minutes after sunset.
- Derived file: `data/raw/weather.csv`.
- Limitation: ERA5 is reconstructed after the fact, not an operational forecast issued before sunset.

## Reconstruction still to document

- Exact frame-extraction and OCR recovery scripts.
- Exact weather-pull script and query parameters.
- Sample frames or a re-pull plan sufficient for a stranger to audit the scorer without committing the full photo archive.
