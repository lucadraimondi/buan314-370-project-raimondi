# BUAN-314 sunset project: Part 7 figure prototypes
# King runs this after scripts/03_clean_join.R and scripts/04_explore_descriptive.R.

source("scripts/figure_style.R")

analysis <- read.csv("data/processed/analysis_daily.csv", stringsAsFactors = FALSE)
analysis$date <- as.Date(analysis$date)
analysis$season <- factor(analysis$season, levels = season_levels)
stopifnot(nrow(analysis) == 953)
score <- analysis$day_score_60_30_10

# Figure 1: distribution
save_figure("figure_01_score_distribution", function() {
  breaks <- seq(0, 90, by = 5)
  counts <- hist(score, breaks = breaks, plot = FALSE)$counts
  colors <- ifelse(breaks[-length(breaks)] >= 70,
                   score_colors["at_least_70"], score_colors["below_70"])
  bars <- barplot(
    counts, names.arg = breaks[-length(breaks)], col = colors, border = "white",
    xlab = "Sunset day score (0-100)", ylab = "Days",
    main = "Sunsets cluster as dull or good, with a thin middle"
  )
  # Barplot x positions are not score units: place the line at the left
  # edge of the 70-74 bin, where the bar color changes.
  cutoff_x <- bars[breaks[-length(breaks)] == 70] - 0.5
  abline(v = cutoff_x, lty = 2, lwd = 2)
  text(cutoff_x + 0.2, max(counts) * 0.94, "Beautiful\ncutoff = 70", adj = 0)
  grid(nx = NA, ny = NULL, col = "#E5E5E5")
  add_caption()
})

# Figure 2: season boxplots with individual days
save_figure("figure_02_score_by_season", function() {
  boxplot(
    score ~ analysis$season, col = season_colors, border = "#333333",
    xlab = "Season", ylab = "Sunset day score (0-100)",
    main = "Winter and fall sunsets beat spring and summer", ylim = c(0, 95)
  )
  set.seed(314)
  points(
    jitter(as.integer(analysis$season), amount = 0.16), score,
    pch = 16, cex = 0.35, col = adjustcolor("#222222", alpha.f = 0.18)
  )
  abline(h = 70, lty = 2, lwd = 1.5)
  medians <- tapply(score, analysis$season, median)
  text(1:4, medians + 4, sprintf("median %.1f", medians), cex = 0.85)
  grid(nx = NA, ny = NULL, col = "#E5E5E5")
  add_caption()
})

# Figure 3: winning frame
save_figure("figure_03_winning_frame", function() {
  frame_vars <- c("score_minus_5", "score_sunset", "score_plus_10", "score_plus_20")
  complete <- analysis[complete.cases(analysis[, frame_vars]), ]
  winners <- max.col(complete[, frame_vars], ties.method = "first")
  shares <- tabulate(winners, nbins = 4) / nrow(complete) * 100
  bars <- barplot(
    shares, names.arg = c("-5 min", "Sunset", "+10 min", "+20 min"),
    col = c("#999999", "#E69F00", "#56B4E9", "#CC79A7"), border = "white",
    xlab = "Frame relative to sunset", ylab = "Days when frame scored highest (%)",
    main = "The glow usually peaks 20 minutes after sunset", ylim = c(0, 58)
  )
  text(bars, shares + 1.5, sprintf("%.1f%%", shares))
  grid(nx = NA, ny = NULL, col = "#E5E5E5")
  add_caption("Source: HPWREN Theatre District LLN photos; n = 951 days with all four frames.")
})

# Figure 4: low cloud, score, and season
save_figure("figure_04_low_cloud_score_season", function() {
  plot(
    analysis$cloud_cover_low, score, pch = 16, cex = 0.55,
    col = adjustcolor(season_colors[as.character(analysis$season)], alpha.f = 0.48),
    xlab = "Low cloud cover at sunset (%)", ylab = "Sunset day score (0-100)",
    main = "Low cloud blocks the sunset in every season", ylim = c(0, 95)
  )
  lines(lowess(analysis$cloud_cover_low, score, f = 0.35), lwd = 3, col = "#111111")
  abline(h = 70, lty = 2)
  legend("topright", legend = season_levels, col = season_colors, pch = 16,
         bty = "n", title = "Season")
  grid(col = "#E5E5E5")
  add_caption()
})

