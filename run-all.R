# run-all.R — Run the full pipeline
#
# This script runs each step in order.
# When it finishes, the site in _site/ will have a fresh report.
#
# Usage: Rscript run-all.R

source("R/01-weather.R")
source("R/02-gauge.R")
source("R/03-join.R")
source("R/04-interpret.R")
quarto::quarto_render()

cat("Pipeline complete.\n")
