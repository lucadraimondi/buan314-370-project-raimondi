# BUAN-314 sunset project: Part 6 exploration
# Numbers only. Interpretation remains Luca's.
# Input is the processed file Luca created by running scripts/03_clean_join.R.

analysis_path <- "data/processed/analysis_daily.csv"
if (!file.exists(analysis_path)) {
  stop("Run scripts/03_clean_join.R first.")
}

analysis <- read.csv(analysis_path, stringsAsFactors = FALSE)
analysis$date <- as.Date(analysis$date)
stopifnot(nrow(analysis) == 953)
stopifnot(!anyDuplicated(analysis$date))

dir.create("output/tables", recursive = TRUE, showWarnings = FALSE)
dir.create("output/figures", recursive = TRUE, showWarnings = FALSE)

score <- analysis$day_score_60_30_10
season_levels <- c("Winter", "Spring", "Summer", "Fall")
analysis$season <- factor(analysis$season, levels = season_levels)

save_table <- function(x, filename) {
  write.csv(x, file.path("output/tables", filename), row.names = FALSE)
  x
}

summary_stats <- function(x) {
  x <- x[!is.na(x)]
  c(
    n = length(x),
    mean = mean(x),
    median = median(x),
    q1 = unname(quantile(x, 0.25)),
    q3 = unname(quantile(x, 0.75)),
    min = min(x),
    max = max(x),
    sd = sd(x)
  )
}

group_score_summary <- function(group_values, group_name) {
  groups <- split(score, group_values, drop = TRUE)
  out <- do.call(rbind, lapply(names(groups), function(g) {
    x <- groups[[g]]
    data.frame(
      group = g,
      n = length(x),
      small_group = length(x) < 30,
      mean_score = mean(x),
      median_score = median(x),
      q1_score = unname(quantile(x, 0.25)),
      q3_score = unname(quantile(x, 0.75)),
      share_60_plus = mean(x >= 60),
      share_75_plus = mean(x >= 75),
      stringsAsFactors = FALSE
    )
  }))
  names(out)[1] <- group_name
  rownames(out) <- NULL
  out
}

quantile_bins <- function(x, bins = 5) {
  ranks <- rank(x, ties.method = "first", na.last = "keep")
  cut(
    ranks,
    breaks = quantile(ranks, probs = seq(0, 1, length.out = bins + 1), na.rm = TRUE),
    include.lowest = TRUE,
    labels = paste0("Q", seq_len(bins))
  )
}

binned_score_summary <- function(variable) {
  x <- analysis[[variable]]
  bins <- quantile_bins(x, 5)
  out <- group_score_summary(bins, "quantile_bin")
  ranges <- tapply(x, bins, function(v) c(min(v, na.rm = TRUE), max(v, na.rm = TRUE)))
  out$variable <- variable
  out$bin_min <- vapply(ranges, function(v) v[1], numeric(1))
  out$bin_max <- vapply(ranges, function(v) v[2], numeric(1))
  out$correlation_with_score <- cor(x, score, use = "pairwise.complete.obs")
  out[, c("variable", "quantile_bin", "bin_min", "bin_max", "n", "small_group",
          "mean_score", "median_score", "q1_score", "q3_score",
          "share_60_plus", "share_75_plus", "correlation_with_score")]
}

# Q1: overall score distribution and bands
q1_distribution <- data.frame(t(summary_stats(score)))
q1_distribution$share_below_15 <- mean(score < 15)
q1_distribution$share_15_to_39 <- mean(score >= 15 & score < 40)
q1_distribution$share_40_to_59 <- mean(score >= 40 & score < 60)
q1_distribution$share_60_to_74 <- mean(score >= 60 & score < 75)
q1_distribution$share_75_plus <- mean(score >= 75)
save_table(q1_distribution, "q01_score_distribution.csv")

# Q2: candidate beautiful-sunset thresholds
thresholds <- c(40, 50, 60, 70, 75)
q2_thresholds <- data.frame(
  threshold = thresholds,
  n_at_or_above = vapply(thresholds, function(t) sum(score >= t), integer(1)),
  share_at_or_above = vapply(thresholds, function(t) mean(score >= t), numeric(1))
)
save_table(q2_thresholds, "q02_candidate_thresholds.csv")

