library(dplyr)

combined_data <- read.csv("combined_weather_data.csv")


# Filter rows where city is not 'Zurich'
filtered_data <- combined_data %>%
  filter(name!= "Zurich")

# Selecting desired columns
selected_columns <- filtered_data %>%
  select( name, datetime, temp, precip, humidity,windspeed, icon)


# Storing new Dataset 

write.csv(selected_columns, "filtered_weather_data.csv", row.names = FALSE)
