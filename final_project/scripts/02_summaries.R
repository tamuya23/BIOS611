source("scripts/common.R")
prepared <- readRDS("derived/prepared.rds")
d <- prepared$condition
set.seed(config$seed)

# Each contrast includes a drug once, after averaging repeated signatures.
# CIs resample drugs and condition on the estimated vehicle references.
paired_summary <- function(pairs, contrast, contrast_type) {
  bind_rows(lapply(c("gene_response", "cell_score"), function(metric) {
    delta <- pairs[[paste0(metric, "_second")]] - pairs[[paste0(metric, "_first")]]
    boot <- replicate(config$bootstrap_repetitions,
                      mean(sample(delta, length(delta), replace = TRUE)))
    data.frame(contrast = contrast, contrast_type = contrast_type, metric = metric,
               n_drugs = length(delta), mean_difference = mean(delta),
               median_difference = median(delta), proportion_positive = mean(delta > 0),
               lower = unname(quantile(boot, 0.025)),
               upper = unname(quantile(boot, 0.975)))
  }))
}
results <- list()
for (time in c(24, 48, 72)) {
  first <- filter(d, cp_time == time, cp_dose == "D1")
  second <- filter(d, cp_time == time, cp_dose == "D2")
  pairs <- inner_join(first, second, by = "drug_id", suffix = c("_first", "_second"))
  results[[length(results) + 1]] <- paired_summary(pairs, paste0("D2 - D1 | ", time, " h"), "Dose")
}
for (dose in c("D1", "D2")) {
  first <- filter(d, cp_time == 24, cp_dose == dose)
  second <- filter(d, cp_time == 72, cp_dose == dose)
  pairs <- inner_join(first, second, by = "drug_id", suffix = c("_first", "_second"))
  results[[length(results) + 1]] <- paired_summary(pairs, paste0("72 - 24 h | ", dose), "Time")
}
contrasts <- bind_rows(results)
by_condition <- d |>
  group_by(cp_time, cp_dose) |>
  summarise(n_drugs = n(), n_signatures = sum(n_signatures),
            mean_gene = mean(gene_response), median_gene = median(gene_response),
            mean_cell = mean(cell_score), median_cell = median(cell_score), .groups = "drop")
stats <- list(pearson = cor(d$gene_response, d$cell_score, method = "pearson"),
              spearman = cor(d$gene_response, d$cell_score, method = "spearman"),
              control_gene_mean = mean(prepared$meta$gene_response[prepared$meta$cp_type == "ctl_vehicle"]),
              group_summaries = by_condition, contrasts = contrasts)
write_table(by_condition, "derived/condition_summary.csv")
write_table(contrasts, "derived/paired_contrasts.csv")
saveRDS(stats, "derived/summary_stats.rds")

