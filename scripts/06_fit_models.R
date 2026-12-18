# BUAN-314 sunset project: Part 8 predictive models
# King runs this script. Both models are ordinary linear regression, fitted and
# judged on all 953 processed days. No split and no automatic variable selection.

source("scripts/figure_style.R")

analysis <- read.csv("data/processed/analysis_daily.csv", stringsAsFactors = FALSE)
photos <- read.csv("data/raw/photos.csv", stringsAsFactors = FALSE)
analysis$date <- as.Date(analysis$date)
photos$date <- as.Date(photos$date)

# Sun-descent angle: elevation drop from sunset to +20 minutes, in degrees.
sunset_elevation <- photos[photos$offset_min == 0, c("date", "sun_elevation_deg")]
plus20_elevation <- photos[photos$offset_min == 20, c("date", "sun_elevation_deg")]
names(sunset_elevation)[2] <- "sun_elevation_sunset"
names(plus20_elevation)[2] <- "sun_elevation_plus_20"
sun_descent <- merge(sunset_elevation, plus20_elevation, by = "date")
sun_descent$sun_descent_deg <-
  sun_descent$sun_elevation_sunset - sun_descent$sun_elevation_plus_20
analysis <- merge(
  analysis,
  sun_descent[, c("date", "sun_descent_deg")],
  by = "date",
  all.x = TRUE
)
analysis <- analysis[order(analysis$date), ]

analysis$temperature_f <- analysis$temperature_2m * 9 / 5 + 32
analysis$beautiful <- as.integer(analysis$day_score_60_30_10 >= 70)
analysis$season <- factor(
  analysis$season,
  levels = c("Winter", "Spring", "Summer", "Fall")
)

predictors <- c(
  "cloud_cover_low", "cloud_cover_high", "relative_humidity_2m",
  "temperature_f", "aerosol_optical_depth", "season", "sun_descent_deg"
)
model_rows <- complete.cases(analysis[, c("day_score_60_30_10", "beautiful", predictors)])
excluded <- analysis[!model_rows, ]
model_data <- analysis[model_rows, ]
stopifnot(nrow(model_data) == 953)

formula_rhs <- paste(predictors, collapse = " + ")
score_model <- lm(as.formula(paste("day_score_60_30_10 ~", formula_rhs)), data = model_data)
beautiful_model <- lm(as.formula(paste("beautiful ~", formula_rhs)), data = model_data)

model_data$score_predicted <- predict(score_model)
model_data$score_residual <- residuals(score_model)
model_data$beautiful_predicted_probability <- predict(beautiful_model)
model_data$beautiful_predicted <- as.integer(model_data$beautiful_predicted_probability >= 0.5)

score_summary <- summary(score_model)
beautiful_summary <- summary(beautiful_model)
score_rmse <- sqrt(mean(model_data$score_residual^2))
confusion <- table(
  actual = factor(model_data$beautiful, levels = c(0, 1)),
  predicted = factor(model_data$beautiful_predicted, levels = c(0, 1))
)
accuracy <- mean(model_data$beautiful == model_data$beautiful_predicted)
majority_accuracy <- max(mean(model_data$beautiful == 0), mean(model_data$beautiful == 1))
outside_probability <- mean(
  model_data$beautiful_predicted_probability < 0 |
    model_data$beautiful_predicted_probability > 1
)

dir.create("output/tables", recursive = TRUE, showWarnings = FALSE)
dir.create("output/figures", recursive = TRUE, showWarnings = FALSE)

coefficients_table <- rbind(
  data.frame(model = "score", term = rownames(score_summary$coefficients),
             score_summary$coefficients, row.names = NULL, check.names = FALSE),
  data.frame(model = "beautiful_lpm", term = rownames(beautiful_summary$coefficients),
             beautiful_summary$coefficients, row.names = NULL, check.names = FALSE)
)
write.csv(coefficients_table, "output/tables/model_coefficients.csv", row.names = FALSE)

performance <- data.frame(
  measure = c(
    "rows_fitted", "rows_excluded_missing", "score_r_squared", "score_rmse",
    "beautiful_r_squared", "beautiful_accuracy", "majority_accuracy",
    "beautiful_share_outside_0_1"
  ),
  value = c(
    nrow(model_data), nrow(excluded), score_summary$r.squared, score_rmse,
    beautiful_summary$r.squared, accuracy, majority_accuracy, outside_probability
  )
)
write.csv(performance, "output/tables/model_performance.csv", row.names = FALSE)
write.csv(as.data.frame(confusion), "output/tables/beautiful_confusion_table.csv", row.names = FALSE)
write.csv(
  model_data[, c(
    "date", "day_score_60_30_10", "score_predicted", "score_residual",
    "beautiful", "beautiful_predicted_probability", "beautiful_predicted"
  )],
  "output/tables/model_predictions.csv",
  row.names = FALSE
)

