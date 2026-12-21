# Sunset dataset — full (photo file / photo ID file / weather file)

Built Dec 9–10, 2026. Camera: HPWREN Theatre District LLN west (tdlln-w-mobo-c), La Jolla.
Four frames per day at **−5, sunset, +10, +20 minutes** relative to computed sunset
(lat 32.85, lon −117.27, NOAA solar algorithm; spot-checked: Sep 26, 2026 18:40:32 PDT
vs known 18:40:29; Nov 28, 2026 16:42:57 PST vs known 16:42:59).

## Coverage

- **959 days**: Apr 23, 2024 – Dec 7, 2026.
  - Apr 23, 2024 – Oct 27, 2026: HPWREN archive MP4s (918 days, restored from Glacier
    at Luca's request; access window closed Dec 23, 2026).
  - Oct 28 – Dec 7, 2026: recent CDN frames already on disk.
- **3,810 photo records** expected (959 × 4 = 3,836 slots; 26 missing, see below).
  Final count is in photos.csv.
- **952+ days have at least one photo**; most days have all four.

## The three files (kept separate — join them yourself in R)

1. **Photo file** — `photos/` folder, one JPEG per frame, filename = photo ID
   (e.g. `P3547.jpg`). Full resolution 3072×2048. ~1.2 GB total, kept local
   (not uploaded to Drive).
2. **Photo ID file** — `photos.csv`, one record per photo.
3. **Weather file** — `weather.csv`, one record per day.

Join on `date`. `day_score_60_30_10` in photos.csv is repeated on each of the
day's photo rows for convenience.

## photos.csv columns

- `photo_id`, `filename` — stable ID; gaps in numbering = missing frames (below).
- `date`, `time_taken_local` (HH:MM), `offset_min` (−5/0/10/20), `sunset_time_local`.
- `score` — 0–100 beauty score, locked Dec 9 formula (below).
- `warm_share`, `bright_warm_share`, `cool_share` — share of sky pixels
  (top 50% of frame) in each color class.
- `mean_brightness`, `contrast_std` — value-channel mean/std over non-clipped sky.
- `mean_saturation_warm` — mean saturation of warm pixels.
- `red_share`, `orange_share`, `yellow_share`, `pink_share` — hue-band shares.
- `cloud_est_share` — bright washed-out pixel share (rough cloud estimate).
- `clipped_white_share` — blown-out white share (excluded from score brightness).
- `dominant_hue_deg` — modal hue (15° bins) among saturated pixels.
- `category` — dull <15, muted 15–40, mild color 40–60, good color 60–75, vivid ≥75.
- `day_score_60_30_10` — rank-weighted 60/30/10 of the sunset/+10/+20 scores
  (best frame 60%, second 30%, third 10%). The −5 frame is not in the day score;
  it is there to test whether early frames help.
- `sun_elevation_deg` — approximate solar elevation at frame time (NOAA approx).

### Scorer (locked Dec 9, 2026, fit to Luca's own frame rankings)

Crop top 50% (horizon line), downsample to width 768.
Warm = hue ≤61° or ≥300°, sat ≥0.18, val ≥0.25. Cool = hue 190–300°, same sat/val.
Clipped white = max channel ≥0.98 and sat <0.20, excluded from brightness/contrast.
Gate = min(1, warm_share/0.10).

score = 20·min(1, bright_warm_share/0.30)
      + 55·min(1, mean_brightness/0.70)·gate
      + 15·min(1, contrast_std/0.30)·gate
      + 10·min(1, min(warm_share, cool_share)/0.12)

Known limitation (agreed Dec 9): pastel variety-band days (e.g. Nov 22, 2026) are
underrated — the color band is thin by pixel area even when it looks beautiful.

## weather.csv columns

One row per day, 959 rows, 78 columns. Source: Open-Meteo archive (ERA5) +
air-quality API, lat 32.85, lon −117.27, timezone America/Los_Angeles.

- Base variables (temperature, humidity, dew point, pressure, cloud cover
  total/low/mid/high, wind, radiation, soil, etc.): interpolated to **sunset time**.
- `*_avg_pm30`: same variables averaged over sunset −30 to +30 min
  (sampled every 15 min) — evening-average alternative to the instant value.
- `pressure_3h_change`, `temperature_3h_change`: change over the 3h before sunset.
- Air quality at sunset: `pm2_5`, `pm10`, `aerosol_optical_depth`, `dust`,
  `ozone`, `nitrogen_dioxide`.
- `cape`, `freezing_level_height`, `visibility` are all-null in the ERA5 feed
  (kept so the column set matches the interim file).

## Missing frames (26 slots, honest gaps — no frames fabricated)

Full-day / sunset-window camera outages:
- 2024-04-25, 2025-01-25, 2025-03-22, 2025-10-11, 2026-09-23 — all 4 frames missing.
- 2026-05-18 — archive video returned 403 (all 4 missing).
- 2025-08-20 −5 and 2026-09-12 −5 — single missing minutes.

Partial-archive days (video had ≠180 frames) were recovered by OCR-ing the
burned-in timestamp on each frame and extracting exact target minutes only.

## Notes

- Frame times are the camera's minute frames; burned-in timestamps spot-checked
  exact (e.g. Apr 23, 2024 sunset frame reads 19:25:41, computed sunset 19:25:43).
- Fall DST-transition days (Nov 3, 2024; Nov 2, 2025; Nov 1, 2026) initially had a
  +1h sunset error; found, fixed, and re-extracted before final build.
- HPWREN acknowledgement: usage approved by Greg Hidley, HPWREN team, Dec 7, 2026.
  They asked for digital copies of resulting publications. Archived HPWREN data
  older than 24h is CC BY-NC 4.0.
- No joins, regressions, or analysis were done in building these files.
  That part is Luca's, in R.
