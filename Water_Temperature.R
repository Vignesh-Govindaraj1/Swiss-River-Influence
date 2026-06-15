
library(dplyr)
library(ggplot2)
library(lubridate)
library(forecast)

weather_data <- read.csv("filtered_weather_data.csv")

weather_data <- na.omit(weather_data)

weather_data$datetime <- as.Date(weather_data$datetime, format = "%d-%m-%Y")

ts_data <- ts(weather_data$temp, frequency = 365) 
#Forecast
forecast_model <- forecast(ets(ts_data), h = 365)

ggplot +
    geom_line(data = weather_data, aes(x = datetime, y = temp), color = "black") +
    geom_line(data = forecast_model, aes(x = as.Date(time), y = mean), color = "blue") +
    
    geom_smooth(method = "lm", se = FALSE, color = "red")+
    labs(x = "Date", y = "Temperature (°C)") +
    ggtitle("Historical Temperature Time Series") +
    theme_minimal()


