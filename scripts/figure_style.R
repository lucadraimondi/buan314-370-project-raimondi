# Shared Part 7 figure style: ggplot2.
if (!requireNamespace("ggplot2", quietly = TRUE)) {
  stop("Install ggplot2 first: install.packages('ggplot2')")
}
library(ggplot2)

ink <- "#191919"
ink2 <- "#666666"
season_levels <- c("Winter", "Spring", "Summer", "Fall")
season_colors <- c(
  Winter = "#1757ac", Spring = "#00a888",
  Summer = "#d99a00", Fall = "#b8336a"
)
band_levels <- c("Below 60", "60 to 69", "70 to 79", "80 to 89")
band_colors <- c(
  "Below 60" = "#d9d9d9", "60 to 69" = "#f0a060",
  "70 to 79" = "#d9661c", "80 to 89" = "#a9430a"
)
cloud_levels <- c("Low cloud 0 to 10%", "Low cloud 11 to 50%", "Low cloud over 50%")
cloud_colors <- c(
  "Low cloud 0 to 10%" = "#84b9f3",
  "Low cloud 11 to 50%" = "#2370cd",
  "Low cloud over 50%" = "#0e3d7e"
)
beautiful_color <- "#d9661c"

theme_sunset <- function(base = 12) {
  theme_minimal(base_size = base, base_family = "sans") +
    theme(
      plot.background = element_rect(fill = "white", colour = NA),
      panel.background = element_rect(fill = "white", colour = NA),
      panel.grid.minor = element_blank(),
      panel.grid.major.x = element_blank(),
      panel.grid.major.y = element_line(colour = "#e7e7e7", linewidth = 0.3),
      axis.line.x = element_line(colour = "#c2c2c2", linewidth = 0.4),
      axis.text = element_text(colour = ink2, size = rel(0.85)),
      axis.title = element_text(colour = ink2, size = rel(0.9)),
      plot.title = element_text(
        colour = ink, face = "bold", size = rel(1.25), margin = margin(b = 4)
      ),
      plot.subtitle = element_text(
        colour = ink2, size = rel(0.95), margin = margin(b = 10)
      ),
      plot.caption = element_text(
        colour = ink2, size = rel(0.75), hjust = 0, margin = margin(t = 10)
      ),
      plot.title.position = "plot",
      plot.caption.position = "plot",
      legend.position = "top",
      legend.justification = "left",
      legend.title = element_blank(),
      legend.text = element_text(colour = ink2, size = rel(0.85)),
      legend.key.size = unit(0.8, "lines"),
      legend.margin = margin(0, 0, 4, 0),
      strip.text = element_text(colour = ink, face = "bold", hjust = 0),
      panel.spacing = unit(14, "pt"),
      plot.margin = margin(12, 16, 10, 12)
    )
}

save_figure <- function(plot, filename, height = 4) {
  dir.create("output/figures", recursive = TRUE, showWarnings = FALSE)
  ggsave(
    file.path("output/figures", paste0(filename, ".png")), plot,
    width = 6.5, height = height, dpi = 300, bg = "white"
  )
  ggsave(
    file.path("output/figures", paste0(filename, ".pdf")), plot,
    width = 6.5, height = height, bg = "white", device = cairo_pdf
  )
}
