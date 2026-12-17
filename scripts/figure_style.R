# Shared Part 7 figure style. Base R only.
season_levels <- c("Winter", "Spring", "Summer", "Fall")
season_colors <- c(
  Winter = "#0072B2",
  Spring = "#009E73",
  Summer = "#E69F00",
  Fall = "#D55E00"
)
score_colors <- c(below_70 = "#999999", at_least_70 = "#CC79A7")
cloud_colors <- c(low_cloud_0_10 = "#0072B2", low_cloud_11_50 = "#E69F00", low_cloud_over_50 = "#D55E00")

figure_caption <- "Source: HPWREN Theatre District LLN photos and ERA5/Open-Meteo weather; n = 953 photographed days."

setup_figure <- function() {
  par(
    bg = "white", fg = "#222222", col.axis = "#333333", col.lab = "#222222",
    col.main = "#111111", family = "sans", cex.axis = 0.95, cex.lab = 1.05,
    cex.main = 1.15, las = 1, mar = c(5.2, 5.2, 4.2, 1.2), mgp = c(3.1, 0.8, 0)
  )
}

add_caption <- function(text = figure_caption) {
  mtext(text, side = 1, line = 4.35, adj = 0, cex = 0.72, col = "#555555")
}

save_figure <- function(filename, draw, width = 6.5, height = 4.6) {
  dir.create("output/figures", recursive = TRUE, showWarnings = FALSE)
  png(file.path("output/figures", paste0(filename, ".png")),
      width = width, height = height, units = "in", res = 300, bg = "white")
  setup_figure(); draw(); dev.off()
  pdf(file.path("output/figures", paste0(filename, ".pdf")),
      width = width, height = height, bg = "white")
  setup_figure(); draw(); dev.off()
}
