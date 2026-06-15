library(dplyr)
library(ggplot2)
library(lubridate)
library(forecast)

weather_data <- read.csv("filtered_weather_data.csv")

# Remove rows with missing values
weather_data <- na.omit(weather_data)

# Ensure the date column is in the correct format
weather_data$datetime <- as.Date(weather_data$datetime, format = "%d-%m-%Y")

# Create a time series object
ts_data <- ts(weather_data$temp, frequency = 365)  # Assuming daily data

# Fit an ETS model for forecasting
forecast_model <- forecast(ets(ts_data), h = 365)  # Forecast for the next 365 days

# Extract the forecasted values and create a data frame
forecast_data <- data.frame(
  datetime = max(weather_data$datetime) + 1:(length(forecast_model$mean)),
  forecasted_temp = forecast_model$mean
)

# Plot historical temperature and forecast, highlighting the forecasted values
ggplot() +
  geom_line(data = weather_data, aes(x = datetime, y = temp), color = "black") +
  geom_ribbon(data = forecast_data, aes(x = datetime, ymin = forecasted_temp - 1, ymax = forecasted_temp + 1), fill = "blue", alpha = 0.5) +
  geom_line(data = forecast_data, aes(x = datetime, y = forecasted_temp), color = "blue") +
  labs(x = "Date", y = "Temperature (°C)") +
  ggtitle("Historical Temperature Time Series with ETS Forecast") +
  theme_minimal()