caption_models <- "Source: HPWREN photos and ERA5/Open-Meteo weather; fitted and judged on n = 953 days."

figure_predicted_actual <- ggplot(
  model_data, aes(score_predicted, day_score_60_30_10)
) +
  geom_abline(intercept = 0, slope = 1, colour = ink, linetype = "dashed", linewidth = 0.4) +
  geom_point(alpha = 0.45, size = 1.1, colour = season_colors[["Winter"]]) +
  labs(
    title = "Predicted versus actual sunset score",
    subtitle = "Dashed line is perfect prediction on the same 953 days used to fit the model.",
    x = "Predicted day score (0 to 100)", y = "Actual day score (0 to 100)",
    caption = caption_models
  ) +
  theme_sunset()
save_figure(figure_predicted_actual, "figure_07_predicted_vs_actual", height = 4.5)

figure_residuals <- ggplot(model_data, aes(score_predicted, score_residual)) +
  geom_hline(yintercept = 0, colour = ink, linetype = "dashed", linewidth = 0.4) +
  geom_point(alpha = 0.45, size = 1.1, colour = season_colors[["Fall"]]) +
  labs(
    title = "Model residuals by predicted score",
    subtitle = "Residual is actual score minus predicted score, on the fitting days.",
    x = "Predicted day score (0 to 100)", y = "Residual (score points)",
    caption = caption_models
  ) +
  theme_sunset()
save_figure(figure_residuals, "figure_08_residuals_vs_predicted", height = 4.5)

model_data$actual_beautiful_label <- factor(
  ifelse(model_data$beautiful == 1, "Actually beautiful (70+)", "Not beautiful (below 70)"),
  levels = c("Not beautiful (below 70)", "Actually beautiful (70+)")
)
set.seed(314)
figure_probability <- ggplot(
  model_data,
  aes(actual_beautiful_label, beautiful_predicted_probability, colour = actual_beautiful_label)
) +
  geom_hline(yintercept = 0.5, colour = ink, linetype = "dashed", linewidth = 0.4) +
  geom_jitter(
    position = position_jitter(width = 0.28, height = 0, seed = 314),
    alpha = 0.4, size = 1.1
  ) +
  scale_colour_manual(values = c(season_colors[["Spring"]], season_colors[["Winter"]]), guide = "none") +
  labs(
    title = "Predicted probability by actual outcome",
    subtitle = "Dashed line is the 0.5 cutoff; predictions can fall outside 0 to 1.",
    x = "Actual outcome", y = "Predicted probability of a beautiful sunset",
    caption = caption_models
  ) +
  theme_sunset()
save_figure(figure_probability, "figure_09_predicted_probability_by_actual", height = 4.5)

cat("Part 8 models fitted on", nrow(model_data), "days; excluded", nrow(excluded), "days.\n")
cat("Score model R-squared:", score_summary$r.squared, "RMSE:", score_rmse, "\n")
cat("Beautiful model R-squared:", beautiful_summary$r.squared, "\n")
cat("Accuracy:", accuracy, "Majority accuracy:", majority_accuracy, "\n")
cat("Share predicted outside 0-1:", outside_probability, "\n")
print(confusion)
print(score_summary)
print(beautiful_summary)

# King-approved scenarios, Dec 17, 2026. All predictor values are within
# the observed ranges; predictions may still fall outside the score/probability scales.
scenarios <- data.frame(
  scenario = c("Pristine winter", "Humid summer marine layer", "Warm fall, high cloud only"),
  cloud_cover_low = c(0, 90, 0),
  cloud_cover_high = c(45, 0, 80),
  relative_humidity_2m = c(45, 92, 60),
  temperature_f = c(68, 64, 76),
  aerosol_optical_depth = c(0.04, 0.22, 0.08),
  season = factor(c("Winter", "Summer", "Fall"), levels = levels(model_data$season)),
  sun_descent_deg = c(3.95, 3.70, 4.15)
)
scenarios$predicted_score <- predict(score_model, newdata = scenarios)
scenarios$predicted_beautiful_probability <- predict(beautiful_model, newdata = scenarios)
write.csv(scenarios, "output/tables/model_scenarios.csv", row.names = FALSE)
print(scenarios)

# King-approved alert threshold, Dec 17, 2026.
alert_threshold <- 0.40
alert <- model_data$beautiful_predicted_probability >= alert_threshold
alert_summary <- data.frame(
  threshold = alert_threshold,
  alerts = sum(alert),
  beautiful_caught = sum(alert & model_data$beautiful == 1),
  false_alarms = sum(alert & model_data$beautiful == 0),
  precision = mean(model_data$beautiful[alert] == 1),
  recall = sum(alert & model_data$beautiful == 1) / sum(model_data$beautiful == 1)
)
write.csv(alert_summary, "output/tables/alert_threshold_summary.csv", row.names = FALSE)
print(alert_summary)
