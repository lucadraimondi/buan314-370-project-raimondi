# BUAN-314 sunset project: raw-data validation
# Purpose: verify the structure and completeness of the two raw CSV files.
# This script does NOT clean, join, drop, recode, or model anything.
# Run from the repository root: Rscript scripts/01_validate_raw_data.R

photos_path <- "data/raw/photos.csv"
weather_path <- "data/raw/weather.csv"
output_dir <- "output/tables"

if (!file.exists(photos_path)) stop("Missing file: ", photos_path)
if (!file.exists(weather_path)) stop("Missing file: ", weather_path)
dir.create(output_dir, recursive = TRUE, showWarnings = FALSE)

photos <- read.csv(photos_path, stringsAsFactors = FALSE, check.names = FALSE)
weather <- read.csv(weather_path, stringsAsFactors = FALSE, check.names = FALSE)

photos$date <- as.Date(photos$date)
weather$date <- as.Date(weather$date)

checks <- data.frame(
  check = character(),
  observed = character(),
  expected = character(),
  status = character(),
  stringsAsFactors = FALSE
)

add_check <- function(check, observed, expected) {
  status <- if (identical(as.character(observed), as.character(expected))) {
    "PASS"
  } else {
    "REVIEW"
  }
  checks <<- rbind(
    checks,
    data.frame(
      check = check,
      observed = as.character(observed),
      expected = as.character(expected),
      status = status,
      stringsAsFactors = FALSE
    )
  )
}

# Photo file structure
add_check("photos_rows", nrow(photos), 3810)
add_check("photos_columns", ncol(photos), 23)
add_check("photos_unique_days", length(unique(photos$date)), 953)
add_check("photos_duplicate_photo_ids", sum(duplicated(photos$photo_id)), 0)
add_check(
  "photos_duplicate_date_offset_pairs",
  sum(duplicated(photos[c("date", "offset_min")])),
  0
)
add_check("photos_missing_values", sum(is.na(photos)), 0)
add_check("photos_earliest_date", min(photos$date), "2024-04-23")
add_check("photos_latest_date", max(photos$date), "2026-12-07")
add_check(
  "photos_offsets",
  paste(sort(unique(photos$offset_min)), collapse = ","),
  "-5,0,10,20"
)

frames_per_day <- table(photos$date)
add_check("days_with_four_frames", sum(frames_per_day == 4), 951)
add_check("days_with_three_frames", sum(frames_per_day == 3), 2)
add_check(
  "days_with_other_frame_counts",
  sum(!frames_per_day %in% c(3, 4)),
  0
)

incomplete_days <- names(frames_per_day[frames_per_day < 4])
incomplete_detail <- do.call(
  rbind,
  lapply(incomplete_days, function(day) {
    present <- sort(photos$offset_min[photos$date == as.Date(day)])
    missing <- setdiff(c(-5, 0, 10, 20), present)
    data.frame(
      date = day,
      frames_present = paste(present, collapse = ","),
      frames_missing = paste(missing, collapse = ","),
      stringsAsFactors = FALSE
    )
  })
)

# The day score should be repeated identically on every frame from that day.
day_score_counts <- tapply(
  photos$day_score_60_30_10,
  photos$date,
  function(x) length(unique(x))
)
add_check("days_with_multiple_day_scores", sum(day_score_counts > 1), 0)
add_check(
  "day_score_within_0_100",
  all(photos$day_score_60_30_10 >= 0 & photos$day_score_60_30_10 <= 100),
  TRUE
)
add_check(
  "frame_score_within_0_100",
  all(photos$score >= 0 & photos$score <= 100),
  TRUE
)

# Weather file structure
add_check("weather_rows", nrow(weather), 959)
add_check("weather_columns", ncol(weather), 78)
add_check("weather_unique_days", length(unique(weather$date)), 959)
add_check("weather_duplicate_dates", sum(duplicated(weather$date)), 0)
add_check("weather_earliest_date", min(weather$date), "2024-04-23")
add_check("weather_latest_date", max(weather$date), "2026-12-07")

# Cross-file coverage only. This is not a join and creates no analysis dataset.
photo_dates <- sort(unique(photos$date))
weather_dates <- sort(unique(weather$date))
add_check(
  "photo_dates_without_weather",
  length(setdiff(photo_dates, weather_dates)),
  0
)
add_check(
  "weather_dates_without_photos",
  length(setdiff(weather_dates, photo_dates)),
  6
)

weather_only_days <- data.frame(
  date = as.character(setdiff(weather_dates, photo_dates)),
  stringsAsFactors = FALSE
)

# Missingness by column, retained for King's cleaning decisions.
missingness <- rbind(
  data.frame(
    file = "photos.csv",
    column = names(photos),
    missing = colSums(is.na(photos)),
    rows = nrow(photos),
    stringsAsFactors = FALSE
  ),
  data.frame(
    file = "weather.csv",
    column = names(weather),
    missing = colSums(is.na(weather)),
    rows = nrow(weather),
    stringsAsFactors = FALSE
  )
)
missingness$missing_share <- missingness$missing / missingness$rows

# Day-level score distribution, using one row per photographed day.
day_scores <- unique(photos[c("date", "day_score_60_30_10")])
score_summary <- data.frame(
  statistic = c("days", "minimum", "q1", "median", "mean", "q3", "maximum"),
  value = c(
    nrow(day_scores),
    min(day_scores$day_score_60_30_10),
    unname(quantile(day_scores$day_score_60_30_10, 0.25)),
    median(day_scores$day_score_60_30_10),
    mean(day_scores$day_score_60_30_10),
    unname(quantile(day_scores$day_score_60_30_10, 0.75)),
    max(day_scores$day_score_60_30_10)
  )
)

write.csv(
  checks,
  file.path(output_dir, "validation_checks.csv"),
  row.names = FALSE
)
write.csv(
  missingness,
  file.path(output_dir, "validation_missingness.csv"),
  row.names = FALSE
)
write.csv(
  incomplete_detail,
  file.path(output_dir, "validation_incomplete_photo_days.csv"),
  row.names = FALSE
)
write.csv(
  weather_only_days,
  file.path(output_dir, "validation_weather_only_days.csv"),
  row.names = FALSE
)
write.csv(
  score_summary,
  file.path(output_dir, "validation_day_score_summary.csv"),
  row.names = FALSE
)

cat("BUAN-314 raw-data validation\n")
cat("Photos: ", nrow(photos), " rows, ", length(photo_dates), " days\n", sep = "")
cat("Weather: ", nrow(weather), " rows, ", length(weather_dates), " days\n", sep = "")
cat("Checks passed: ", sum(checks$status == "PASS"), " of ", nrow(checks), "\n", sep = "")

review <- checks[checks$status != "PASS", ]
if (nrow(review) > 0) {
  cat("\nChecks requiring review:\n")
  print(review, row.names = FALSE)
} else {
  cat("All structural checks passed.\n")
}

cat("\nIncomplete photo days:\n")
print(incomplete_detail, row.names = FALSE)

cat("\nWeather columns with missing values:\n")
print(
  missingness[missingness$file == "weather.csv" & missingness$missing > 0, ],
  row.names = FALSE
)

cat("\nDay-score summary:\n")
print(score_summary, row.names = FALSE)
cat("\nValidation tables written to ", output_dir, "/\n", sep = "")
cat("No data were cleaned, joined, dropped, recoded, or modeled.\n")
