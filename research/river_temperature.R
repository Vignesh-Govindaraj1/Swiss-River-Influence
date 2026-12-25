# Independent synthetic river-monitoring demonstration; no observed station data.

synthetic_rivers <- function(seed = 42L) {
  set.seed(seed, kind = "Mersenne-Twister", normal.kind = "Inversion",
           sample.kind = "Rejection")
  dates <- seq(as.Date("2021-01-01"), as.Date("2023-12-31"), by = "day")
  n <- length(dates)
  season <- sin(2 * pi * (as.integer(format(dates, "%j")) - 105) / 365.25)
  stations <- lapply(c("DEMO_A", "DEMO_B"), function(station) {
    base_flow <- if (station == "DEMO_A") 12 else 28
    air <- 9 + 10 * season + rnorm(n, sd = 2.5)
    rain <- ifelse(runif(n) < 0.28, rgamma(n, shape = 1.5, scale = 5), 0)
    flow <- water <- numeric(n)
    flow[1] <- base_flow
    water[1] <- 5
    for (i in 2:n) {
      flow[i] <- max(0.1, 0.87 * flow[i - 1] + 0.13 * base_flow +
                      0.6 * rain[i] + rnorm(1, sd = 0.8))
      water[i] <- max(0, 0.72 * water[i - 1] +
                        0.23 * max(0, air[i - 1]) + 0.05 * 8 -
                        0.035 * rain[i - 1] -
                        0.012 * (flow[i - 1] - base_flow) + rnorm(1, sd = 0.6))
    }
    data <- data.frame(station = station, date = dates, water_c = water,
                       air_c = air, rain_mm = rain, flow_m3s = flow)
    # Inject declared measurement gaps; missing rain is not interpreted as zero.
    data$air_c[c(80, 370, 750)] <- NA_real_
    data$water_c[c(120, 420, 820)] <- NA_real_
    data$rain_mm[c(180, 880)] <- NA_real_
    data$flow_m3s[c(280, 980)] <- NA_real_
    if (station == "DEMO_B") data <- data[-c(100, 500, 1010), ]
    data
  })
  do.call(rbind, stations)
}

validate_observations <- function(data) {
  columns <- c("station", "date", "water_c", "air_c", "rain_mm", "flow_m3s")
  if (!is.data.frame(data) || !all(columns %in% names(data)) ||
      nrow(data) < 1L || !is.character(data$station) ||
      anyNA(data$station) || any(!nzchar(trimws(data$station))) ||
      !inherits(data$date, "Date") || anyNA(data$date) ||
      anyDuplicated(data[c("station", "date")])) {
    stop("Expected unique station/date observations with valid identifiers and Dates")
  }
  for (column in columns[-c(1, 2)]) {
    values <- data[[column]]
    if (!is.numeric(values) || any(is.nan(values)) ||
        any(is.infinite(values))) stop(paste("Invalid measurement:", column))
  }
  # Illustrative contract for this freshwater simulation, not regulatory limits.
  if (any(data$water_c < 0 | data$water_c > 40, na.rm = TRUE) ||
      any(data$air_c < -60 | data$air_c > 60, na.rm = TRUE) ||
      any(data$rain_mm < 0 | data$flow_m3s < 0, na.rm = TRUE)) {
    stop("Measurements outside the synthetic physical contract")
  }
  invisible(TRUE)
}

station_design <- function(data) {
  validate_observations(data)
  if (length(unique(data$station)) != 1L) stop("One station required")
  calendar <- seq(min(data$date), max(data$date), by = "day")
  if (length(calendar) < 2L) stop("At least two calendar days required")
  lookup <- match(calendar, data$date)
  # Reindex before lagging: a missing calendar day must not become yesterday.
  water <- data$water_c[lookup]
  air <- data$air_c[lookup]
  rain <- data$rain_mm[lookup]
  flow <- data$flow_m3s[lookup]
  target <- 2:length(calendar)
  origin <- target - 1L
  phase <- 2 * pi * as.integer(format(calendar[target], "%j")) / 365.25
  design <- data.frame(
    station = data$station[1], target_date = calendar[target],
    origin_date = calendar[origin], actual = water[target],
    lag_water = water[origin], lag_air = air[origin], lag_rain = rain[origin],
    lag_flow = flow[origin], season_sin = sin(phase), season_cos = cos(phase)
  )
  design$eligible <- complete.cases(design)
  audit <- data.frame(
    station = data$station[1], input_rows = nrow(data),
    calendar_days = length(calendar), missing_dates = sum(is.na(lookup)),
    missing_water = sum(is.na(data$water_c)), missing_air = sum(is.na(data$air_c)),
    missing_rain = sum(is.na(data$rain_mm)), missing_flow = sum(is.na(data$flow_m3s))
  )
  list(design = design, audit = audit)
}

evaluate_stations <- function(data, cutoff = as.Date("2022-12-31")) {
  validate_observations(data)
  if (!inherits(cutoff, "Date") || length(cutoff) != 1L || is.na(cutoff)) {
    stop("cutoff must be one valid Date")
  }
  results <- lapply(sort(unique(data$station)), function(id) {
    prepared <- station_design(data[data$station == id, , drop = FALSE])
    design <- prepared$design
    train <- design[design$target_date <= cutoff & design$eligible, ]
    test_period <- design[design$target_date > cutoff, ]
    test <- test_period[test_period$eligible, ]
    if (nrow(train) < 30L || !nrow(test)) stop(paste("Insufficient data:", id))
    seasonal <- lm(actual ~ lag_water + season_sin + season_cos, data = train)
    weather <- lm(actual ~ lag_water + season_sin + season_cos +
                    lag_air + lag_rain + lag_flow, data = train)
    if (seasonal$rank != 4L || weather$rank != 7L) {
      stop(paste("Rank-deficient training model:", id))
    }
    # Fixed calibration; observed prior-day inputs update, model coefficients do not.
    predictions <- data.frame(
      station = id, target_date = test$target_date, origin_date = test$origin_date,
      train_end = max(train$target_date), actual = test$actual,
      persistence = test$lag_water,
      seasonal_ar = pmax(0, as.numeric(predict(seasonal, newdata = test))),
      weather_ar = pmax(0, as.numeric(predict(weather, newdata = test)))
    )
    audit <- cbind(prepared$audit, train_rows = nrow(train),
                   test_candidates = nrow(test_period), test_scored = nrow(test))
    list(predictions = predictions, audit = audit)
  })
  list(predictions = do.call(rbind, lapply(results, function(x) x$predictions)),
       audit = do.call(rbind, lapply(results, function(x) x$audit)))
}

score_predictions <- function(predictions) {
  models <- c("persistence", "seasonal_ar", "weather_ar")
  if (!nrow(predictions) || !all(c("station", "actual", models) %in% names(predictions))) {
    stop("Expected non-empty prediction table")
  }
  rows <- lapply(sort(unique(predictions$station)), function(id) {
    subset <- predictions[predictions$station == id, ]
    do.call(rbind, lapply(models, function(model) {
      error <- subset[[model]] - subset$actual
      if (any(!is.finite(error))) stop("Non-finite error")
      data.frame(station = id, model = model, observations = length(error),
                 mae_c = mean(abs(error)), rmse_c = sqrt(mean(error^2)))
    }))
  })
  do.call(rbind, rows)
}
