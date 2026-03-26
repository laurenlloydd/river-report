# R/01-weather.R — Fetch precipitation data from Open-Meteo
#
# CHECKPOINT 1: This is the first API you will call.
#
# What this script should do:
#   1. Call the Open-Meteo API to get daily precipitation for Durham, NC
#   2. Parse the JSON response into a data frame
#   3. Save the result to data/clean/precip.csv
#
# API docs: https://open-meteo.com/en/docs
# Base URL: https://api.open-meteo.com/v1/forecast
# No API key needed.
#
# Durham, NC coordinates: latitude = 36.07, longitude = -78.91
#
# You will need: library(httr2), library(tidyverse)
# The httr2 pattern: request() |> req_url_query() |> req_perform()
# To parse JSON: resp |> resp_body_json(simplifyVector = TRUE)

library(httr2)
library(tidyverse)

dir.create("data/raw", recursive = TRUE, showWarnings = FALSE)
dir.create("data/clean", recursive = TRUE, showWarnings = FALSE)

# --- Step 1: Call the API ---
# Use request(), req_url_query(), and req_perform()
# Parameters to include: latitude, longitude, daily, timezone, past_days\

resp <- request("https://api.open-meteo.com/v1/forecast") |>
  req_url_query(
    latitude = 36.07,
    longitude = -78.91,
    daily = "precipitation_sum",
    timezone = "America/New_York",
    past_days = 14, forecast_days = 0
  ) |>
  req_perform()

# --- Step 2: Parse the JSON response ---
# Use resp_body_json(resp, simplifyVector = TRUE)
# Then look at weather$daily — it has $time and $precipitation_sum

weather <- resp |> resp_body_json(simplifyVector = TRUE)

names(weather)
names(weather$daily)

precip <- weather$daily |>
  as_tibble() |>
  rename(date = time, precip_mm = precipitation_sum) |>
  mutate(date = as.Date(date))


# --- Step 3: Turn it into a tibble and save ---
# Use as_tibble() |> rename() |> mutate(date = as.Date(date))
# Save with write_csv() to "data/clean/precip.csv"


write_csv(precip, "data/clean/precip.csv")

cat("Saved", nrow(precip), "days of precipitation data\n")
