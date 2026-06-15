library(forecast)
library(zoo)
library(dplyr)

weather_data <- read.csv('filtered_weather_data.csv', header = TRUE, sep = ',')
weather_data$precip <- zoo::na.approx(weather_data$precip)
weather_data$humidity <- zoo::na.approx(weather_data$humidity)
weather_data$datetime <- as.Date(weather_data$datetime, format = "%d-%m-%Y")

cities <- unique(weather_data$name)

forecast_city_weather <- function(city_name) {
  cat("Forecasting for", city_name, "\n")
  
  city_data <- weather_data %>%
    filter(name == city_name) %>%
    select(datetime, precip, humidity)
  
  precip_ts <- ts(city_data$precip, frequency = 365)
  
  precip_model <- auto.arima(precip_ts)
  precip_forecast <- forecast(precip_model, h = 5 * 365)  
  
  humidity_ts <- ts(city_data$humidity, frequency = 5 * 365)
  
  humidity_model <- auto.arima(humidity_ts)
  humidity_forecast <- forecast(humidity_model, h =  5 * 365)  
  
  years_seq <- seq(min(city_data$datetime), max(city_data$datetime), by = "5 years")
  
  plot(precip_forecast, main = paste("Precipitation Forecast for", city_name),
       xaxt = "n", xlab = "Date")
  axis(1, at = seq(1, length(precip_forecast$mean), by = 365 * 5), 
       labels = format(years_seq, "%Y"))
  
  plot(humidity_forecast, main = paste("Humidity Forecast for", city_name),
       xaxt = "n", xlab = "Date")
  axis(1, at = seq(1, length(humidity_forecast$mean), by = 365 * 5), 
       labels = format(years_seq, "%Y"))
  
  cat("Forecasting for", city_name, "completed.\n\n")
}

for (city_name in cities) {
  forecast_city_weather(city_name)
}