# Q3: frame timing, retaining -5 descriptively
frame_vars <- c("score_minus_5", "score_sunset", "score_plus_10", "score_plus_20")
frame_labels <- c("-5", "sunset", "+10", "+20")
complete_frames <- analysis[complete.cases(analysis[, frame_vars]), ]
winning_frame <- frame_labels[max.col(complete_frames[, frame_vars], ties.method = "first")]
q3_frames <- do.call(rbind, lapply(seq_along(frame_vars), function(i) {
  x <- analysis[[frame_vars[i]]]
  data.frame(
    frame = frame_labels[i],
    n_available = sum(!is.na(x)),
    mean_score = mean(x, na.rm = TRUE),
    median_score = median(x, na.rm = TRUE),
    q1_score = unname(quantile(x, 0.25, na.rm = TRUE)),
    q3_score = unname(quantile(x, 0.75, na.rm = TRUE)),
    n_days_highest_complete_frames = sum(winning_frame == frame_labels[i]),
    share_days_highest_complete_frames = mean(winning_frame == frame_labels[i]),
    stringsAsFactors = FALSE
  )
}))
save_table(q3_frames, "q03_frame_timing.csv")

# Q4: season and month
q4_season <- group_score_summary(analysis$season, "season")
q4_month <- group_score_summary(factor(analysis$month, levels = 1:12), "month")
save_table(q4_season, "q04_score_by_season.csv")
save_table(q4_month, "q04_score_by_month.csv")

# Q5: time pattern
analysis$year_month <- format(analysis$date, "%Y-%m")
q5_year_month <- group_score_summary(analysis$year_month, "year_month")
q5_year <- group_score_summary(analysis$year, "year")
save_table(q5_year_month, "q05_score_by_year_month.csv")
save_table(q5_year, "q05_score_by_year.csv")

# Q6: weather profile for bottom decile, middle, and top decile
score_deciles <- quantile(score, probs = c(0.10, 0.90), names = FALSE)
score_group <- ifelse(score <= score_deciles[1], "bottom_decile",
                      ifelse(score >= score_deciles[2], "top_decile", "middle"))
weather_profile_vars <- c(
  "cloud_cover", "cloud_cover_low", "cloud_cover_mid", "cloud_cover_high",
  "relative_humidity_2m", "dew_point_2m", "temperature_2m",
  "pressure_3h_change", "wind_speed_10m", "visibility_miles_san",
  "pm2_5", "aerosol_optical_depth"
)
q6_weather_profile <- do.call(rbind, lapply(weather_profile_vars, function(variable) {
  do.call(rbind, lapply(c("bottom_decile", "middle", "top_decile"), function(g) {
    x <- analysis[[variable]][score_group == g]
    data.frame(
      variable = variable,
      score_group = g,
      n = sum(!is.na(x)),
      mean = mean(x, na.rm = TRUE),
      median = median(x, na.rm = TRUE),
      q1 = unname(quantile(x, 0.25, na.rm = TRUE)),
      q3 = unname(quantile(x, 0.75, na.rm = TRUE)),
      stringsAsFactors = FALSE
    )
  }))
}))
save_table(q6_weather_profile, "q06_weather_by_score_decile.csv")

# Q7: cloud layers in fixed percentage bins
cloud_vars <- c("cloud_cover", "cloud_cover_low", "cloud_cover_mid", "cloud_cover_high")
q7_cloud <- do.call(rbind, lapply(cloud_vars, function(variable) {
  x <- analysis[[variable]]
  bins <- cut(
    x,
    breaks = c(-Inf, 0, 25, 50, 75, Inf),
    labels = c("0", ">0-25", ">25-50", ">50-75", ">75-100"),
    right = TRUE
  )
  out <- group_score_summary(bins, "cloud_cover_bin")
  out$variable <- variable
  out$correlation_with_score <- cor(x, score, use = "pairwise.complete.obs")
  out[, c("variable", "cloud_cover_bin", "n", "small_group", "mean_score",
          "median_score", "q1_score", "q3_score", "share_60_plus",
          "share_75_plus", "correlation_with_score")]
}))
save_table(q7_cloud, "q07_score_by_cloud_cover.csv")

# Q8: humidity, dew point, temperature, pressure change, wind
q8_vars <- c("relative_humidity_2m", "dew_point_2m", "temperature_2m",
             "pressure_3h_change", "wind_speed_10m")
q8_weather <- do.call(rbind, lapply(q8_vars, binned_score_summary))
save_table(q8_weather, "q08_score_by_weather_quantiles.csv")

# Q9: visibility bands and particulate quantile bins
visibility_bins <- cut(
  analysis$visibility_miles_san,
  breaks = c(-Inf, 3, 5, 10, Inf),
  labels = c("<3", "3-<5", "5-<10", "10+"),
  right = FALSE
)
q9_visibility <- group_score_summary(visibility_bins, "visibility_band_miles")
q9_visibility$variable <- "visibility_miles_san"
q9_visibility$correlation_with_score <- cor(
  analysis$visibility_miles_san, score, use = "pairwise.complete.obs"
)
save_table(q9_visibility, "q09_score_by_visibility.csv")
q9_particulates <- do.call(
  rbind,
  lapply(c("pm2_5", "pm10", "aerosol_optical_depth", "dust"), binned_score_summary)
)
save_table(q9_particulates, "q09_score_by_particulate_quantiles.csv")

