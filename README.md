# Can Weather Predict a Beautiful La Jolla Sunset?

**Luca Raimondi — BUAN 314-370, University of San Diego, Fall 2026**

This project describes what La Jolla sunsets looked like over 953 days and
tests whether their appearance can be predicted from weather known before
sunset. Sunset appearance was scored from HPWREN camera photographs;
weather and air-quality predictors come from independent ERA5/Open-Meteo
data, so the outcome and the predictors never come from the same source.

## Problem statements

The decision-maker is the product team behind a consumer sunset-forecast
product for beach-area users. Each afternoon the team decides whether to
alert users that tonight's sunset is worth going out for. Secondary users
include boat tours, beachfront restaurants, and photographers deciding
which evenings to promote, staff, or discount.

- **Descriptive:** Using a fixed La Jolla sky camera's daily photo archive,
  describe how sunset appearance varied across 953 days from April 2024
  through December 2026: how often sunsets were colorful, plain, or
  overcast; how appearance changed by season; and what weather accompanied
  the best and worst sunsets.
- **Predictive:** Using weather and air-quality information available
  before sunset, predict tonight's sunset appearance: a linear regression
  for the numeric day score and a linear probability model for a yes/no
  "beautiful sunset" flag (day score of 70 or higher).
- **Prescriptive (proposal only):** Propose an afternoon alert policy that
  chooses a predicted-probability threshold by weighing false alarms
  against missed spectacular sunsets, without alerting so often that users
  ignore the product, and extend it to a weekly planning view for
  businesses. The chosen alert threshold is 0.40, framed as "worth a
  look," not a guarantee.

## Deliverables

- Static report (LaTeX source and compiled PDF): `report/static/`
  (`Can_Weather_Predict_a_Beautiful_La_Jolla_Sunset.pdf`)
- Interactive report: https://lucadraimondi.github.io/buan314-370-project-raimondi/
  (single self-contained file at `docs/index.html`)
- Repository: https://github.com/lucadraimondi/buan314-370-project-raimondi
- Postmortem: `documentation/postmortem.md` (written by Luca)
- Recorded presentation: not included. Professor Levkoff made the
  recording optional; Luca chose not to record one, so there are no
  slides or recording link.

## Data

- `data/raw/photos.csv` — 3,810 photo records across 953 days, scored
  from HPWREN Theatre District LLN west camera frames
  (`tdlln-w-mobo-c`, La Jolla), four frames per day at -5, sunset, +10,
  and +20 minutes, April 23, 2024 to December 7, 2026.
- `data/raw/weather.csv` — 959 daily rows, 78 columns, from the
  Open-Meteo archive (ERA5 reanalysis) plus its air-quality API, at
  latitude 32.85, longitude -117.27, timezone America/Los_Angeles.
- `data/raw/asos_visibility.csv` — ASOS/METAR visibility from the Iowa
  Environmental Mesonet archive (SAN, MYF, NKX stations).
- `data/raw/DATASET_README.md` — coverage, columns, locked scorer,
  missing frames, and limitations.
- `documentation/data_provenance.md` — sources, permissions, licenses,
  and how to obtain the data again.

Licenses and permission: archived HPWREN data older than 24 hours is
CC BY-NC 4.0; usage was approved by Greg Hidley (HPWREN team) on
December 7, 2026, with acknowledgement required. The approximately
1.2 GB photo archive is not stored in Git; `documentation/sample_frames/`
holds six sample frames for scorer auditing, and the provenance record
describes how to re-pull the full archive. Everything the analysis uses
from the photos is in `photos.csv`, so no JPEGs are needed to reproduce
the results. Raw files are never edited; processed files are written by
the numbered scripts.

## Software

R (Luca used R 4.6.1 in RStudio) plus one package, ggplot2. Every other
script is base R. Exact versions are recorded in
`documentation/software_versions.txt`, which the master script rewrites
with the versions of each run. To restore: install R from
https://cran.r-project.org, then run `install.packages('ggplot2')`.

## How to run everything

1. Download this repository and unzip it.
2. Open `buan314-370-project-raimondi.Rproj` in RStudio (or set your
   working directory to the repository root).
3. If ggplot2 is not installed, run `install.packages('ggplot2')`.
4. Run `source("scripts/run_all.R")`.
5. Compare `data/processed/`, `output/tables/`, and `output/figures/`
   with the committed copies; they should match.

