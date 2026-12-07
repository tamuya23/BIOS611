source("scripts/common.R")

# Statistics for the revised figures. Repeated signatures have already been
# averaged within drug/time/dose in 01_prepare.R. Drugs, not signatures or
# drug-condition rows, are the independent resampling unit below.
prepared <- readRDS("derived/prepared.rds")
regression <- readRDS("derived/regression.rds")
d <- prepared$condition
B <- as.integer(config$bootstrap_repetitions)
stopifnot(B >= 1000L, !anyDuplicated(d[c("drug_id", "cp_time", "cp_dose")]))

# A common cohort avoids changes in the drugs represented across time/dose.
# The descriptive figures therefore concern complete-case drugs, not every
# treated drug in the source data. The existing prediction split is unchanged.
coverage <- d |>
  group_by(drug_id) |>
  summarise(n_conditions = n(), .groups = "drop")
complete_drugs <- sort(coverage$drug_id[coverage$n_conditions == 6L])
complete_condition <- d |>
  filter(drug_id %in% complete_drugs) |>
  arrange(drug_id, cp_time, cp_dose)
n_drugs <- length(complete_drugs)
conditions <- expand.grid(cp_dose = c("D1", "D2"), cp_time = c(24L, 48L, 72L)) |>
  arrange(cp_time, cp_dose) |>
  select(cp_time, cp_dose)
condition_key <- paste(complete_condition$drug_id, complete_condition$cp_time,
                       complete_condition$cp_dose, sep = "|")
cell_matrix <- vapply(seq_len(nrow(conditions)), function(k) {
  keys <- paste(complete_drugs, conditions$cp_time[k], conditions$cp_dose[k], sep = "|")
  complete_condition$cell_score[match(keys, condition_key)]
}, numeric(n_drugs))
colnames(cell_matrix) <- paste(conditions$cp_time, conditions$cp_dose, sep = "_")
stopifnot(nrow(complete_condition) == 6L * n_drugs, n_drugs > 0L,
          all(is.finite(cell_matrix)))

# Pairing is retained for all six means and all three D2-D1 contrasts in each
# resample. Intervals are pointwise percentile intervals, with the estimated
# vehicle references held fixed; they are not simultaneous confidence bands.
delta_matrix <- vapply(c(24L, 48L, 72L), function(time) {
  cell_matrix[, paste0(time, "_D2")] - cell_matrix[, paste0(time, "_D1")]
}, numeric(n_drugs))
colnames(delta_matrix) <- paste0("difference_", c(24L, 48L, 72L))
joint_matrix <- cbind(cell_matrix, delta_matrix)
set.seed(config$seed + 101L)
cohort_boot <- replicate(B, {
  index <- sample.int(n_drugs, n_drugs, replace = TRUE)
  colMeans(joint_matrix[index, , drop = FALSE])
})
cohort_ci <- t(apply(cohort_boot, 1L, quantile, probs = c(0.025, 0.975), names = FALSE))
cohort_summary <- cbind(
  conditions,
  data.frame(n_drugs = n_drugs,
             mean_cell = colMeans(cell_matrix),
             median_cell = apply(cell_matrix, 2L, median),
             q025 = apply(cell_matrix, 2L, quantile, probs = 0.025, names = FALSE),
             q975 = apply(cell_matrix, 2L, quantile, probs = 0.975, names = FALSE),
             lower = cohort_ci[seq_len(6L), 1L],
             upper = cohort_ci[seq_len(6L), 2L], row.names = NULL)
)
dose_effects <- data.frame(
  cp_time = c(24L, 48L, 72L), n_drugs = n_drugs,
  mean_difference = colMeans(delta_matrix),
  median_difference = apply(delta_matrix, 2L, median),
  proportion_positive = colMeans(delta_matrix > 0),
  lower = cohort_ci[6L + seq_len(3L), 1L],
  upper = cohort_ci[6L + seq_len(3L), 2L], row.names = NULL
)

# One point per drug summarizes its average response across the SAME six
# conditions. This estimates a between-drug association. It does not estimate
# the effect of changing expression within a drug or establish causation.
drug_averages <- complete_condition |>
  group_by(drug_id) |>
  summarise(gene_response = mean(gene_response), cell_score = mean(cell_score),
            .groups = "drop") |>
  arrange(drug_id)
association_model <- lm(cell_score ~ gene_response, data = drug_averages)
gene_grid <- seq(min(drug_averages$gene_response), max(drug_averages$gene_response),
                 length.out = 201L)
set.seed(config$seed + 202L)
association_boot <- replicate(B, {
  index <- sample.int(n_drugs, n_drugs, replace = TRUE)
  x <- drug_averages$gene_response[index]
  y <- drug_averages$cell_score[index]
  # Algebraically the intercept and slope from lm(y ~ x), without fitting
  # thousands of full model objects just to draw the mean fitted line.
  slope <- sum((x - mean(x)) * (y - mean(y))) / sum((x - mean(x))^2)
  c(intercept = mean(y) - slope * mean(x), slope = slope,
    pearson = cor(x, y), spearman = cor(x, y, method = "spearman"))
})
association_ci <- t(apply(association_boot[c("pearson", "spearman"), , drop = FALSE],
                          1L, quantile, probs = c(0.025, 0.975), names = FALSE))
correlations <- data.frame(
  method = c("Pearson r", "Spearman rho"),
  estimate = c(cor(drug_averages$gene_response, drug_averages$cell_score),
               cor(drug_averages$gene_response, drug_averages$cell_score, method = "spearman")),
  lower = association_ci[, 1L], upper = association_ci[, 2L],
  n_drugs = n_drugs, row.names = NULL
)
line_boot <- sweep(outer(gene_grid, association_boot["slope", ]), 2L,
                   association_boot["intercept", ], "+")
