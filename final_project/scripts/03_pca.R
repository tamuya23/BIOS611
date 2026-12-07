source("scripts/common.R")
prepared <- readRDS("derived/prepared.rds")
X <- prepared$condition_genes
# PCA is descriptive; it is not used as an input to the prediction model.
# Center and scale across drug-condition rows, then diagonalize the covariance
# matrix. This is algebraically the same PCA as prcomp(scale. = TRUE).
scaled <- scale(X, center = TRUE, scale = TRUE)
eig <- eigen(crossprod(scaled) / (nrow(scaled) - 1), symmetric = TRUE)
rotation <- eig$vectors[, 1:10, drop = FALSE]
# A deterministic sign convention avoids arbitrary mirrored plots.
for (j in seq_len(ncol(rotation))) {
  if (rotation[which.max(abs(rotation[, j])), j] < 0) rotation[, j] <- -rotation[, j]
}
scores <- as.data.frame(scaled %*% rotation)
names(scores) <- paste0("PC", seq_len(ncol(scores)))
scores <- bind_cols(prepared$condition, scores)
variance <- data.frame(component = seq_along(eig$values),
                       fraction = pmax(eig$values, 0) / sum(pmax(eig$values, 0)))
variance$cumulative <- cumsum(variance$fraction)
saveRDS(list(scores = scores, variance = variance, rotation = rotation,
             feature_names = colnames(X), center = attr(scaled, "scaled:center"),
             scale = attr(scaled, "scaled:scale")), "derived/pca.rds")
message("First two PCs explain ", round(100 * sum(variance$fraction[1:2]), 1), "% of variance.")

