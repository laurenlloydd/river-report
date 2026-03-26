# R/02-gauge.R — Fetch and parse stream gauge data from USGS Water Services
#
# CHECKPOINT 2: You will figure out this API on your own.
#
# What this script should do:
#   1. Call the USGS Water Services API to get gauge height for the
#      Eno River near Durham, NC (site code: 02085070)
#   2. Save the raw JSON response to data/raw/gauge.json
#   3. Parse the deeply nested JSON into a tidy data frame
#   4. Summarize to daily min, max, and mean gauge height
#   5. Save to data/clean/daily_gauge.csv
#
# API docs: https://waterservices.usgs.gov
#   Look for: "Instantaneous Values Web Service"
# No API key needed.
#
# Hints:
#   - The base URL is https://waterservices.usgs.gov/nwis/iv/
#   - You want format=json, parameterCd=00065 (gauge height in feet)
#   - period=P14D gives you the past 14 days
#
# You will need: library(httr2), library(jsonlite), library(dplyr),
#                library(purrr), library(lubridate), library(readr)

library(httr2)
library(jsonlite)
library(dplyr)
library(purrr)
library(lubridate)
library(readr)

# --- Eno River site lookup ---
eno_sites <- tibble::tribble(
  ~label,                                         ~site_no,
  "Eno River at Intakes at Hillsborough, NC",     "0208491605",
  "Eno River at Hillsborough, NC",                "02085000",
  "Eno River Near Cedar Grove, NC",               "02084896",
  "Eno River at Cole Mill Rd NR Huckleberry Spring, NC", "02085039",
  "Eno River Near Durham, NC",                    "02085070",
  "Eno River Near Weaver, NC",                    "02085079",
  "Eno River NR Willardville, NC",                "02085284",
  "Eno River Trib BL Clover Hill Place NR Durham, NC", "0208503990"
)

# --- Part A: Fetch the data ---
# Use the same httr2 pattern from Checkpoint 1: request() |> req_url_query() |> req_perform()
# Save the response with: writeLines(resp_body_string(resp), "data/raw/gauge.json")

site_selected <- "02085070"

req <- request("https://waterservices.usgs.gov/nwis/iv/") |>
  req_url_query(
    format = "json",
    sites = site_selected,
    parameterCd = "00065",
    period = "P14D",
    siteStatus = "active"
  )

resp <- req_perform(req)
writeLines(resp_body_string(resp), "data/raw/gauge.json")

# --- STOP HERE and look at the JSON structure before continuing ---
# Run this in the console to explore:
#   raw <- fromJSON("data/raw/gauge.json", simplifyVector = FALSE)
#   names(raw)
#   names(raw$value)
#   raw$value$timeSeries[[1]]$sourceInfo$siteName
#   raw$value$timeSeries[[1]]$values[[1]]$value[[1]]


# --- Parse ---
raw <- fromJSON("data/raw/gauge.json", simplifyVector = FALSE)
ts <- raw$value$timeSeries[[1]]

site_name <- ts$sourceInfo$siteName
site_lat  <- ts$sourceInfo$geoLocation$geogLocation$latitude
site_lon  <- ts$sourceInfo$geoLocation$geogLocation$longitude

site_meta <- list(
  site_name = site_name,
  latitude = site_lat,
  longitude = site_lon
)

write_json(site_meta, "data/clean/site_meta.json", pretty = TRUE, auto_unbox = TRUE)

cat("Station:", site_name, "\n")

readings <- map_df(ts$values[[1]]$value, ~tibble(
  datetime = .x$dateTime,
  gauge_ft = as.numeric(.x$value)
)) |>
  mutate(
    datetime = ymd_hms(datetime),
    date = as_date(datetime)
  ) |>
  filter(gauge_ft > 0)

daily_gauge <- readings |>
  group_by(date) |>
  summarize(
    gauge_min  = min(gauge_ft),
    gauge_max  = max(gauge_ft),
    gauge_mean = mean(gauge_ft),
    .groups = "drop"
  )

write_csv(daily_gauge, "data/clean/daily_gauge.csv")

cat("Saved", nrow(daily_gauge), "days of gauge data\n")


# --- Part B: Parse the nested JSON ---
# The readings are at: raw$value$timeSeries[[1]]$values[[1]]$value
# Each reading is a list with $dateTime and $value
# Use purrr::map_df() to turn the list of lists into a data frame


# --- Part C: Wrangle into daily summary ---
# Parse datetime with ymd_hms(), create a date column with as_date()
# Filter out error codes (gauge_ft > 0)
# Group by date, summarize min/max/mean
# Save to "data/clean/daily_gauge.csv"
