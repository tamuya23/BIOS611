source("scripts/common.R")
d <- readRDS("derived/prepared.rds")$condition
d$cp_time <- factor(d$cp_time, levels = c(24, 48, 72))
d$cp_dose <- factor(d$cp_dose, levels = c("D1", "D2"))
set.seed(config$seed)
drug_ids <- sort(unique(d$drug_id))
train_ids <- sample(drug_ids, floor(config$train_drug_fraction * length(drug_ids)))
train <- filter(d, drug_id %in% train_ids)
test <- filter(d, !drug_id %in% train_ids)
stopifnot(length(intersect(unique(train$drug_id), unique(test$drug_id))) == 0)

# Every drug has total weight one, even when a condition is missing.
add_weights <- function(x) x |> group_by(drug_id) |> mutate(weight = 1 / n()) |> ungroup()
train <- add_weights(train)
test <- add_weights(test)
models <- list(
  "Dose and time only" = lm(cell_score ~ cp_time * cp_dose, data = train, weights = weight),
  "Dose, time + gene response" = lm(cell_score ~ cp_time * cp_dose + gene_response,
                                   data = train, weights = weight)
)
metrics <- list()
predictions <- list()
for (name in names(models)) {
  prediction <- as.numeric(predict(models[[name]], newdata = test))
  error <- test$cell_score - prediction
  target_mean <- weighted.mean(test$cell_score, test$weight)
  rmse <- sqrt(weighted.mean(error^2, test$weight))
  mae <- weighted.mean(abs(error), test$weight)
  r2 <- 1 - sum(test$weight * error^2) / sum(test$weight * (test$cell_score - target_mean)^2)
  metrics[[name]] <- data.frame(model = name, RMSE = rmse, MAE = mae, R_squared = r2,
                               train_drugs = n_distinct(train$drug_id),
                               test_drugs = n_distinct(test$drug_id),
                               train_conditions = nrow(train), test_conditions = nrow(test))
  predictions[[name]] <- data.frame(test[, c("drug_id", "cp_time", "cp_dose", "gene_response")],
                                    observed = test$cell_score, predicted = prediction, model = name)
}
metrics <- bind_rows(metrics)
coefs <- as.data.frame(summary(models[[2]])$coefficients)
coefs$term <- rownames(coefs)
# Standard lm p-values are not interpreted: observations within drugs correlate.
saveRDS(list(models = models, metrics = metrics, predictions = bind_rows(predictions),
             train_ids = train_ids, test_ids = setdiff(drug_ids, train_ids), coefficients = coefs),
        "derived/regression.rds")
write_table(metrics, "derived/model_metrics.csv")
print(metrics)