# Q10: cloud relationships overall and within season
q10_cloud_by_season <- do.call(rbind, lapply(cloud_vars, function(variable) {
  overall <- data.frame(
    variable = variable, group = "Overall", n = sum(!is.na(analysis[[variable]])),
    correlation_with_score = cor(analysis[[variable]], score, use = "pairwise.complete.obs"),
    stringsAsFactors = FALSE
  )
  seasonal <- do.call(rbind, lapply(season_levels, function(s) {
    rows <- analysis$season == s
    data.frame(
      variable = variable, group = s, n = sum(rows & !is.na(analysis[[variable]])),
      correlation_with_score = cor(
        analysis[[variable]][rows], score[rows], use = "pairwise.complete.obs"
      ),
      stringsAsFactors = FALSE
    )
  }))
  rbind(overall, seasonal)
}))
save_table(q10_cloud_by_season, "q10_cloud_correlations_by_season.csv")

# Q11: temperature overall, within season, and by month
q11_temperature <- do.call(rbind, lapply(c("Overall", season_levels), function(g) {
  rows <- if (g == "Overall") rep(TRUE, nrow(analysis)) else analysis$season == g
  data.frame(
    group = g,
    n = sum(rows),
    correlation_temperature_score = cor(
      analysis$temperature_2m[rows], score[rows], use = "pairwise.complete.obs"
    ),
    median_temperature = median(analysis$temperature_2m[rows], na.rm = TRUE),
    median_score = median(score[rows], na.rm = TRUE),
    stringsAsFactors = FALSE
  )
}))
save_table(q11_temperature, "q11_temperature_within_season.csv")
q11_month <- do.call(rbind, lapply(1:12, function(m) {
  rows <- analysis$month == m
  data.frame(
    month = m, n = sum(rows),
    median_temperature = median(analysis$temperature_2m[rows], na.rm = TRUE),
    median_score = median(score[rows], na.rm = TRUE)
  )
}))
save_table(q11_month, "q11_temperature_score_by_month.csv")

# Q12: score band by season
score_band <- cut(
  score,
  breaks = c(-Inf, 15, 40, 60, 75, Inf),
  labels = c("dull_<15", "muted_15-39", "mild_40-59", "good_60-74", "vivid_75+"),
  right = FALSE
)
band_counts <- table(analysis$season, score_band)
band_shares <- prop.table(band_counts, margin = 1)
q12_band_by_season <- do.call(rbind, lapply(season_levels, function(s) {
  data.frame(
    season = s,
    score_band = colnames(band_counts),
    n = as.integer(band_counts[s, ]),
    season_n = sum(band_counts[s, ]),
    share_within_season = as.numeric(band_shares[s, ]),
    small_group = as.integer(band_counts[s, ]) < 30,
    stringsAsFactors = FALSE
  )
}))
save_table(q12_band_by_season, "q12_score_band_by_season.csv")

# Q13: missing frames and extremes
q13_missing <- data.frame(
  sample = c("all_days", "excluding_missing_minus_5"),
  n = c(nrow(analysis), sum(!analysis$missing_minus_5)),
  mean_score = c(mean(score), mean(score[!analysis$missing_minus_5])),
  median_score = c(median(score), median(score[!analysis$missing_minus_5])),
  share_60_plus = c(mean(score >= 60), mean(score[!analysis$missing_minus_5] >= 60))
)
save_table(q13_missing, "q13_missing_frame_sensitivity.csv")
ordered <- analysis[order(score), ]
q13_extremes <- rbind(
  data.frame(extreme = "lowest_10", ordered[1:10, c("date", "season", "day_score_60_30_10")]),
  data.frame(extreme = "highest_10", ordered[(nrow(ordered) - 9):nrow(ordered),
                                              c("date", "season", "day_score_60_30_10")])
)
save_table(q13_extremes, "q13_extreme_score_days.csv")

# Q14: full numeric correlation matrix and strongest pairs
numeric_data <- analysis[, vapply(analysis, function(x) is.numeric(x) || is.logical(x), logical(1)), drop = FALSE]
numeric_data[] <- lapply(numeric_data, function(x) if (is.logical(x)) as.integer(x) else x)
correlation_matrix <- cor(numeric_data, use = "pairwise.complete.obs")
correlation_table <- data.frame(variable = rownames(correlation_matrix), correlation_matrix,
                                check.names = FALSE)
save_table(correlation_table, "q14_correlation_matrix.csv")

