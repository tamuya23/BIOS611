# Shared helpers. Every script runs from the project root.
suppressPackageStartupMessages({
  library(dplyr)
  library(readr)
  library(tidyr)
  library(ggplot2)
})
options(stringsAsFactors = FALSE, dplyr.summarise.inform = FALSE)
config <- jsonlite::fromJSON("config/analysis.json")
dir.create("derived", showWarnings = FALSE)
dir.create("figures", showWarnings = FALSE)

read_table <- function(path) read_csv(path, show_col_types = FALSE, progress = FALSE)
write_table <- function(x, path) write_csv(x, path, na = "")
fmt <- function(x, digits = 2) formatC(x, digits = digits, format = "f")
