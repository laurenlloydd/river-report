# R/04-interpret.R — Generate AI interpretation of the combined data

library(readr)

if (file.exists(".env")) dotenv::load_dot_env()
source("R/gemini_helper.R")

combined <- read_csv("data/clean/combined.csv", show_col_types = FALSE)

summary_text <- paste0(
  "Stream gauge: Eno River near Durham, NC\n",
  "Period: ", min(combined$date), " to ", max(combined$date), "\n",
  "Gauge height range: ", round(min(combined$gauge_min), 2),
  " to ", round(max(combined$gauge_max), 2), " ft\n",
  "Daily data:\n",
  paste(
    combined$date, ": gauge max =", round(combined$gauge_max, 2),
    "ft, precip =", combined$precip_mm, "mm",
    collapse = "\n"
  )
)

interpretation <- get_gemini_interpretation(summary_text)

is_error_message <- function(x) {
  any(grepl("^Could not generate interpretation:", x)) ||
    any(grepl("^Gemini API key not configured", x))
}

output_path <- "data/clean/interpretation.txt"
backup_path <- "data/clean/interpretation.last.txt"

if (is_error_message(interpretation)) {
  if (file.exists(output_path)) {
    existing <- readLines(output_path, warn = FALSE)
    if (!is_error_message(existing)) {
      cat("Gemini call failed; keeping existing interpretation.\n")
      quit(save = "no", status = 0)
    }
  }
  stop(interpretation)
}

writeLines(interpretation, output_path)
writeLines(interpretation, backup_path)
cat("Interpretation saved\n")
