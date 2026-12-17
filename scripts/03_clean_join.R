# BUAN-314 sunset project: clean and join the day-level analysis data
# King runs this script himself. It does not alter any raw file.
# Decisions approved by King on 2026-12-16:
# - Main sample: all 953 photographed days.
# - Keep the two days missing only the -5 minute frame.
# - Exclude six completely empty ERA5 columns.
# - Exclude boundary-layer height and total-column water vapour from the main
#   file because their first 68 days are missing; retain them in a separate
#   886-day sensitivity file for a later check.
# - Keep cloud cover and all other _avg_pm30 variables for descriptive work.
#   They average sunset -30 to +30 minutes, so they are not pre-sunset
#   predictors.

photos_path <- "data/raw/photos.csv"
weather_path <- "data/raw/weather.csv"
visibility_path <- "data/processed/visibility_san_daily.csv"

if (!file.exists(visibility_path)) {
  stop("Run scripts/02_prepare_visibility.R first.")
}

photos <- read.csv(photos_path, stringsAsFactors = FALSE)
weather <- read.csv(weather_path, stringsAsFactors = FALSE)
visibility <- read.csv(visibility_path, stringsAsFactors = FALSE)

photos$date <- as.Date(photos$date)
weather$date <- as.Date(weather$date)
visibility$date <- as.Date(visibility$date)

score_at_offset <- function(day_rows, offset) {
  value <- day_rows$score[day_rows$offset_min == offset]
  if (length(value) == 0) NA_real_ else value[1]
}

photo_days <- do.call(rbind, lapply(split(photos, photos$date), function(day_rows) {
  data.frame(
    date = day_rows$date[1],
    sunset_time_local = day_rows$sunset_time_local[1],
    day_score_60_30_10 = day_rows$day_score_60_30_10[1],
    score_minus_5 = score_at_offset(day_rows, -5),
    score_sunset = score_at_offset(day_rows, 0),
    score_plus_10 = score_at_offset(day_rows, 10),
    score_plus_20 = score_at_offset(day_rows, 20),
    frames_present = nrow(day_rows),
    missing_minus_5 = !any(day_rows$offset_min == -5),
    stringsAsFactors = FALSE
  )
}))
rownames(photo_days) <- NULL

empty_columns <- c(
  "cape", "freezing_level_height", "visibility",
  "cape_avg_pm30", "freezing_level_height_avg_pm30", "visibility_avg_pm30"
)
partial_columns <- c(
  "boundary_layer_height", "total_column_integrated_water_vapour",
  "boundary_layer_height_avg_pm30",
  "total_column_integrated_water_vapour_avg_pm30"
)

weather_main <- weather[, !(names(weather) %in% c(empty_columns, partial_columns, "sunset_time_local")), drop = FALSE]
visibility_main <- visibility[, !(names(visibility) %in% "sunset_time_local"), drop = FALSE]

analysis <- merge(photo_days, weather_main, by = "date", all = FALSE, sort = TRUE)
analysis <- merge(analysis, visibility_main, by = "date", all = FALSE, sort = TRUE)

analysis$year <- as.integer(format(analysis$date, "%Y"))
analysis$month <- as.integer(format(analysis$date, "%m"))
analysis$day_of_year <- as.integer(format(analysis$date, "%j"))
analysis$season <- ifelse(
  analysis$month %in% c(12, 1, 2), "Winter",
  ifelse(analysis$month %in% c(3, 4, 5), "Spring",
         ifelse(analysis$month %in% c(6, 7, 8), "Summer", "Fall"))
)

front_columns <- c(
  "date", "year", "month", "day_of_year", "season", "sunset_time_local",
  "day_score_60_30_10", "score_minus_5", "score_sunset",
  "score_plus_10", "score_plus_20", "frames_present", "missing_minus_5"
)
analysis <- analysis[, c(front_columns, setdiff(names(analysis), front_columns)), drop = FALSE]
analysis <- analysis[order(analysis$date), , drop = FALSE]
rownames(analysis) <- NULL

partial_weather <- weather[, c("date", partial_columns), drop = FALSE]
sensitivity <- merge(analysis, partial_weather, by = "date", all = FALSE, sort = TRUE)
sensitivity <- sensitivity[complete.cases(sensitivity[, partial_columns, drop = FALSE]), , drop = FALSE]
sensitivity <- sensitivity[order(sensitivity$date), , drop = FALSE]
rownames(sensitivity) <- NULL

stopifnot(nrow(photo_days) == 953)
stopifnot(nrow(analysis) == 953)
stopifnot(!anyDuplicated(analysis$date))
stopifnot(sum(analysis$missing_minus_5) == 2)
stopifnot(!anyNA(analysis$day_score_60_30_10))
stopifnot(!anyNA(analysis$visibility_miles_san))
stopifnot(nrow(sensitivity) == 886)
stopifnot(!anyNA(sensitivity[, partial_columns, drop = FALSE]))

dir.create("data/processed", recursive = TRUE, showWarnings = FALSE)
dir.create("output/tables", recursive = TRUE, showWarnings = FALSE)

write.csv(analysis, "data/processed/analysis_daily.csv", row.names = FALSE)
write.csv(
  sensitivity,
  "data/processed/analysis_daily_sensitivity.csv",
  row.names = FALSE
)

cleaning_summary <- data.frame(
  item = c(
    "photo_rows_raw", "photographed_days", "weather_days_raw",
    "visibility_days_prepared", "analysis_days_main",
    "days_missing_only_minus_5", "sensitivity_days",
    "empty_era5_columns_excluded", "partial_columns_excluded_from_main"
  ),
  value = c(
    nrow(photos), nrow(photo_days), nrow(weather), nrow(visibility),
    nrow(analysis), sum(analysis$missing_minus_5), nrow(sensitivity),
    length(empty_columns), length(partial_columns)
  )
)
write.csv(cleaning_summary, "output/tables/cleaning_summary.csv", row.names = FALSE)

cat("Main analysis file:", nrow(analysis), "days x", ncol(analysis), "columns\n")
cat("Date range:", as.character(min(analysis$date)), "to", as.character(max(analysis$date)), "\n")
cat("Days missing only -5:", sum(analysis$missing_minus_5), "\n")
cat("Sensitivity file:", nrow(sensitivity), "days x", ncol(sensitivity), "columns\n")
cat("Written to data/processed/analysis_daily.csv\n")
cat("Written to data/processed/analysis_daily_sensitivity.csv\n")
cat("Cloud cover retained, including cloud_cover_avg_pm30 for descriptive use.\n")
