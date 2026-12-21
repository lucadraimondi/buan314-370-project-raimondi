# Fresh-copy test

Part 9 checkpoint: a fresh copy of this repository, following only the README,
regenerates the processed data, every table, and every figure with no edits.

## Status: live R run completed by Luca 2026-12-20

R was not available in the assistant environment where this audit was run
(`Rscript: command not found`), so the master script could not be executed
there. The audit below was done on a fresh clone in a temporary folder,
following the README literally, checking every path the scripts read or write
against the files actually present. Luca then ran
`source("scripts/run_all.R")` in RStudio on 2026-12-20 in a downloaded copy;
it finished, recorded exact software versions (R 4.6.1, ggplot2 4.0.3), and
generated the outputs noted below. One harmless warning: snowfall is 0.0
every day, so its correlations are NA (standard deviation zero). His local
copy predated the alert-threshold code, so he reran the current
`scripts/06_fit_models.R` the same evening: 174 alerts, 84 beautiful caught,
90 false alarms at the 0.40 threshold, matching the report.

## Static audit results (fresh clone, 2026-12-17)

Inputs present in the fresh copy, as the README promises:

- `data/raw/photos.csv` (3,810 rows), `data/raw/weather.csv` (959 rows),
  `data/raw/asos_visibility.csv`, `data/raw/DATASET_README.md`.
- All numbered scripts 00-06, `scripts/figure_style.R`, and the master
  script `scripts/run_all.R`.
- Committed outputs for comparison: 35 tables in `output/tables/`,
  Figures 1-9 as PNG and PDF in `output/figures/`, static report PDF and
  LaTeX source in `report/static/`, interactive report in `docs/index.html`.

Path checks:

- Every `read.csv` path in scripts 00-06 resolves to a file in the fresh
  copy or to a processed file written by an earlier numbered script
  (`data/processed/visibility_san_daily.csv` from 02 feeds 03;
  `data/processed/analysis_daily.csv` from 03 feeds 04, 05, 06).
- Every write path's directory is created by the script itself
  (`dir.create(..., recursive = TRUE)`) or already exists in the repo.
- Only package loaded anywhere is ggplot2 (via `scripts/figure_style.R`);
  the master script checks for it before starting and stops with the
  install command if it is missing.
- No script reads anything outside the repository. No absolute paths.

Gaps the live run closed:

1. `output/tables/alert_threshold_summary.csv` is written by the current
   `scripts/06_fit_models.R` (0.40 threshold) but is not yet committed,
   because the threshold code was added after Luca's last model run.
2. `output/figures/q14_correlation_heatmap.png` is written by
   `scripts/04_explore_descriptive.R` but is not committed; the report
   uses the ggplot version (Figure 5) instead.
3. `data/processed/` contains only `.gitkeep` in the repo by design;
   scripts 02-03 regenerate `visibility_san_daily.csv`,
   `analysis_daily.csv` (953 x 85), and
   `analysis_daily_sensitivity.csv` (886 x 89).
4. Exact ggplot2 version is recorded by the master script into
   `documentation/software_versions.txt` on the live run.

## How to run the live test

1. Download a fresh copy of the repository from GitHub into a new folder.
2. Open the `.Rproj` file in RStudio (or set the working directory to the
   repository root).
3. If needed: `install.packages('ggplot2')`.
4. Run `source("scripts/run_all.R")`.
5. Compare `data/processed/`, `output/tables/`, and `output/figures/`
   against the committed copies; every file should match, and the two
   gap files above should now exist.

Expected run time: a few minutes on a typical laptop (953 daily rows;
the slowest steps are the ggplot figures in scripts 05-06).
