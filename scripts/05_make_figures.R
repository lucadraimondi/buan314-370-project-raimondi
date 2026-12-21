# BUAN-314 sunset project: Part 7 figures, ggplot2 redesign
# Design consultation with Claude, Dec 16, 2026. Luca runs this script.

source("scripts/figure_style.R")

analysis <- read.csv("data/processed/analysis_daily.csv", stringsAsFactors = FALSE)
analysis$date <- as.Date(analysis$date)
analysis$season <- factor(analysis$season, levels = season_levels)
analysis$temperature_f <- analysis$temperature_2m * 9 / 5 + 32
analysis$dew_point_f <- analysis$dew_point_2m * 9 / 5 + 32
analysis$wind_speed_mph <- analysis$wind_speed_10m * 0.621371
analysis$score_band <- cut(
  analysis$day_score_60_30_10,
  breaks = c(-Inf, 60, 70, 80, Inf),
  labels = band_levels,
  right = FALSE
)
analysis$low_cloud_group <- cut(
  analysis$cloud_cover_low,
  breaks = c(-Inf, 10, 50, Inf),
  labels = cloud_levels,
  right = TRUE
)
stopifnot(nrow(analysis) == 953)

caption_953 <- "Source: HPWREN photos and ERA5/Open-Meteo weather; n = 953 days."
beautiful_n <- sum(analysis$day_score_60_30_10 >= 70)
beautiful_share <- mean(analysis$day_score_60_30_10 >= 70) * 100

# Figure 1: score distribution
figure_01 <- ggplot(analysis, aes(day_score_60_30_10, fill = score_band)) +
  geom_histogram(binwidth = 5, boundary = 0, colour = "white", linewidth = 0.3) +
  geom_vline(xintercept = 70, colour = ink, linetype = "dashed", linewidth = 0.4) +
  annotate(
    "text", x = 71.5, y = 300, label = "Beautiful (70+)",
    hjust = 0, vjust = 1, colour = ink, size = 3.6
  ) +
  annotate(
    "text", x = 71.5, y = 268,
    label = sprintf("%.1f%% of evenings\n(%d of 953)", beautiful_share, beautiful_n),
    hjust = 0, vjust = 1, colour = ink2, size = 3.4, lineheight = 0.95
  ) +
  scale_fill_manual(values = band_colors, drop = FALSE) +
  scale_x_continuous(breaks = seq(0, 90, 10)) +
  coord_cartesian(xlim = c(0, 92)) +
  labs(
    title = "Sunsets cluster as dull or good, with a thin middle",
    subtitle = "Day score, 0 to 100, one point per evening. No day scored 90 or higher.",
    x = "Day score (0 to 100)", y = "Number of evenings",
    caption = "Source: HPWREN photos; n = 953 photographed days."
  ) +
  theme_sunset()
save_figure(figure_01, "figure_01_score_distribution", height = 4.5)

# Figure 2: jittered scores by season
season_summary <- do.call(rbind, lapply(season_levels, function(s) {
  rows <- analysis$season == s
  data.frame(
    season = factor(s, levels = season_levels),
    n = sum(rows),
    share_beautiful = mean(analysis$day_score_60_30_10[rows] >= 70) * 100
  )
}))
season_labels <- setNames(
  sprintf("%s\nn = %d", season_summary$season, season_summary$n),
  season_summary$season
)
set.seed(314)
figure_02 <- ggplot(analysis, aes(season, day_score_60_30_10, colour = season)) +
  geom_hline(yintercept = 70, colour = ink, linetype = "dashed", linewidth = 0.4) +
  geom_jitter(position = position_jitter(width = 0.28, height = 0, seed = 314), alpha = 0.3, size = 1.1) +
  geom_text(
    data = season_summary,
    aes(season, 106, label = sprintf("%.0f%% at 70+", share_beautiful)),
    inherit.aes = FALSE, colour = ink, fontface = "bold", size = 3.8
  ) +
  annotate(
    "text", x = 4.62, y = 70, label = "70+",
    hjust = 0, colour = ink, size = 3.4
  ) +
  coord_cartesian(xlim = c(0.6, 4.4), clip = "off") +
  scale_colour_manual(values = season_colors, guide = "none") +
  scale_x_discrete(labels = season_labels) +
  scale_y_continuous(limits = c(0, 108), breaks = seq(0, 100, 20)) +
  labs(
    title = "Winter and fall produce the most beautiful sunsets",
    subtitle = "Each dot is one evening; labels show the share scoring at least 70.",
    x = "Season", y = "Day score (0 to 100)",
    caption = "Source: HPWREN photos; n = 953 photographed days."
  ) +
  theme_sunset() +
  theme(plot.margin = margin(12, 36, 10, 12))
save_figure(figure_02, "figure_02_score_by_season", height = 4.5)

