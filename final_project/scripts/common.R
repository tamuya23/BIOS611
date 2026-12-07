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

theme_project <- function() {
  theme_minimal(base_size = 12, base_family = "sans") +
    theme(panel.grid.minor = element_blank(),
          panel.grid.major.x = element_blank(),
          plot.title = element_text(face = "bold", size = 14, color = "#18354A"),
          plot.subtitle = element_text(size = 10, color = "#4D5C68"),
          plot.caption = element_text(size = 9, hjust = 0, color = "#566572"),
          strip.text = element_text(face = "bold", size = 11),
          legend.position = "bottom", legend.title = element_text(size = 10),
          axis.title = element_text(size = 11),
          plot.margin = margin(12, 14, 12, 12))
}
dose_colors <- c(D1 = "#3D85B5", D2 = "#D97993")
save_figure <- function(plot, stem, width = 10.2, height = 5.6) {
  ggsave(paste0("figures/", stem, ".png"), plot,
         width = width, height = height, dpi = 220, bg = "white")
  ggsave(paste0("figures/", stem, ".pdf"), plot,
         width = width, height = height, device = cairo_pdf, bg = "white")
}