pair_indices <- which(upper.tri(correlation_matrix), arr.ind = TRUE)
q14_pairs <- data.frame(
  variable_1 = rownames(correlation_matrix)[pair_indices[, 1]],
  variable_2 = colnames(correlation_matrix)[pair_indices[, 2]],
  correlation = correlation_matrix[pair_indices],
  stringsAsFactors = FALSE
)
q14_pairs$abs_correlation <- abs(q14_pairs$correlation)
q14_pairs <- q14_pairs[order(-q14_pairs$abs_correlation), ]
save_table(q14_pairs, "q14_strongest_correlation_pairs.csv")

target_correlations <- data.frame(
  variable = rownames(correlation_matrix),
  correlation_with_day_score = correlation_matrix[, "day_score_60_30_10"],
  stringsAsFactors = FALSE
)
target_correlations <- target_correlations[
  target_correlations$variable != "day_score_60_30_10",
]
target_correlations$abs_correlation <- abs(target_correlations$correlation_with_day_score)
target_correlations <- target_correlations[order(-target_correlations$abs_correlation), ]
save_table(target_correlations, "q14_correlations_with_day_score.csv")

# Candidate yes/no targets until Luca chooses the beautiful-sunset cutoff.
candidate_drivers <- c(
  "cloud_cover", "cloud_cover_low", "cloud_cover_mid", "cloud_cover_high",
  "relative_humidity_2m", "dew_point_2m", "temperature_2m",
  "pressure_3h_change", "wind_speed_10m", "visibility_miles_san",
  "pm2_5", "aerosol_optical_depth"
)
q14_candidate_flags <- do.call(rbind, lapply(thresholds, function(t) {
  flag <- as.integer(score >= t)
  data.frame(
    threshold = t,
    variable = candidate_drivers,
    n = nrow(analysis),
    correlation_with_beautiful_flag = vapply(
      candidate_drivers,
      function(v) cor(analysis[[v]], flag, use = "pairwise.complete.obs"),
      numeric(1)
    ),
    stringsAsFactors = FALSE
  )
}))
save_table(q14_candidate_flags, "q14_candidate_beautiful_flag_correlations.csv")

# Readable heat map for the score and main drivers; full matrix is saved above.
heatmap_vars <- c("day_score_60_30_10", candidate_drivers)
heatmap_labels <- c("Day score", "Cloud total", "Cloud low", "Cloud mid", "Cloud high",
                    "Humidity", "Dew point", "Temperature", "Pressure change",
                    "Wind", "Visibility", "PM2.5", "Aerosol depth")
heatmap_matrix <- correlation_matrix[heatmap_vars, heatmap_vars]
png("output/figures/q14_correlation_heatmap.png", width = 1600, height = 1300, res = 150)
par(mar = c(8, 8, 3, 2))
image(
  x = seq_len(ncol(heatmap_matrix)), y = seq_len(nrow(heatmap_matrix)),
  z = t(heatmap_matrix[nrow(heatmap_matrix):1, ]),
  col = colorRampPalette(c("#2166ac", "white", "#b2182b"))(101),
  zlim = c(-1, 1), axes = FALSE, xlab = "", ylab = "",
  main = "Correlation matrix: sunset score and main drivers"
)
axis(1, at = seq_len(ncol(heatmap_matrix)), labels = heatmap_labels, las = 2, cex.axis = 0.75)
axis(2, at = seq_len(nrow(heatmap_matrix)), labels = rev(heatmap_labels), las = 2, cex.axis = 0.75)
for (i in seq_len(nrow(heatmap_matrix))) {
  for (j in seq_len(ncol(heatmap_matrix))) {
    text(j, nrow(heatmap_matrix) - i + 1,
         sprintf("%.2f", heatmap_matrix[i, j]), cex = 0.62)
  }
}
dev.off()

cat("\nQ1 score distribution\n"); print(q1_distribution, row.names = FALSE)
cat("\nQ2 candidate thresholds\n"); print(q2_thresholds, row.names = FALSE)
cat("\nQ3 frame timing\n"); print(q3_frames, row.names = FALSE)
cat("\nQ4 score by season\n"); print(q4_season, row.names = FALSE)
cat("\nQ6 weather by score decile\n"); print(q6_weather_profile, row.names = FALSE)
cat("\nQ7 cloud correlations\n")
print(unique(q7_cloud[, c("variable", "correlation_with_score")]), row.names = FALSE)
cat("\nQ10 cloud correlations by season\n"); print(q10_cloud_by_season, row.names = FALSE)
cat("\nQ11 temperature within season\n"); print(q11_temperature, row.names = FALSE)
cat("\nQ14 strongest correlations with day score\n")
print(head(target_correlations, 15), row.names = FALSE)
cat("\nExploration tables written to output/tables/\n")
cat("Correlation heat map written to output/figures/q14_correlation_heatmap.png\n")
cat("No interpretation has been added. What I found remains Luca's.\n")
