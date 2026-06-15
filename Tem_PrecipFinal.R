
library(forecast)
library(zoo)
library(dplyr)


weather_data <- read.csv('filtered_weather_data.csv', header = TRUE, sep = ',')
weather_data$temp <- zoo::na.approx(weather_data$temp)
weather_data$precip <- zoo::na.approx(weather_data$precip)
weather_data$humidity <- zoo::na.approx(weather_data$humidity)

# Convert date column to Date object
weather_data$datetime <- as.Date(weather_data$datetime, format = "%d-%m-%Y")


cities <- unique(weather_data$name)

forecast_city_weather <- function(city_name) {
  cat("Forecasting for", city_name, "\n")
  
  city_data <- weather_data %>%
    filter(name == city_name) %>%
    select(datetime, temp, precip, humidity)
  temp_ts <- ts(city_data$temp, frequency = 365)
  temp_decomposed <- decompose(temp_ts, type = "additive")
  temp_model <- auto.arima(temp_decomposed$seasonal)
  temp_forecast <- forecast(temp_model, h = 365)  
  precip_ts <- ts(city_data$precip, frequency = 365)
  
  precip_model <- auto.arima(precip_ts)
  precip_forecast <- forecast(precip_model, h = 15 * 365)  
  
  plot(temp_forecast, main = paste("Temperature Forecast for", city_name),
       xaxt = "n", xlab = "Date")
  axis(1, at = seq(1, length(temp_forecast$mean), by = 365))
  
  plot(precip_forecast, main = paste("Precipitation Forecast for", city_name),
       xaxt = "n", xlab = "Date")
  axis(1, at = seq(1, length(precip_forecast$mean), by = 365))
  
  cat("Forecasting for", city_name, "completed.\n\n")
}


for (city_name in cities) {
  forecast_city_weather(city_name)
}
