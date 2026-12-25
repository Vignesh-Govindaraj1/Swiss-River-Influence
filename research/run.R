source("research/river_temperature.R")
result <- evaluate_stations(synthetic_rivers())
metrics <- score_predictions(result$predictions)
cat("Synthetic river-temperature monitoring — fixed chronological calibration\n")
print(result$audit, row.names = FALSE)
print(metrics, row.names = FALSE, digits = 6)
args <- commandArgs(trailingOnly = TRUE)
if (length(args) > 1L) stop("Usage: Rscript research/run.R [output-directory]")
if (length(args) == 1L) {
  dir.create(args[1], showWarnings = FALSE, recursive = TRUE)
  write.csv(result$audit, file.path(args[1], "quality.csv"), row.names = FALSE)
  write.csv(result$predictions, file.path(args[1], "predictions.csv"), row.names = FALSE)
  write.csv(metrics, file.path(args[1], "metrics.csv"), row.names = FALSE)
}
