# Master script: regenerate processed data, tables, and figures from data/raw/.
# Run from the repository root in a clean R session:
#   source("scripts/run_all.R")
# Requires only base R plus ggplot2 (scripts 05-06, via scripts/figure_style.R).

started <- Sys.time()

# Fail early with a clear message if not run from the repository root.
required <- c(
  "data/raw/photos.csv",
  "data/raw/weather.csv",
  "data/raw/asos_visibility.csv",
  "scripts/00_load_data.R"
)
missing_files <- required[!file.exists(required)]
if (length(missing_files) > 0) {
  stop(
    "Run from the repository root. Missing: ",
    paste(missing_files, collapse = ", ")
  )
}

if (!requireNamespace("ggplot2", quietly = TRUE)) {
  stop("Install ggplot2 first: install.packages('ggplot2')")
}

scripts <- c(
  "scripts/00_load_data.R",
  "scripts/01_validate_raw_data.R",
  "scripts/02_prepare_visibility.R",
  "scripts/03_clean_join.R",
  "scripts/04_explore_descriptive.R",
  "scripts/05_make_figures.R",
  "scripts/06_fit_models.R"
)

for (script in scripts) {
  cat("\n============================================================\n")
  cat("Running", script, "\n")
  cat("============================================================\n")
  step_started <- Sys.time()
  source(script, local = new.env(parent = globalenv()))
  cat(
    "Finished", script, "in",
    round(as.numeric(difftime(Sys.time(), step_started, units = "secs")), 1),
    "seconds.\n"
  )
}

# Record the exact software used for this run.
dir.create("documentation", recursive = TRUE, showWarnings = FALSE)
version_lines <- c(
  paste("Recorded:", format(Sys.time(), "%Y-%m-%d %H:%M:%S %Z")),
  paste("R version:", R.version.string),
  paste("Platform:", R.version$platform),
  paste("ggplot2 version:", as.character(utils::packageVersion("ggplot2"))),
  "",
  "Restore: install R from https://cran.r-project.org, then in R run",
  "install.packages('ggplot2'). To pin the exact ggplot2 version above, use",
  "remotes::install_version('ggplot2', version = '<version above>').",
  "All other scripts use base R only.",
  "",
  capture.output(sessionInfo())
)
writeLines(version_lines, "documentation/software_versions.txt")
cat("\nWrote documentation/software_versions.txt\n")

cat(
  "\nAll steps finished in",
  round(as.numeric(difftime(Sys.time(), started, units = "secs")), 1),
  "seconds.\n"
)
cat("Processed data: data/processed/\n")
cat("Tables: output/tables/\n")
cat("Figures: output/figures/\n")