line_ci <- t(apply(line_boot, 1L, quantile, probs = c(0.025, 0.975), names = FALSE))
association_line <- data.frame(
  gene_response = gene_grid,
  fitted = as.numeric(predict(association_model, newdata = data.frame(gene_response = gene_grid))),
  lower = line_ci[, 1L], upper = line_ci[, 2L]
)
association <- list(model = association_model, correlations = correlations,
                    line = association_line,
                    interval = "Pointwise 95% percentile bootstrap interval for the mean OLS line; drugs resampled")

# Quantify test-set uncertainty while keeping both trained models fixed.
# Each drug has equal total weight, exactly as in 04_regression.R. Resampling
# a drug carries all its test conditions AND both models' errors together.
# These intervals omit uncertainty due to fitting a new training set or
# estimating the shared vehicle references.
predictions <- regression$predictions |>
  mutate(squared_error = (observed - predicted)^2,
         absolute_error = abs(observed - predicted))
drug_errors <- predictions |>
  group_by(drug_id, model) |>
  summarise(n_conditions = n(), MSE = mean(squared_error), MAE = mean(absolute_error),
            .groups = "drop") |>
  arrange(drug_id, model)
model_names <- regression$metrics$model
test_ids <- sort(regression$test_ids)
n_test <- length(test_ids)
stopifnot(length(model_names) == 2L,
          setequal(test_ids, unique(drug_errors$drug_id)),
          nrow(drug_errors) == 2L * n_test)
error_key <- paste(drug_errors$drug_id, drug_errors$model, sep = "|")
mse_matrix <- vapply(model_names, function(name) {
  drug_errors$MSE[match(paste(test_ids, name, sep = "|"), error_key)]
}, numeric(n_test))
mae_matrix <- vapply(model_names, function(name) {
  drug_errors$MAE[match(paste(test_ids, name, sep = "|"), error_key)]
}, numeric(n_test))
stopifnot(all(is.finite(mse_matrix)), all(is.finite(mae_matrix)),
          max(abs(sqrt(colMeans(mse_matrix)) - regression$metrics$RMSE)) < 1e-10)
set.seed(config$seed + 303L)
validation_boot <- replicate(B, {
  index <- sample.int(n_test, n_test, replace = TRUE)
  rmse <- sqrt(colMeans(mse_matrix[index, , drop = FALSE]))
  c(basic_rmse = unname(rmse[1L]), gene_rmse = unname(rmse[2L]),
    rmse_reduction = unname(rmse[1L] - rmse[2L]),
    relative_rmse_reduction_pct = unname(100 * (1 - rmse[2L] / rmse[1L])),
    fraction_drugs_lower_mae = mean(mae_matrix[index, 2L] < mae_matrix[index, 1L]))
})
validation_ci <- t(apply(validation_boot, 1L, quantile, probs = c(0.025, 0.975), names = FALSE))
validation_metrics <- as.data.frame(regression$metrics)
validation_metrics$lower <- validation_ci[c("basic_rmse", "gene_rmse"), 1L]
validation_metrics$upper <- validation_ci[c("basic_rmse", "gene_rmse"), 2L]
point_rmse <- sqrt(colMeans(mse_matrix))
improvement_names <- c("rmse_reduction", "relative_rmse_reduction_pct", "fraction_drugs_lower_mae")
improvement <- data.frame(
  statistic = improvement_names,
  estimate = c(unname(point_rmse[1L] - point_rmse[2L]),
               unname(100 * (1 - point_rmse[2L] / point_rmse[1L])),
               mean(mae_matrix[, 2L] < mae_matrix[, 1L])),
  lower = validation_ci[improvement_names, 1L],
  upper = validation_ci[improvement_names, 2L],
  n_drugs = n_test, row.names = NULL
)
validation <- list(metrics = validation_metrics, improvement = improvement,
                   drug_errors = drug_errors,
                   interval = "Paired test-drug bootstrap; trained models and vehicle references held fixed")

stopifnot(all(cohort_summary$lower <= cohort_summary$upper),
          all(dose_effects$lower <= dose_effects$upper),
          all(correlations$lower <= correlations$upper),
          all(correlations$lower >= -1), all(correlations$upper <= 1),
          all(is.finite(unlist(association_line))),
          nrow(drug_averages) == n_drugs)
result <- list(
  complete_condition = complete_condition,
  complete_drugs = complete_drugs,
  cohort_summary = cohort_summary,
  dose_effects = dose_effects,
  drug_averages = drug_averages,
  association = association,
  validation = validation,
  metadata = list(bootstrap_repetitions = B,
                  seeds = c(cohort = config$seed + 101L,
                            association = config$seed + 202L,
                            validation = config$seed + 303L),
                  complete_drugs = n_drugs,
                  treated_drugs = n_distinct(d$drug_id),
                  excluded_incomplete_drugs = n_distinct(d$drug_id) - n_drugs,
                  interval_type = "Pointwise 95% percentile bootstrap intervals",
                  interpretation = "Complete-case descriptive cohort; shared estimated vehicle references held fixed")
)
write_table(cohort_summary, "derived/cohort_summary.csv")
write_table(dose_effects, "derived/dose_effects.csv")
write_table(correlations, "derived/association_correlations.csv")
write_table(validation_metrics, "derived/model_uncertainty.csv")
write_table(improvement, "derived/prediction_gain.csv")
saveRDS(result, "derived/statistical_summaries.rds", compress = "gzip")
message("Statistical summaries: ", n_drugs, " complete drugs; ", B,
        " bootstrap resamples; ", n_test, " held-out drugs for prediction uncertainty.")
print(dose_effects)
print(correlations)
print(validation_metrics)
print(improvement)