# Winning-frame shares are a report table, not one of the six figures.
frame_vars <- c("score_minus_5", "score_sunset", "score_plus_10", "score_plus_20")
frame_labels <- c("-5 min", "Sunset", "+10 min", "+20 min")
complete_frames <- analysis[complete.cases(analysis[, frame_vars]), ]
winning_frame <- max.col(complete_frames[, frame_vars], ties.method = "first")
frame_summary <- data.frame(
  frame = frame_labels,
  days_highest = tabulate(winning_frame, nbins = 4),
  share_highest = tabulate(winning_frame, nbins = 4) / nrow(complete_frames) * 100
)
dir.create("output/tables", recursive = TRUE, showWarnings = FALSE)
write.csv(frame_summary, "output/tables/winning_frame_shares.csv", row.names = FALSE)

# Figure 3: low cloud by season, with all evenings behind each panel
background <- analysis
background$season <- NULL
figure_03 <- ggplot(analysis, aes(cloud_cover_low, day_score_60_30_10)) +
  geom_point(
    data = background,
    aes(cloud_cover_low, day_score_60_30_10),
    inherit.aes = FALSE, colour = "#e0e0e0", alpha = 0.55, size = 0.9
  ) +
  geom_point(aes(colour = season), alpha = 0.52, size = 1.1) +
  geom_smooth(method = "lm", se = FALSE, colour = ink, linewidth = 0.6) +
  geom_hline(yintercept = 70, colour = ink, linetype = "dashed", linewidth = 0.35) +
  facet_wrap(~season, nrow = 2) +
  scale_colour_manual(values = season_colors, guide = "none") +
  scale_x_continuous(limits = c(0, 100), breaks = c(0, 25, 50, 75, 100)) +
  scale_y_continuous(breaks = seq(0, 100, 25)) +
  coord_cartesian(ylim = c(-25, 100)) +
  labs(
    title = "Low cloud blocks the sunset in every season",
    subtitle = "Gray dots are all evenings; dashed line is the beautiful cutoff (70).",
    x = "Low cloud cover at sunset (%)", y = "Day score (0 to 100)",
    caption = caption_953
  ) +
  theme_sunset()
save_figure(figure_03, "figure_03_low_cloud_score_season", height = 5.2)

# Figure 4: temperature in Fahrenheit by season and low-cloud group
figure_04 <- ggplot(
  analysis,
  aes(temperature_f, day_score_60_30_10, colour = low_cloud_group)
) +
  geom_point(alpha = 0.45, size = 1) +
  geom_smooth(method = "lm", se = FALSE, linewidth = 0.9) +
  geom_hline(yintercept = 70, colour = ink, linetype = "dashed", linewidth = 0.35) +
  facet_wrap(~season, nrow = 2) +
  scale_colour_manual(values = cloud_colors) +
  scale_y_continuous(breaks = seq(0, 100, 25)) +
  coord_cartesian(ylim = c(-25, 100)) +
  labs(
    title = "Temperature helps most when low cloud is absent",
    subtitle = "Lines are fitted by low-cloud group; dashed line is the beautiful cutoff (70).",
    x = "Temperature at sunset (°F)", y = "Day score (0 to 100)",
    caption = caption_953
  ) +
  theme_sunset()
save_figure(figure_04, "figure_04_temperature_within_season", height = 5.2)

# Overall versus within-season correlations are a supporting table.
drivers <- data.frame(
  variable = c(
    "cloud_cover_low", "cloud_cover", "relative_humidity_2m",
    "aerosol_optical_depth", "temperature_2m", "dew_point_2m",
    "wind_speed_10m", "cloud_cover_mid", "pm2_5",
    "pressure_3h_change", "visibility_miles_san", "cloud_cover_high"
  ),
  label = c(
    "Low cloud", "Total cloud", "Humidity", "Aerosol depth",
    "Temperature", "Dew point", "Wind speed", "Mid cloud", "PM2.5",
    "Pressure change", "Visibility", "High cloud"
  ),
  stringsAsFactors = FALSE
)
correlation_summary <- do.call(rbind, lapply(seq_len(nrow(drivers)), function(i) {
  variable <- drivers$variable[i]
  overall <- cor(
    analysis[[variable]], analysis$day_score_60_30_10,
    use = "pairwise.complete.obs"
  )
  within <- mean(vapply(season_levels, function(s) {
    rows <- analysis$season == s
    cor(
      analysis[[variable]][rows], analysis$day_score_60_30_10[rows],
      use = "pairwise.complete.obs"
    )
  }, numeric(1)))
  data.frame(label = drivers$label[i], overall = overall, within = within)
}))
correlation_summary <- correlation_summary[order(correlation_summary$overall), ]
correlation_summary$label <- factor(
  correlation_summary$label, levels = correlation_summary$label
)
write.csv(
  correlation_summary,
  "output/tables/correlation_overall_within_season.csv",
  row.names = FALSE
)

