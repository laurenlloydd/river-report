# R/03-join.R — Join gauge data with precipitation data
#
# What this script should do:
#   1. Read data/clean/daily_gauge.csv and data/clean/precip.csv
#   2. Join them by date using left_join()
#   3. Save the combined data to data/clean/combined.csv
#
# You will need: library(dplyr), library(readr)

library(tidyverse)
library(dplyr)
library(readr)

# --- Read both datasets ---

precip <- read_csv("data/clean/precip.csv", show_col_types = FALSE)
gauge  <- read_csv("data/clean/daily_gauge.csv", show_col_types = FALSE)

combined <- gauge |>
  left_join(precip, by = "date")

write_csv(combined, "data/clean/combined.csv")

cat("Joined gauge + precipitation:", nrow(combined), "days\n")


# --- Join by date ---
# Use left_join(gauge, precip, by = "date")


# --- Save ---
# write_csv(combined, "data/clean/combined.csv")

