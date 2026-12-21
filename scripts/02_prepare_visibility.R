# BUAN-314 sunset project: prepare SAN visibility
# Luca approved SAN on 2026-12-16.
# For each weather-file date, take the latest nonmissing SAN ASOS visibility
# observation at or before local sunset. This does not join visibility to the
# photo outcome or alter the raw weather file.

weather <- read.csv(
  "data/raw/weather.csv",
  stringsAsFactors = FALSE,
  check.names = FALSE
)
asos <- read.csv(
  "data/raw/asos_visibility.csv",
  stringsAsFactors = FALSE,
  check.names = FALSE
)

weather$date <- as.Date(weather$date)
weather$sunset_datetime <- as.POSIXct(
  paste(weather$date, weather$sunset_time_local),
  tz = "America/Los_Angeles"
)

san <- asos[asos$station == "SAN" & !is.na(asos$vsby), ]
san$valid_datetime <- as.POSIXct(
  san$valid,
  format = "%Y-%m-%d %H:%M",
  tz = "America/Los_Angeles"
)
san <- san[order(san$valid_datetime), ]

# findInterval returns the last SAN observation at or before each sunset.
match_index <- findInterval(
  as.numeric(weather$sunset_datetime),
  as.numeric(san$valid_datetime)
)

if (any(match_index == 0)) {
  stop("No prior SAN visibility observation for at least one sunset.")
}

matched <- san[match_index, ]

visibility_san_daily <- data.frame(
  date = weather$date,
  sunset_time_local = weather$sunset_time_local,
  visibility_station = "SAN",
  visibility_observed_at = format(
    matched$valid_datetime,
    "%Y-%m-%d %H:%M:%S",
    tz = "America/Los_Angeles"
  ),
  visibility_lag_minutes = as.numeric(
    difftime(
      weather$sunset_datetime,
      matched$valid_datetime,
      units = "mins"
    )
  ),
  visibility_miles_san = matched$vsby,
  visibility_capped_at_10 = matched$vsby >= 10,
  present_weather_codes_san = matched$wxcodes,
  stringsAsFactors = FALSE
)

if (nrow(visibility_san_daily) != 959) {
  stop("Expected 959 daily visibility rows.")
}
if (any(is.na(visibility_san_daily$visibility_miles_san))) {
  stop("Missing SAN visibility after matching.")
}
if (any(visibility_san_daily$visibility_lag_minutes < 0)) {
  stop("A visibility observation occurs after sunset.")
}
if (max(visibility_san_daily$visibility_lag_minutes) > 60.1) {
  stop("A SAN visibility observation is more than about one hour old.")
}

dir.create("data/processed", recursive = TRUE, showWarnings = FALSE)
write.csv(
  visibility_san_daily,
  "data/processed/visibility_san_daily.csv",
  row.names = FALSE
)

cat("SAN visibility prepared: ", nrow(visibility_san_daily), " days\n", sep = "")
cat(
  "Lag minutes: median ",
  round(median(visibility_san_daily$visibility_lag_minutes), 1),
  ", maximum ",
  round(max(visibility_san_daily$visibility_lag_minutes), 1),
  "\n",
  sep = ""
)
cat(
  "Visibility below 10 miles: ",
  sum(visibility_san_daily$visibility_miles_san < 10),
  " days\n",
  sep = ""
)
cat(
  "Visibility below 5 miles: ",
  sum(visibility_san_daily$visibility_miles_san < 5),
  " days\n",
  sep = ""
)
cat("Written to data/processed/visibility_san_daily.csv\n")
