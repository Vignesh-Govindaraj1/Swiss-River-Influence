library(forecast)
library(zoo)
library(dplyr)
library(ggplot2)
library(lubridate)

weather_data <- read.csv('filtered_weather_data.csv', header = TRUE, sep = ',')
weather_data$precip <- zoo::na.approx(weather_data$precip)
weather_data$humidity <- zoo::na.approx(weather_data$humidity)
weather_data$datetime <- as.Date(weather_data$datetime, format = "%d-%m-%Y")

cities_to_forecast <- c("lucerne", "Basel")

forecast_city_weather <- function(city_name) {
  
  cat("Forecasting for", city_name, "\n")
  
  city_data <- weather_data %>%
    filter(name == city_name) %>%
    select(datetime, precip, humidity)
  
  precip_ts <- ts(city_data$precip, frequency = 365)
  precip_model <- auto.arima(precip_ts)
  precip_forecast <- forecast(precip_model, h = 365)
  
  humidity_ts <- ts(city_data$humidity, frequency = 365)
  humidity_model <- auto.arima(humidity_ts)
  humidity_forecast <- forecast(humidity_model, h = 365)
  
  # Calculate the number of years in the forecast
  num_years <- length(precip_forecast$mean) / 365
  
  # Create a sequence of years
  years_seq <- ifelse(as.logical(max(city_data$datetime) == Sys.Date()),
                      seq.Date(Sys.Date(), by = "1 year", length.out = num_years),
                      seq.Date(max(city_data$datetime) + years(1), by = "1 year", length.out = num_years))
  
  # Create a data frame for the forecast
  forecast_df <- data.frame(datetime = rep(years_seq, each = 365),
                            precip_forecast = precip_forecast$mean,
                            humidity_forecast = humidity_forecast$mean)
  
  # Plot the forecast using ggplot2
  ggplot(forecast_df, aes(x = datetime, y = precip_forecast)) +
    geom_smooth(method = "loess", linetype = "solid", color = "blue") +
    xlab("Year") +
    ylab("Precipitation (mm)") +
    ggtitle(paste("Precipitation Forecast for", city_name))
  
  ggplot(forecast_df, aes(x = datetime, y = humidity_forecast)) +
    geom_smooth(method = "loess", linetype = "solid", color = "red") +
    xlab("Year") +
    ylab("Humidity (%)") +
    ggtitle(paste("Humidity Forecast for", city_name))
  
  cat("Forecasting for", city_name, "completed.\n\n")
}

for (city_name in cities_to_forecast) {
  forecast_city_weather(city_name)
}
