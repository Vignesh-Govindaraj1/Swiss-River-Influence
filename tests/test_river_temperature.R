source("research/river_temperature.R")
check <- function(name, body) {
  body()
  cat("PASS:", name, "\n")
}
expect_error <- function(expr) {
  failed <- tryCatch({ force(expr); FALSE }, error = function(e) TRUE)
  stopifnot(failed)
}
fixture <- synthetic_rivers()

check("deterministic station fixture", function() {
  stopifnot(identical(fixture, synthetic_rivers()), nrow(fixture) == 2187L)
  stopifnot(identical(sort(unique(fixture$station)), c("DEMO_A", "DEMO_B")))
})

check("missing dates never compress lagged inputs", function() {
  data <- fixture[fixture$station == "DEMO_B", ]
  prepared <- station_design(data)
  gap <- as.Date("2021-01-01") + 99
  stopifnot(prepared$audit$missing_dates == 3,
            !prepared$design$eligible[prepared$design$target_date == gap],
            !prepared$design$eligible[prepared$design$target_date == gap + 1])
  stopifnot(all(prepared$design$target_date - prepared$design$origin_date == 1))
})

check("missing measurements are not imputed", function() {
  data <- fixture[fixture$station == "DEMO_A", ]
  design <- station_design(data)$design
  gap <- as.Date("2021-01-01") + 79
  stopifnot(!design$eligible[design$target_date == gap + 1],
            is.na(design$lag_air[design$target_date == gap + 1]))
  rain_gap <- as.Date("2021-01-01") + 179
  stopifnot(is.na(design$lag_rain[design$target_date == rain_gap + 1]))
})

check("holdout boundaries and common coverage", function() {
  result <- evaluate_stations(fixture)
  p <- result$predictions
  stopifnot(all(p$train_end <= as.Date("2022-12-31")),
            all(p$target_date > as.Date("2022-12-31")),
            all(p$origin_date + 1 == p$target_date),
            all(result$audit$test_candidates == 365),
            all(result$audit$test_scored < result$audit$test_candidates))
  counts <- table(p$station)
  stopifnot(all(as.integer(counts) == result$audit$test_scored))
})

check("future data cannot affect the first forecast", function() {
  before <- evaluate_stations(fixture)$predictions
  changed <- fixture
  future <- changed$date >= as.Date("2023-01-01")
  changed$water_c[future] <- 20
  changed$air_c[future] <- 25
  changed$rain_mm[future] <- 50
  changed$flow_m3s[future] <- 100
  after <- evaluate_stations(changed)$predictions
  cols <- c("station", "persistence", "seasonal_ar", "weather_ar")
  first_before <- before[before$target_date == as.Date("2023-01-01"), cols]
  first_after <- after[after$target_date == as.Date("2023-01-01"), cols]
  rownames(first_before) <- rownames(first_after) <- NULL
  stopifnot(isTRUE(all.equal(first_before, first_after)))
})

check("station isolation and row-order invariance", function() {
  before <- evaluate_stations(fixture)$predictions
  changed <- fixture
  other <- changed$station == "DEMO_B"
  changed$water_c[other] <- pmin(40, changed$water_c[other] + 5)
  after <- evaluate_stations(changed)$predictions
  stopifnot(identical(before[before$station == "DEMO_A", ],
                      after[after$station == "DEMO_A", ]))
  reversed <- evaluate_stations(fixture[nrow(fixture):1, ])$predictions
  stopifnot(identical(before, reversed))
})

check("duplicate and invalid data rejected", function() {
  expect_error(validate_observations(rbind(fixture, fixture[1, ])))
  bad <- fixture
  bad$rain_mm[1] <- -1
  expect_error(validate_observations(bad))
  bad <- fixture
  bad$water_c[1] <- Inf
  expect_error(validate_observations(bad))
  expect_error(evaluate_stations(fixture, as.Date("2025-01-01")))
})

check("metrics match known residuals", function() {
  p <- data.frame(station = "X", actual = c(1, 3), persistence = c(1, 1),
                  seasonal_ar = c(2, 2), weather_ar = c(1, 3))
  m <- score_predictions(p)
  stopifnot(all(m$observations == 2),
            isTRUE(all.equal(m$mae_c, c(1, 1, 0))),
            isTRUE(all.equal(m$rmse_c, c(sqrt(2), 1, 0))))
})

check("reproducible finite predictions", function() {
  a <- evaluate_stations(fixture)
  b <- evaluate_stations(synthetic_rivers())
  stopifnot(identical(a, b), all(is.finite(score_predictions(a$predictions)$rmse_c)),
            all(a$predictions$weather_ar >= 0))
})
cat("9 checks passed\n")
