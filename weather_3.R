# Load the necessary libraries
library(forecast)
library(dplyr)

# Read the 10 datasets into R
datasets <- list.files(path = "C:/Users/ASUS/Downloads/OneDrive_2023-09-08/Sustainable Analytics/cleaned_river_data", pattern = "*.csv")
water_temperature_datasets <- lapply(datasets, read.csv)

# Combine the 9 water temperature datasets into a single dataset
water_temperature <- do.call("rbind", water_temperature_datasets)

# Add the air temperature and humidity data to the water temperature dataset
air_temperature_and_humidity <- read.csv("C:/Users/ASUS/Downloads/filtered_weather_data.csv")
water_temperature <- merge(water_temperature, air_temperature_and_humidity, by = "datetime")

# Split the dataset into the training and testing sets
split <- 0.8
train_set <- water_temperature[1:round(nrow(water_temperature) * split), ]
test_set <- water_temperature[(round(nrow(water_temperature) * split) + 1):nrow(water_temperature), ]

# Fit a forecasting model to the training set
model <- auto.arima(train_set$water_temperature)

# Forecast the water temperature for the testing set
forecast <- predict(model, n.ahead = nrow(test_set))

# Compare the forecasted water temperature to the actual water temperature
accuracy(forecast, test_set$water_temperature)