# Figure 5: correlation heat map required by Part 7
heatmap_vars <- c(
  "day_score_60_30_10", "cloud_cover_low", "cloud_cover_mid",
  "cloud_cover_high", "cloud_cover", "temperature_f", "dew_point_f",
  "relative_humidity_2m", "pressure_3h_change", "wind_speed_mph",
  "visibility_miles_san", "pm2_5", "aerosol_optical_depth"
)
heatmap_labels <- c(
  "Day score", "Low cloud (%)", "Mid cloud (%)", "High cloud (%)",
  "Total cloud (%)", "Temperature (°F)", "Dew point (°F)", "Humidity (%)",
  "Pressure change (hPa)", "Wind speed (mph)", "Visibility (miles)",
  "PM2.5 (ug/m3)", "Aerosol optical depth (no units)"
)
correlation_matrix <- cor(
  analysis[, heatmap_vars], use = "pairwise.complete.obs"
)
heatmap_data <- expand.grid(
  x_index = seq_along(heatmap_vars),
  y_index = seq_along(heatmap_vars)
)
heatmap_data$correlation <- correlation_matrix[
  cbind(heatmap_data$y_index, heatmap_data$x_index)
]
heatmap_data <- heatmap_data[heatmap_data$x_index < heatmap_data$y_index, ]
heatmap_data$x_label <- factor(
  heatmap_labels[heatmap_data$x_index], levels = heatmap_labels
)
heatmap_data$y_label <- factor(
  heatmap_labels[heatmap_data$y_index], levels = rev(heatmap_labels)
)
figure_05 <- ggplot(heatmap_data, aes(x_label, y_label, fill = correlation)) +
  geom_tile(colour = "white", linewidth = 0.5) +
  geom_text(
    aes(
      label = sub("^(-?)0\\.", "\\1.", sprintf("%.2f", correlation)),
      colour = abs(correlation) > 0.55
    ),
    size = 2.6
  ) +
  scale_colour_manual(
    values = c("TRUE" = "white", "FALSE" = ink), guide = "none"
  ) +
  scale_fill_gradient2(
    low = "#1b64be", mid = "#efefef", high = "#ec4647",
    midpoint = 0, limits = c(-1, 1), name = "Correlation (r)"
  ) +
  coord_fixed() +
  labs(
    title = "Low cloud has the strongest link to sunset score",
    subtitle = "Pairwise correlations among day score and sunset-time weather variables.",
    x = "Variable", y = "Variable",
    caption = "Source: HPWREN photos, ERA5/Open-Meteo, and SAN visibility; n = 953 days."
  ) +
  theme_sunset() +
  theme(
    axis.text.x = element_text(angle = 45, hjust = 1, vjust = 1),
    panel.grid.major.y = element_blank(),
    legend.position = "inside",
    legend.position.inside = c(0.85, 0.8),
    legend.title = element_text(colour = ink2, size = rel(0.85))
  )
save_figure(figure_05, "figure_05_correlation_heatmap", height = 6.5)

# Figure 6: horizontal score-band shares by season
band_summary <- do.call(rbind, lapply(season_levels, function(s) {
  rows <- analysis$season == s
  do.call(rbind, lapply(band_levels, function(b) {
    data.frame(
      season = factor(s, levels = rev(season_levels)),
      score_band = factor(b, levels = band_levels),
      share = mean(analysis$score_band[rows] == b) * 100
    )
  }))
}))
band_summary <- band_summary[order(band_summary$season, band_summary$score_band), ]
band_summary$label_position <- ave(
  band_summary$share, band_summary$season,
  FUN = function(x) rev(cumsum(rev(x)) - rev(x) / 2)
)
band_summary$label <- ifelse(
  band_summary$share >= 8,
  sprintf("%.0f%%", band_summary$share),
  ""
)
band_summary$text_colour <- ifelse(
  band_summary$score_band %in% c("70 to 79", "80 to 89"), "white", ink
)
figure_06 <- ggplot(band_summary, aes(share, season, fill = score_band)) +
  geom_col(width = 0.58, colour = "white", linewidth = 0.8) +
  geom_text(
    aes(x = label_position, y = season, label = label, colour = text_colour),
    inherit.aes = FALSE, fontface = "bold", size = 3.5
  ) +
  scale_fill_manual(values = band_colors, drop = FALSE) +
  scale_colour_identity() +
  scale_x_continuous(limits = c(0, 100), breaks = seq(0, 100, 20)) +
  labs(
    title = "Good sunsets are a winter and fall product",
    subtitle = "Score-band shares within each season; no day scored 90 or higher.",
    x = "Share of evenings in season (%)", y = "Season",
    caption = "Source: HPWREN photos; n = 953 photographed days."
  ) +
  theme_sunset() +
  theme(
    panel.grid.major.y = element_blank(),
    panel.grid.major.x = element_line(colour = "#e7e7e7", linewidth = 0.3)
  )
save_figure(figure_06, "figure_06_score_band_by_season", height = 4.5)

cat("Six Part 7 ggplot figures written to output/figures/ as PNG and PDF.\n")
