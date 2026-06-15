library(dplyr)
library(ggplot2)
library(lubridate)
library(tensorflow)
library(keras)

# Load the reticulate library
library(reticulate)


# Read and preprocess historical weather data
weather_data <- read.csv("filtered_weather_data.csv")
weather_data <- na.omit(weather_data)
weather_data$datetime <- as.Date(weather_data$datetime, format = "%d-%m-%Y")

# Create a time series object
ts_data <- ts(weather_data$temp, frequency = 365)  # Assuming daily data

# Split data into training and test sets
train_data <- ts_data[1:(length(ts_data) - 365)]  # Use all data except the last 365 days for training
test_data <- ts_data[(length(ts_data) - 365 + 1):length(ts_data)]  # Last 365 days for testing

# Define and train an LSTM model
model <- keras_model_sequential() %>%
  layer_lstm(units = 50, input_shape = c(1, 365)) %>%
  layer_dense(units = 1)

# Compile the model
model %>% compile(
  loss = "mean_squared_error",
  optimizer = optimizer_adam()
)

# Reshape data for LSTM input
X_train <- array_reshape(train_data, c(length(train_data), 1, 365))
y_train <- train_data

# Train the model
model %>% fit(X_train, y_train, epochs = 50, batch_size = 32)

# Forecast future values
X_test <- array_reshape(test_data, c(length(test_data), 1, 365))
forecasted_values <- model %>% predict(X_test)

# Plot historical and forecasted values
forecast_dates <- seq.Date(from = max(weather_data$datetime) + 1, by = "days", length.out = 365)
forecast_data <- data.frame(
  datetime = c(weather_data$datetime, forecast_dates),
  value = c(train_data, forecasted_values),
  type = rep(c("Historical", "Forecast"), c(length(train_data), 365))
)

ggplot(data = forecast_data) +
  geom_line(aes(x = datetime, y = value, color = type)) +
  labs(x = "Date", y = "Temperature (°C)") +
  ggtitle("Historical Temperature Time Series with LSTM Forecast") +
  theme_minimal()


library(reticulate)
tensorflow::tf_version()
