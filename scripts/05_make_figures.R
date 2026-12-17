# BUAN-314 sunset project: Part 7 figures, ggplot2 redesign
# Design consultation with Claude, Dec 16, 2026. King runs this script.

source("scripts/figure_style.R")

analysis <- read.csv("data/processed/analysis_daily.csv", stringsAsFactors = FALSE)
analysis$date <- as.Date(analysis$date)
analysis$season <- factor(analysis$season, levels = season_levels)
analysis$temperature_f <- analysis$temperature_2m * 9 / 5 + 32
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
    "text", x = 71, y = 285, label = "Beautiful (70+)",
    hjust = 0, colour = ink, size = 3.4
  ) +
  annotate(
    "text", x = 79, y = 225,
    label = sprintf("%.1f%% of evenings\n(%d of 953)", beautiful_share, beautiful_n),
    colour = ink, size = 3.6, lineheight = 1.05
  ) +
  scale_fill_manual(values = band_colors, drop = FALSE) +
  scale_x_continuous(breaks = seq(0, 90, 10)) +
  coord_cartesian(xlim = c(0, 92)) +
  labs(
    title = "Sunsets cluster as dull or good, with a thin middle",
    subtitle = "Day score, 0 to 100, one point per evening. No day scored 90 or higher.",
    x = "Day score (0 to 100)", y = "Evenings",
    caption = "Source: HPWREN photos; n = 953 photographed days."
  ) +
  theme_sunset()
save_figure(figure_01, "figure_01_score_distribution")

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
  geom_jitter(width = 0.25, height = 0, alpha = 0.38, size = 1.3) +
  geom_text(
    data = season_summary,
    aes(season, 97, label = sprintf("%.0f%% at 70+", share_beautiful)),
    inherit.aes = FALSE, colour = ink, fontface = "bold", size = 3.8
  ) +
  annotate(
    "text", x = 4.45, y = 73, label = "Beautiful (70+)",
    hjust = 1, colour = ink, size = 3.1
  ) +
  scale_colour_manual(values = season_colors, guide = "none") +
  scale_x_discrete(labels = season_labels) +
  scale_y_continuous(limits = c(0, 102), breaks = seq(0, 100, 20)) +
  labs(
    title = "Winter and fall produce the most beautiful sunsets",
    subtitle = "Each dot is one evening; labels show the share scoring at least 70.",
    x = NULL, y = "Day score (0 to 100)",
    caption = "Source: HPWREN photos; n = 953 photographed days."
  ) +
  theme_sunset()
save_figure(figure_02, "figure_02_score_by_season")

# Figure 3: winning frame
frame_vars <- c("score_minus_5", "score_sunset", "score_plus_10", "score_plus_20")
frame_labels <- c("-5 min", "Sunset", "+10 min", "+20 min")
complete_frames <- analysis[complete.cases(analysis[, frame_vars]), ]
winning_frame <- max.col(complete_frames[, frame_vars], ties.method = "first")
frame_summary <- data.frame(
  frame = factor(frame_labels, levels = rev(frame_labels)),
  share = tabulate(winning_frame, nbins = 4) / nrow(complete_frames) * 100
)
frame_summary$highlight <- frame_summary$share == max(frame_summary$share)
figure_03 <- ggplot(frame_summary, aes(share, frame, fill = highlight)) +
  geom_col(width = 0.58) +
  geom_text(
    aes(label = sprintf("%.1f%%", share)),
    hjust = -0.12, colour = ink, size = 3.8
  ) +
  scale_fill_manual(values = c("FALSE" = "#bdbdbd", "TRUE" = beautiful_color),
                    guide = "none") +
  scale_x_continuous(limits = c(0, 58), breaks = NULL) +
  labs(
    title = "The glow usually peaks 20 minutes after sunset",
    subtitle = "Share of days when each frame scored highest; -5 is not in the day score.",
    x = NULL, y = NULL,
    caption = "Source: HPWREN photos; n = 951 days with all four frames."
  ) +
  theme_sunset() +
  theme(panel.grid.major.y = element_blank(), axis.line.x = element_blank())
save_figure(figure_03, "figure_03_winning_frame")

