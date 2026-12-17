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

## Visibility supplement

King approved finding visibility from another source on 2026-12-16 because
Open-Meteo ERA5 returned null visibility for all 959 days.

- Source: Iowa Environmental Mesonet ASOS/METAR archive
  (`https://mesonet.agron.iastate.edu/cgi-bin/request/asos.py`).
- Raw file: `data/raw/asos_visibility.csv`.
- Stations pulled for comparison: SAN (San Diego International), MYF
  (Montgomery-Gibbs Executive), and NKX (MCAS Miramar).
- Fields: station, valid local time, longitude, latitude, elevation,
  visibility (`vsby`, statute miles), and present-weather codes (`wxcodes`).
- Request window: 2024-04-23 00:00 UTC through 2026-12-08 08:00 UTC;
  returned times are America/Los_Angeles. Routine and special reports were
  requested.
- Comparison against each day's sunset time:
  - SAN: 9.4 miles from the camera coordinates, elevation 9 m; a nonmissing
    prior observation for all 959 days, maximum lag 60.0 minutes.
  - MYF: 7.9 miles away, elevation 124 m; all 959 days had a prior value,
    but one station gap made the 2025-09-03 value 1,638 minutes old.
  - NKX: 7.8 miles away, elevation 128 m; only 935 days had a usable prior
    value in the initial match.
- Recommendation pending King's approval: use SAN, taking the latest
  nonmissing observation at or before sunset and retaining its lag in minutes.
  METAR visibility is capped at 10 statute miles in these reports, so 10 means
  at least 10 miles rather than an exact measurement.
