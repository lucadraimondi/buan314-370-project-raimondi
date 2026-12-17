# BUAN-314 sunset project: load the raw datasets
# Run from the repository root, ideally after opening the .Rproj file.
# This only loads the files. It does not clean, join, or change them.

photos <- read.csv(
  "data/raw/photos.csv",
  stringsAsFactors = FALSE,
  check.names = FALSE
)

weather <- read.csv(
  "data/raw/weather.csv",
  stringsAsFactors = FALSE,
  check.names = FALSE
)

photos$date <- as.Date(photos$date)
weather$date <- as.Date(weather$date)

cat("photos: ", nrow(photos), " rows x ", ncol(photos), " columns\n", sep = "")
cat("weather: ", nrow(weather), " rows x ", ncol(weather), " columns\n", sep = "")
cat(
  "photo dates: ",
  format(min(photos$date)),
  " to ",
  format(max(photos$date)),
  "\n",
  sep = ""
)
cat(
  "weather dates: ",
  format(min(weather$date)),
  " to ",
  format(max(weather$date)),
  "\n",
  sep = ""
)
