# Rendering reads completed artifacts. It does not redo data analysis.
required <- c("derived/statistical_summaries.rds", "derived/model_metrics.csv",
              "figures/figure1_cell_distributions.png",
              "figures/figure2_paired_effects.png",
              "figures/figure3_gene_cell_association.png",
              "figures/figure4_model_validation.png")
stopifnot(all(file.exists(required)))
rmarkdown::render("report.Rmd", output_file = "report.html",
                  envir = new.env(parent = globalenv()), quiet = TRUE)
message("Built report.html")

