# Load required libraries
library(forecast)
library(zoo)
library(dplyr)

# Load your CSV dataset (replace 'your_dataset.csv' with the actual file path)
weather_data <- read.csv('filtered_weather_data.csv', header = TRUE, sep = ',')
weather_data$temp <- zoo::na.approx(weather_data$temp)
weather_data$precip <- zoo::na.approx(weather_data$precip)
weather_data$humidity<- zoo::na.approx(weather_data$humidity)

# Convert date column to Date object
weather_data$datetime <- as.Date(weather_data$datetime, format = "%d-%m-%Y")

# Assuming your dataset contains columns: 'name', 'datetime', 'temp', 'precip', 'humidity'

# Get unique city names
cities <- unique(weather_data$name)

# Function to perform forecasting and display plots for a given city
forecast_city_weather <- function(city_name) {
  cat("Forecasting for", city_name, "\n")
  
  # Filter data for the selected city
  city_data <- weather_data %>%
    filter(name == city_name) %>%
    select(datetime, temp, precip, humidity)
  
  # Create a time series object for temperature
  temp_ts <- ts(city_data$temp, frequency = 365)
  
  # Decomposition of temperature time series
  temp_decomposed <- decompose(temp_ts, type = "additive")
  
  # ARIMA modeling for temperature
  temp_model <- auto.arima(temp_decomposed$seasonal)
  temp_forecast <- forecast(temp_model, h = 5 * 365)  # Forecast for 15 years
  
  # Create a time series object for precipitation
  precip_ts <- ts(city_data$precip, frequency = 365)
  
  # ARIMA modeling for precipitation
  precip_model <- auto.arima(precip_ts)
  precip_forecast <- forecast(precip_model, h = 5 * 365)  # Forecast for 15 years
  
  # Plot and display temperature forecast with dates on x-axis
  plot(temp_forecast, xaxt = "n", main = paste("Temperature Forecast for", city_name))
  axis(1, at = seq(min(temp_forecast$x), max(temp_forecast$x), by = 365), format(temp_forecast$x, "%Y"))
  
  # Plot and display precipitation forecast with dates on x-axis
  plot(precip_forecast, xaxt = "n", main = paste("Precipitation Forecast for", city_name))
  axis(1, at = seq(min(precip_forecast$x), max(precip_forecast$x), by = 365), format(precip_forecast$x, "%Y"))
  
  cat("Forecasting for", city_name, "completed.\n\n")
}

# Loop through each city and perform forecasting
for (city_name in cities) {
  forecast_city_weather(city_name)
}

