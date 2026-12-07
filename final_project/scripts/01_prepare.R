source("scripts/common.R")

features <- read_table("source_data/train_features.csv")
drugs <- read_table("source_data/train_drug.csv")
targets <- read_table("source_data/train_targets_scored.csv")
gene_cols <- grep("^g-[0-9]+$", names(features), value = TRUE)
cell_cols <- grep("^c-[0-9]+$", names(features), value = TRUE)
label_cols <- setdiff(names(targets), "sig_id")

# Validate before joining, so duplicated IDs cannot silently multiply rows.
stopifnot(nrow(features) == config$expected_rows,
          length(gene_cols) == config$expected_gene_features,
          length(cell_cols) == config$expected_cell_features,
          length(label_cols) == config$expected_moa_labels,
          !anyDuplicated(features$sig_id), !anyDuplicated(drugs$sig_id),
          !anyDuplicated(targets$sig_id),
          setequal(features$sig_id, drugs$sig_id),
          setequal(features$sig_id, targets$sig_id),
          !anyNA(features), !anyNA(drugs), !anyNA(targets),
          setequal(features$cp_type, c("trt_cp", "ctl_vehicle")),
          setequal(features$cp_dose, c("D1", "D2")),
          setequal(features$cp_time, c(24, 48, 72)))
X <- as.matrix(features[, c(gene_cols, cell_cols)])
Y <- as.matrix(targets[match(features$sig_id, targets$sig_id), label_cols])
stopifnot(all(is.finite(X)), all(Y %in% c(0, 1)))
meta <- features[, c("sig_id", "cp_type", "cp_time", "cp_dose")]
meta$drug_id <- drugs$drug_id[match(meta$sig_id, drugs$sig_id)]
meta$n_scored_labels <- rowSums(Y)
control <- meta$cp_type == "ctl_vehicle"
stopifnot(all(meta$n_scored_labels[control] == 0))

# Use the corresponding vehicle group as a feature-specific reference.
# This is an exploratory normalization, NOT an estimate of percent survival.
groups <- paste(meta$cp_time, meta$cp_dose, sep = "_")
Z <- X
reference <- vector("list", length(unique(groups)))
for (k in seq_along(sort(unique(groups)))) {
  group <- sort(unique(groups))[k]
  i <- which(groups == group)
  j <- which(groups == group & control)
  mu <- colMeans(X[j, , drop = FALSE])
  sigma <- apply(X[j, , drop = FALSE], 2, sd)
  stopifnot(length(j) >= 100, all(is.finite(sigma)), all(sigma > 0))
  Z[i, ] <- sweep(sweep(X[i, , drop = FALSE], 2, mu, "-"), 2, sigma, "/")
  reference[[k]] <- data.frame(condition = group, n = length(j),
                              min_sd = min(sigma), max_sd = max(sigma))
}
meta$gene_response <- sqrt(rowMeans(Z[, gene_cols, drop = FALSE]^2))
meta$cell_score <- rowMeans(Z[, cell_cols, drop = FALSE])

# One analysis row per drug/time/dose, with equal weight within that cell.
# Average response magnitudes after computing them for each signature.
treated <- meta[!control, ]
condition <- treated |>
  group_by(drug_id, cp_time, cp_dose) |>
  summarise(n_signatures = n(), gene_response = mean(gene_response),
            cell_score = mean(cell_score), .groups = "drop") |>
  arrange(drug_id, cp_time, cp_dose)
key <- function(x) paste(x$drug_id, x$cp_time, x$cp_dose, sep = "|")
condition_keys <- key(condition)
membership <- match(key(treated), condition_keys)
gene_sums <- rowsum(Z[!control, gene_cols, drop = FALSE], membership,
                   reorder = TRUE)
condition_genes <- gene_sums / as.numeric(table(factor(membership, levels = seq_len(nrow(condition)))))
stopifnot(nrow(condition_genes) == nrow(condition),
          identical(as.integer(rownames(gene_sums)), seq_len(nrow(condition))))
rownames(condition_genes) <- condition_keys

drug_counts <- count(treated, drug_id, name = "n_signatures")
design <- meta |>
  group_by(cp_type, cp_time, cp_dose) |>
  summarise(n_signatures = n(), n_drug_ids = n_distinct(drug_id),
            .groups = "drop")
audit <- data.frame(
  metric = c("training_rows", "feature_table_columns", "gene_features", "cell_features",
             "scored_moa_labels", "treated_rows", "vehicle_rows", "treated_drugs",
             "drug_condition_rows", "missing_feature_values", "duplicate_signature_ids",
             "all_zero_label_rows", "treated_all_zero_label_rows", "min_signatures_per_drug",
             "median_signatures_per_drug", "max_signatures_per_drug", "gene_values_at_minus10",
             "gene_values_at_plus10", "cell_values_at_minus10", "cell_values_at_plus10",
             "min_gene_score", "max_gene_score", "min_cell_score", "max_cell_score"),
  value = c(nrow(features), ncol(features), length(gene_cols), length(cell_cols), length(label_cols),
            sum(!control), sum(control), nrow(drug_counts), nrow(condition), sum(is.na(X)),
            sum(duplicated(meta$sig_id)), sum(meta$n_scored_labels == 0),
            sum(meta$n_scored_labels[!control] == 0), min(drug_counts$n_signatures),
            median(drug_counts$n_signatures), max(drug_counts$n_signatures),
            sum(X[, gene_cols] == -10), sum(X[, gene_cols] == 10),
            sum(X[, cell_cols] == -10), sum(X[, cell_cols] == 10),
            range(X[, gene_cols]), range(X[, cell_cols])))
dictionary <- data.frame(
  variable = c("sig_id", "cp_type", "cp_time", "cp_dose", "g-0 to g-771",
               "c-0 to c-99", "drug_id", "206 scored MoA columns"),
  type = c("character / ID", "categorical", "integer, modeled categorically",
           "categorical", "numeric", "numeric", "character / ID", "binary integer"),
  meaning = c("Unique measurement signature; not a patient ID",
              "trt_cp: compound; ctl_vehicle: vehicle control",
              "Recorded treatment duration: 24, 48, or 72 hours",
              "Two provided dose categories, D1 and D2; no numerical concentrations",
              "Processed gene-expression feature scores",
              "Processed cell-viability feature scores across cell lines",
              "Anonymous compound ID, joined by sig_id",
              "One or more mechanism annotations may be present; all zero does not prove no biological activity"))
write_table(audit, "derived/audit.csv")
write_table(design, "derived/design_counts.csv")
write_table(dictionary, "derived/data_dictionary.csv")
saveRDS(list(meta = meta, condition = condition, condition_genes = condition_genes,
             reference = bind_rows(reference), audit = audit, design = design,
             gene_cols = gene_cols, cell_cols = cell_cols,
             label_counts = sort(colSums(Y), decreasing = TRUE)),
        "derived/prepared.rds", compress = "gzip")
message("Prepared ", nrow(condition), " drug-condition rows from ", nrow(features), " signatures.")

