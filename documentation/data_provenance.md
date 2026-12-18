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

## Photo archive: why it is not in Git, and how to re-pull it

The full frame archive is about 1.2 GB of JPEGs (3,810 frames at
3072x2048), too large for this repository. Everything the analysis uses
from the photos is already in `data/raw/photos.csv` (per-frame scores and
image-derived features), so the master script regenerates every number and
figure without the JPEGs. To audit the scorer itself:

- Six sample frames spanning the score range are committed in
  `documentation/sample_frames/` (resized to the scorer's 768-pixel input
  width), with their scores, so a reader can see what low, middle, and
  high scores look like.
- The locked scoring formula is documented in `data/raw/DATASET_README.md`.
- Re-pull plan for the full archive: request the HPWREN Theatre District
  LLN west camera (`tdlln-w-mobo-c`) archive for April 23, 2024 to
  October 27, 2026 from the HPWREN team (the original pull was restored
  from Glacier after Luca's request and approved by Greg Hidley on
  December 7, 2026; that access window closed December 23, 2026, so a new
  request is needed). The archive is MP4 video in three-hour blocks
  (Q6 3-6pm, Q7 6-9pm local). For each day, compute sunset for
  latitude 32.85, longitude -117.27 (NOAA solar algorithm), extract the
  frames at -5, sunset, +10, and +20 minutes with ffmpeg, and verify each
  frame against its burned-in timestamp (partial-archive days need OCR of
  that timestamp to find the exact target minutes). Frames after
  October 27, 2026 came from the live HPWREN CDN. Archived HPWREN data
  older than 24 hours is CC BY-NC 4.0; acknowledgement is required and
  the team asked for digital copies of resulting publications.

## Reconstruction still to document

- Exact frame-extraction and OCR recovery scripts (the procedure is
  described above; the original build scripts were not committed).
- Exact weather-pull script and query parameters (source, location,
  timezone, and timing conventions are recorded above and in
  `data/raw/DATASET_README.md`).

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
- King approved SAN on 2026-12-16: use SAN, taking the latest
  nonmissing observation at or before sunset and retaining its lag in minutes.
  METAR visibility is capped at 10 statute miles in these reports, so 10 means
  at least 10 miles rather than an exact measurement.
