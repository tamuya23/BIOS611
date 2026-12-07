# Rendering reads completed artifacts. It does not redo data analysis.
required <- c("derived/statistical_summaries.rds", "derived/regression.rds",
              "derived/audit.csv", "derived/model_metrics.csv",
              "figures/figure1_cell_distributions.pdf",
              "figures/figure2_paired_effects.pdf",
              "figures/figure3_gene_cell_association.pdf",
              "figures/figure4_model_validation.pdf")
stopifnot(all(file.exists(required)))
# latex_document uses the PDF document template but stops at a LaTeX source
# file. Make handles the separate XeLaTeX compilation in the next target.
rmarkdown::render(
  "report.Rmd",
  output_format = rmarkdown::latex_document(
    latex_engine = "xelatex", number_sections = TRUE, toc = FALSE,
    highlight = NULL,
    includes = rmarkdown::includes(in_header = "assets/latex-header.tex")
  ),
  output_file = "report.tex",
  envir = new.env(parent = globalenv()), quiet = TRUE
)
message("Built report.tex")

