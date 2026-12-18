# Predicting La Jolla Sunset Appearance from Weather

**Luca Raimondi — BUAN 314-370, University of San Diego**

This project describes what La Jolla sunsets looked like over 953 days and tests whether their appearance can be predicted from weather known before sunset. Sunset appearance was scored from HPWREN camera photographs; weather and air-quality predictors come from independent ERA5/Open-Meteo data.

## Deliverables

- Static report: forthcoming (`report/static/`)
- Interactive report: https://lucadraimondi.github.io/buan314-370-project-raimondi/
- Presentation slides: forthcoming (`presentation/`)
- Postmortem: `documentation/postmortem.md` (written by Luca)

## Data

- `data/raw/photos.csv` — 3,810 photo records across 953 days.
- `data/raw/weather.csv` — 959 daily weather records, 78 columns.
- `data/raw/DATASET_README.md` — coverage, columns, scorer, missing frames, and limitations.
- The approximately 1.2 GB photo archive is not stored in Git. Replication scripts and source-access documentation will describe how the frames were obtained and scored.

Raw files are never edited. Processed files are written by numbered scripts in `scripts/`.

## How to run

Analysis scripts are forthcoming. When complete, this section will name the single master script that regenerates the processed data, tables, and figures from `data/raw/`.

## AI use

AI assistants were used for code, data preparation support, checking, and documentation under Luca's direction. Luca owns the research question, data decisions, and interpretation. See `documentation/prompt_log.md` and `documentation/postmortem.md`.