Expected run time: a few minutes on a typical laptop. See
`documentation/fresh_copy_test.md` for the fresh-copy audit.

## Folder map

| Folder | Contents |
|---|---|
| `data/raw/` | Raw CSVs and dataset README; never edited |
| `data/processed/` | Processed data written by scripts 02-03 |
| `scripts/` | Numbered R scripts, shared figure style, master script |
| `output/tables/` | Every table the reports use |
| `output/figures/` | Figures 1-9 as PNG and PDF |
| `report/static/` | LaTeX source, figures, and compiled static report PDF |
| `docs/` | Interactive report (`index.html`, served by GitHub Pages) |
| `documentation/` | Proposal, provenance, audit, codebook, wrangling log, exploration plan, prompt log, postmortem, software versions, fresh-copy test, sample frames |
| `presentation/` | Empty; optional recording not done |
| `scratch/` | Throwaway work; ignored by Git |

## Script table

Run order is the numbering; `scripts/run_all.R` runs 00-06 in order from
a clean session and reports each step as it finishes.

| # | Script | What it does | Reads | Writes | Packages |
|---|---|---|---|---|---|
| 0 | `scripts/00_load_data.R` | Loads the raw CSVs and prints dimensions and date ranges; no cleaning or joining | `data/raw/photos.csv`, `data/raw/weather.csv` | Nothing (console only) | Base R |
| 1 | `scripts/01_validate_raw_data.R` | Validates raw structure, duplicates, frame completeness, coverage, score consistency, and missingness | `data/raw/photos.csv`, `data/raw/weather.csv` | Five `validation_*.csv` tables in `output/tables/` | Base R |
| 2 | `scripts/02_prepare_visibility.R` | Picks the latest nonmissing SAN visibility observation at or before each sunset, keeping its lag | `data/raw/weather.csv`, `data/raw/asos_visibility.csv` | `data/processed/visibility_san_daily.csv` | Base R |
| 3 | `scripts/03_clean_join.R` | Collapses photos to one row per day and joins weather and SAN visibility by date; builds the 886-day sensitivity file | `data/raw/photos.csv`, `data/raw/weather.csv`, `data/processed/visibility_san_daily.csv` | `data/processed/analysis_daily.csv` (953 x 85), `data/processed/analysis_daily_sensitivity.csv` (886 x 89), `output/tables/cleaning_summary.csv` | Base R |
| 4 | `scripts/04_explore_descriptive.R` | Part 6 descriptive exploration, questions Q1-Q14, numbers only | `data/processed/analysis_daily.csv` | 22 `q*.csv` tables in `output/tables/`, `output/figures/q14_correlation_heatmap.png` | Base R |
| 5 | `scripts/05_make_figures.R` | Builds the six Part 7 report figures and two supporting tables | `data/processed/analysis_daily.csv`, `scripts/figure_style.R` | Figures 1-6 (PNG and PDF) in `output/figures/`, `winning_frame_shares.csv`, `correlation_overall_within_season.csv` | ggplot2 |
| 6 | `scripts/06_fit_models.R` | Fits the score regression and beautiful-sunset linear probability model on all 953 days; scenarios and 0.40 alert summary | `data/processed/analysis_daily.csv`, `data/raw/photos.csv`, `scripts/figure_style.R` | `model_coefficients.csv`, `model_performance.csv`, `beautiful_confusion_table.csv`, `model_predictions.csv`, `model_scenarios.csv`, `alert_threshold_summary.csv`, Figures 7-9 (PNG and PDF) | ggplot2 |
| - | `scripts/figure_style.R` | Shared ggplot2 theme, palette, and figure saver; sourced by scripts 05-06, not run directly | Nothing | Nothing | ggplot2 |
| - | `scripts/run_all.R` | Master script: runs 00-06 in order, times each step, records software versions | All of the above | All of the above, plus `documentation/software_versions.txt` | Base R, ggplot2 |

## AI use

AI assistants (Jit/Muse and Claude) were used for code, data preparation
support, checking, figure layout, the interactive report build, and
documentation, under Luca's direction. Luca owns the research question,
every data decision, and the interpretation; expectations, findings, the
beautiful-sunset cutoff, scenarios, and the alert threshold are his.
See `documentation/prompt_log.md` for the task-by-task record and
`documentation/postmortem.md` for Luca's assessment.