# Figure 4: low cloud by season, with all evenings behind each panel
background <- analysis
background$season <- NULL
figure_04 <- ggplot(analysis, aes(cloud_cover_low, day_score_60_30_10)) +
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
  scale_y_continuous(breaks = c(0, 25, 50, 75)) +
  coord_cartesian(ylim = c(0, 95)) +
  labs(
    title = "Low cloud blocks the sunset in every season",
    subtitle = "Gray dots are all evenings; colored dots and lines show each season.",
    x = "Low cloud cover at sunset (%)", y = "Day score (0 to 100)",
    caption = caption_953
  ) +
  theme_sunset()
save_figure(figure_04, "figure_04_low_cloud_score_season", height = 4.8)

# Figure 5: temperature in Fahrenheit by season and low-cloud group
figure_05 <- ggplot(
  analysis,
  aes(temperature_f, day_score_60_30_10, colour = low_cloud_group)
) +
  geom_point(alpha = 0.38, size = 1) +
  geom_smooth(method = "lm", se = FALSE, linewidth = 0.7) +
  geom_hline(yintercept = 70, colour = ink, linetype = "dashed", linewidth = 0.35) +
  facet_wrap(~season, nrow = 2) +
  scale_colour_manual(values = cloud_colors) +
  scale_y_continuous(breaks = c(0, 25, 50, 75)) +
  coord_cartesian(ylim = c(0, 95)) +
  labs(
    title = "Warmer evenings score higher within every season",
    subtitle = "Lines are fitted separately for each low-cloud group.",
    x = "Temperature at sunset (F)", y = "Day score (0 to 100)",
    caption = caption_953
  ) +
  theme_sunset()
save_figure(figure_05, "figure_05_temperature_within_season", height = 4.8)

# Figure 6: overall versus within-season correlations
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
figure_06 <- ggplot(correlation_summary, aes(y = label)) +
  geom_vline(xintercept = 0, colour = ink, linewidth = 0.4) +
  geom_segment(
    aes(x = overall, xend = within, yend = label),
    colour = "#c9c9c9", linewidth = 0.8
  ) +
  geom_point(aes(x = overall, colour = "Overall"), size = 2.8) +
  geom_point(
    aes(x = within, colour = "Average within season"),
    shape = 21, fill = "white", size = 2.8, stroke = 0.8
  ) +
  geom_text(
    aes(
      x = overall + ifelse(overall >= 0, 0.025, -0.025),
      label = sprintf("%.2f", overall),
      hjust = ifelse(overall >= 0, 0, 1)
    ),
    colour = ink, size = 3.1
  ) +
  scale_colour_manual(values = c(
    "Overall" = beautiful_color,
    "Average within season" = ink
  )) +
  scale_x_continuous(limits = c(-0.62, 0.48), breaks = seq(-0.6, 0.4, 0.2)) +
  labs(
    title = "Low cloud is the strongest weather signal",
    subtitle = "Orange dots are overall correlations; hollow dots average within-season correlations.",
    x = "Correlation with day score", y = NULL,
    caption = "Source: HPWREN photos, ERA5/Open-Meteo, and SAN visibility; n = 953 days."
  ) +
  theme_sunset() +
  theme(
    panel.grid.major.y = element_blank(),
    panel.grid.major.x = element_line(colour = "#e7e7e7", linewidth = 0.3)
  )
save_figure(figure_06, "figure_06_correlation_summary", height = 4.8)

# Figure 7: horizontal score-band shares by season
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
  FUN = function(x) cumsum(x) - x / 2
)
band_summary$label <- ifelse(
  band_summary$share >= 8,
  sprintf("%.0f%%", band_summary$share),
  ""
)
band_summary$text_colour <- ifelse(
  band_summary$score_band %in% c("70-79", "80-89"), "white", ink
)
figure_07 <- ggplot(band_summary, aes(share, season, fill = score_band)) +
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
    x = "Share of evenings (%)", y = NULL,
    caption = "Source: HPWREN photos; n = 953 photographed days."
  ) +
  theme_sunset() +
  theme(
    panel.grid.major.y = element_blank(),
    panel.grid.major.x = element_line(colour = "#e7e7e7", linewidth = 0.3)
  )
save_figure(figure_07, "figure_07_score_band_by_season")

cat("Part 7 ggplot figures written to output/figures/ as PNG and PDF.\n")