# Figure 5: temperature within season, colored by low-cloud amount
save_figure("figure_05_temperature_within_season", function() {
  par(mfrow = c(2, 2), mar = c(3.7, 3.9, 2.4, 0.7), oma = c(2.0, 0, 3.6, 0), mgp = c(2.2, 0.7, 0))
  cloud_group <- cut(
    analysis$cloud_cover_low, breaks = c(-Inf, 10, 50, Inf),
    labels = names(cloud_colors)
  )
  for (s in season_levels) {
    rows <- analysis$season == s
    plot(
      analysis$temperature_2m[rows] * 9 / 5 + 32, score[rows], pch = 16, cex = 0.55,
      col = adjustcolor(cloud_colors[as.character(cloud_group[rows])], alpha.f = 0.55),
      xlab = "Temperature at sunset (F)", ylab = "Day score",
      main = s, ylim = c(0, 95)
    )
    lines(lowess(analysis$temperature_2m[rows] * 9 / 5 + 32, score[rows], f = 0.45),
          lwd = 2.5, col = "#111111")
    abline(h = 70, lty = 2)
    grid(col = "#E5E5E5")
  }
  par(fig = c(0, 1, 0, 1), new = TRUE, mar = c(0, 0, 0, 0))
  plot.new()
  legend("top", legend = c("Low cloud 0-10%", "Low cloud 11-50%", "Low cloud over 50%"),
         col = cloud_colors, pch = 16, bty = "n", cex = 0.78, horiz = TRUE, inset = c(0, 0.045))
  mtext("Warmer evenings score higher within every season", outer = TRUE,
        cex = 1.15, font = 2, line = 0.4)
  mtext(figure_caption, outer = TRUE, side = 1, adj = 0, cex = 0.72, col = "#555555")
}, height = 5.8)

# Figure 6: correlation heat map
save_figure("figure_06_correlation_heatmap", function() {
  vars <- c("day_score_60_30_10", "cloud_cover", "cloud_cover_low", "cloud_cover_mid",
            "cloud_cover_high", "relative_humidity_2m", "dew_point_2m",
            "temperature_2m", "pressure_3h_change", "wind_speed_10m",
            "visibility_miles_san", "pm2_5", "aerosol_optical_depth")
  labels <- c("Day score", "Cloud total", "Cloud low", "Cloud mid", "Cloud high",
              "Humidity", "Dew point", "Temperature", "Pressure change", "Wind",
              "Visibility", "PM2.5", "Aerosol depth")
  mat <- cor(analysis[, vars], use = "pairwise.complete.obs")
  par(mar = c(8, 8, 4.2, 1.2))
  image(
    x = seq_len(ncol(mat)), y = seq_len(nrow(mat)),
    z = t(mat[nrow(mat):1, ]),
    col = colorRampPalette(c("#2166ac", "white", "#b2182b"))(101),
    zlim = c(-1, 1), axes = FALSE, xlab = "", ylab = "",
    main = "Low cloud is the strongest weather signal"
  )
  axis(1, at = seq_len(ncol(mat)), labels = labels, las = 2, cex.axis = 0.78)
  axis(2, at = seq_len(nrow(mat)), labels = rev(labels), las = 2, cex.axis = 0.78)
  for (i in seq_len(nrow(mat))) {
    for (j in seq_len(ncol(mat))) {
      text(j, nrow(mat) - i + 1, sprintf("%.2f", mat[i, j]), cex = 0.58)
    }
  }
  mtext(figure_caption, side = 1, line = 6.7, adj = 0, cex = 0.72, col = "#555555")
}, height = 5.8)

# Figure 7: score bands by season
save_figure("figure_07_score_band_by_season", function() {
  par(mar = c(5.2, 5.2, 4.2, 8.2), xpd = TRUE)
  band <- cut(
    score, breaks = c(-Inf, 15, 60, 70, 80, Inf),
    labels = c("Dull <15", "Muted 15-59", "Okay 60-69", "Good 70-79", "Excellent 80+"),
    right = FALSE
  )
  shares <- prop.table(table(band, analysis$season), margin = 2) * 100
  barplot(
    shares, col = c("#666666", "#BBBBBB", "#E69F00", "#CC79A7", "#7B3294"),
    border = "white", xlab = "Season", ylab = "Share of days (%)",
    main = "Good sunsets are a winter and fall product",
    legend.text = rownames(shares),
    args.legend = list(x = 4.65, y = 100, bty = "n", cex = 0.78)
  )
  add_caption()
})

cat("Part 7 figures written to output/figures/ as PNG and PDF.\n")
cat("Figures: distribution, season, winning frame, low cloud, temperature, correlation, score bands.\n")
