# Focused checks of the resampling unit, prediction split, and report outputs.
source("scripts/common.R")
prepared <- readRDS("derived/prepared.rds")
regression <- readRDS("derived/regression.rds")
s <- readRDS("derived/statistical_summaries.rds")
stopifnot(nrow(prepared$condition) == 18989,
          !anyDuplicated(prepared$meta$sig_id),
          all(is.finite(prepared$condition_genes)),
          all(prepared$condition$gene_response >= 0),
          length(intersect(regression$train_ids, regression$test_ids)) == 0,
          length(union(regression$train_ids, regression$test_ids)) == 3288,
          all(is.finite(as.matrix(regression$metrics[, c("RMSE", "MAE", "R_squared")]))),
          length(s$complete_drugs) == 3084,
          nrow(s$complete_condition) == 3084 * 6,
          all(table(s$complete_condition$drug_id) == 6),
          nrow(s$drug_averages) == 3084,
          !anyDuplicated(s$drug_averages$drug_id),
          all(s$dose_effects$n_drugs == 3084),
          all(s$dose_effects$lower <= s$dose_effects$upper),
          all(s$association$correlations$lower <= s$association$correlations$upper))
controls <- filter(prepared$meta, cp_type == "ctl_vehicle") |>
  group_by(cp_time, cp_dose) |> summarise(mean_cell = mean(cell_score), .groups = "drop")
stopifnot(max(abs(controls$mean_cell)) < 1e-10)
# Check that paired contrasts compare the same drugs and that test intervals
# preserve the original drug-weighted metric rather than weighting signatures.
for (time in c(24, 48, 72)) {
  matched <- s$complete_condition |>
    filter(cp_time == time) |>
    select(drug_id, cp_dose, cell_score) |>
    pivot_wider(names_from = cp_dose, values_from = cell_score)
  estimate <- s$dose_effects$mean_difference[s$dose_effects$cp_time == time]
  stopifnot(abs(mean(matched$D2 - matched$D1) - estimate) < 1e-10)
}
for (i in seq_len(nrow(regression$metrics))) {
  errors <- filter(s$validation$drug_errors, model == regression$metrics$model[i])
  stopifnot(nrow(errors) == 658,
            setequal(errors$drug_id, regression$test_ids),
            abs(sqrt(mean(errors$MSE)) - regression$metrics$RMSE[i]) < 1e-10)
}
for (stem in c("figure1_cell_distributions", "figure2_paired_effects",
               "figure3_gene_cell_association", "figure4_model_validation")) {
  for (ext in c("png", "pdf")) {
    f <- paste0("figures/", stem, ".", ext)
    stopifnot(file.exists(f), file.info(f)$size > 5000)
  }
}
html <- paste(readLines("report.html", warn = FALSE), collapse = "\n")
visible_text <- gsub("<[^>]*>", " ", html)
stopifnot(grepl("Dose, Duration, and Cellular Response", html, fixed = TRUE),
          length(gregexpr("data:image/png;base64,", html, fixed = TRUE)[[1]]) == 4,
          !grepl("\\b(PLACEHOLDER|TODO|NaN)\\b", visible_text))
message("Checks passed: complete drug cohort, paired effects, drug-heldout metrics, and four embedded statistical figures.")
