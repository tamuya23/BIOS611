source("scripts/common.R")

# Statistics are saved by 06_statistical_summaries.R. This script only draws.
s <- readRDS("derived/statistical_summaries.rds")
regression <- readRDS("derived/regression.rds")
d <- s$complete_condition |>
  mutate(cp_time = factor(cp_time, levels = c(24, 48, 72)),
         cp_dose = factor(cp_dose, levels = c("D1", "D2")))
n_drugs <- length(s$complete_drugs)
ink <- "black"
muted <- "black"
dose_fills <- c(D1 = "#999999", D2 = "white")
dose_lines <- c(D1 = "solid", D2 = "dashed")
dose_shapes <- c(D1 = 16, D2 = 21)
dose_labels <- expression(D[1], D[2])

stat_theme <- function() {
  theme_classic(base_size = 15, base_family = "serif") +
    theme(plot.title = element_text(face = "bold", size = 15, color = ink,
                                   margin = margin(b = 8)),
          plot.subtitle = element_text(size = 11.5, color = muted),
          axis.text = element_text(size = 12, color = ink),
          axis.title = element_text(size = 13, color = ink),
          axis.title.x = element_text(margin = margin(t = 9)),
          axis.title.y = element_text(margin = margin(r = 9)),
          axis.line = element_line(linewidth = 0.45, color = ink),
          axis.ticks = element_line(linewidth = 0.4, color = ink),
          panel.grid.major.y = element_line(linewidth = 0.25, color = "#E6E6E6"),
          legend.position = "none", plot.margin = margin(8, 14, 8, 10))
}

# A common, vector-capable layout keeps labels large at report page width.
# The monochrome key is outside the panels, so panel axes remain aligned.
save_panels <- function(plots, stem, title, subtitle, footer,
                        widths = rep(1, length(plots)), width = 10.2,
                        height = 6.0, dose_key = FALSE) {
  draw <- function() {
    grid::grid.newpage()
    grid::pushViewport(grid::viewport(layout = grid::grid.layout(
      4, length(plots),
      heights = grid::unit.c(grid::unit(0.48, "in"), grid::unit(0.32, "in"),
                            grid::unit(1, "null"), grid::unit(0.48, "in")),
      widths = grid::unit(widths, "null"))))
    grid::grid.text(title, x = grid::unit(0.016, "npc"), just = "left",
      gp = grid::gpar(fontsize = 18, fontface = "bold", col = ink, fontfamily = "serif"),
      vp = grid::viewport(layout.pos.row = 1, layout.pos.col = seq_along(plots)))
    grid::grid.text(subtitle, x = grid::unit(0.016, "npc"), just = "left",
      gp = grid::gpar(fontsize = 11.5, col = muted, fontfamily = "serif"),
      vp = grid::viewport(layout.pos.row = 2, layout.pos.col = seq_along(plots)))
    if (!identical(dose_key, FALSE)) {
      grid::pushViewport(grid::viewport(layout.pos.row = 2,
                                       layout.pos.col = seq_along(plots)))
      for (i in 1:2) {
        x <- c(0.83, 0.92)[i]
        if (identical(dose_key, "line")) {
          grid::grid.lines(x = grid::unit(c(x - 0.018, x + 0.018), "npc"),
            y = grid::unit(c(0.5, 0.5), "npc"),
            gp = grid::gpar(col = ink, lwd = 1.3, lty = unname(dose_lines[i])))
          grid::grid.points(x = x, y = 0.5, pch = unname(dose_shapes[i]),
            size = grid::unit(2.4, "mm"), gp = grid::gpar(col = ink, fill = "white"))
        } else {
          grid::grid.rect(x = x, width = 0.022, height = 0.4,
            gp = grid::gpar(fill = unname(dose_fills[i]), col = ink, lwd = 0.8))
        }
        grid::grid.text(dose_labels[i], x = x + 0.024, just = "left",
          gp = grid::gpar(fontsize = 11.5, col = ink, fontfamily = "serif"))
      }
      grid::popViewport()
    }
    for (i in seq_along(plots)) {
      print(plots[[i]], newpage = FALSE,
        vp = grid::viewport(layout.pos.row = 3, layout.pos.col = i))
    }
    grid::grid.text(footer, x = grid::unit(0.016, "npc"), just = "left",
      gp = grid::gpar(fontsize = 10.5, col = muted, lineheight = 1.2,
                      fontfamily = "serif"),
      vp = grid::viewport(layout.pos.row = 4, layout.pos.col = seq_along(plots)))
    grid::popViewport()
  }
  png(paste0("figures/", stem, ".png"), width = width, height = height,
      units = "in", res = 300, bg = "white")
  draw(); invisible(dev.off())
  cairo_pdf(paste0("figures/", stem, ".pdf"), width = width,
            height = height, bg = "white")
  draw(); invisible(dev.off())
}

# 1. A transparent coordinate zoom reveals the central distribution.
# The box/violin statistics use every value; the adjacent panel shows all tails.
position <- position_dodge(width = 0.78)
base1 <- ggplot(d, aes(cp_time, cell_score, fill = cp_dose)) +
  geom_hline(yintercept = 0, linetype = "dashed", linewidth = 0.5, color = muted) +
  scale_fill_manual(values = dose_fills) +
  labs(x = "Treatment duration (hours)", y = "Cell score relative to controls") +
  stat_theme()
p1a <- base1 +
  geom_violin(position = position, width = 0.75, trim = TRUE, scale = "width",
              alpha = 0.45, color = "#777777", linewidth = 0.35, adjust = 0.8) +
  geom_boxplot(position = position, width = 0.16, outlier.shape = NA,
               linewidth = 0.5, alpha = 1, color = ink) +
  scale_y_continuous(breaks = seq(-2, 1, 0.5)) +
  coord_cartesian(ylim = c(-2, 1)) +
  labs(title = "A  Central range enlarged")
p1b <- base1 +
  geom_boxplot(position = position, width = 0.52, linewidth = 0.5,
               outlier.alpha = 0.25, outlier.size = 0.6, alpha = 1, color = ink) +
  scale_y_continuous(breaks = seq(-14, 2, 2)) +
  labs(title = "B  Full range", y = NULL)
zoom_fraction <- mean(d$cell_score >= -2 & d$cell_score <= 1)
save_panels(list(p1a, p1b), "figure1_cell_distributions",
  "Cell-score distributions by dose and time",
  paste0(format(n_drugs, big.mark = ","), " drugs measured in every condition"),
  sprintf("Boxes show medians and the middle 50%%; violin width shows density. Dashed line: control mean = 0.\n%.1f%% of values lie between -2 and 1. Panel B retains the full range; all values are used in calculations.",
          100 * zoom_fraction),
  widths = c(0.68, 0.32), height = 6.15, dose_key = "fill")

# 2. The same complete drug cohort supplies both means and paired effects.
cs <- s$cohort_summary
p2a <- ggplot(cs, aes(cp_time, mean_cell, group = cp_dose)) +
  geom_hline(yintercept = 0, linetype = "dashed", linewidth = 0.5, color = muted) +
  geom_line(aes(linetype = cp_dose), linewidth = 0.85, color = ink) +
  geom_errorbar(aes(ymin = lower, ymax = upper), width = 1.7, linewidth = 0.8, color = ink) +
  geom_point(aes(shape = cp_dose, fill = cp_dose), size = 3, stroke = 0.9, color = ink) +
  scale_linetype_manual(values = dose_lines) +
  scale_shape_manual(values = dose_shapes) +
  scale_fill_manual(values = c(D1 = ink, D2 = "white")) +
  scale_x_continuous(breaks = c(24, 48, 72), limits = c(21, 75)) +
  scale_y_continuous(breaks = seq(-0.8, 0, 0.2), limits = c(-0.86, 0.03)) +
  labs(title = "A  Mean cell score", x = "Treatment duration (hours)",
       y = "Mean cell score relative to controls") + stat_theme()
effects <- s$dose_effects |>
  mutate(time_label = factor(paste0(cp_time, " h"), levels = c("72 h", "48 h", "24 h")))
p2b <- ggplot(effects, aes(mean_difference, time_label)) +
  geom_vline(xintercept = 0, linetype = "dashed", linewidth = 0.5, color = muted) +
  geom_segment(aes(x = lower, xend = upper, yend = time_label),
               linewidth = 1.0, color = ink) +
  geom_point(size = 3.4, color = ink) +
  geom_text(aes(x = upper + 0.035, label = sprintf("%.2f", mean_difference)),
            hjust = 0, size = 4.1, color = ink, family = "serif") +
  scale_x_continuous(limits = c(-0.04, 0.72), breaks = seq(0, 0.6, 0.2)) +
  scale_y_discrete(expand = expansion(add = 0.75)) +
  labs(title = "B  Paired dose difference",
       x = expression(paste("Difference in cell score (", D[2] - D[1], ")")), y = NULL) +
  stat_theme()
save_panels(list(p2a, p2b), "figure2_paired_effects",
  "Dose differences within the same drugs",
  paste0(format(n_drugs, big.mark = ","), " paired drugs; dots and bars show estimates with 95% intervals"),
  "Intervals: 2,000 paired-drug bootstrap resamples, with control references fixed.\nPositive differences mean higher scores in the second dose category. Numerical concentrations were not reported.",
  widths = c(0.55, 0.45), height = 5.8, dose_key = "line")

# 3. One observation per drug avoids treating its six conditions as independent.
avg <- s$drug_averages
line <- s$association$line
corr <- s$association$correlations
pearson <- corr[corr$method == "Pearson r", ]
spearman <- corr[corr$method == "Spearman rho", ]
annotation <- sprintf("Pearson r = %.2f  (95%% CI %.2f to %.2f)\nSpearman rho = %.2f  (95%% CI %.2f to %.2f)",
  pearson$estimate, pearson$lower, pearson$upper,
  spearman$estimate, spearman$lower, spearman$upper)
p3 <- ggplot(avg, aes(gene_response, cell_score)) +
  geom_hline(yintercept = 0, linetype = "dashed", linewidth = 0.45, color = "#777777") +
  geom_ribbon(data = line, inherit.aes = FALSE,
              mapping = aes(x = gene_response, ymin = lower, ymax = upper),
              fill = "#D0D0D0", alpha = 1) +
  geom_point(color = ink, alpha = 0.30, size = 1.35, stroke = 0) +
  geom_line(data = line, aes(gene_response, fitted), inherit.aes = FALSE,
            color = ink, linewidth = 0.9) +
  annotate("label", x = Inf, y = Inf, label = annotation, hjust = 1.05, vjust = 1.35,
           size = 4.2, lineheight = 1.3, color = ink, fill = "white", linewidth = 0,
           family = "serif") +
  labs(x = "Average gene-expression departure (RMS)",
       y = "Average cell score relative to controls") +
  stat_theme() +
  theme(panel.grid.major.x = element_line(linewidth = 0.25, color = "#E6E6E6"))
save_panels(list(p3), "figure3_gene_cell_association",
  "Gene-expression departure and cell score",
  paste0("One point per drug (n = ", format(n_drugs, big.mark = ","), "); each value averages all six dose/time conditions"),
  "Solid line: descriptive linear regression. Shading: pointwise 95% bootstrap interval for the fitted mean.\nBoth correlations use drug averages; the smaller rank correlation shows that the linear pattern is not uniform.",
  height = 6.0)

# 4. Predictions retain the original split; uncertainty resamples held-out drugs.
metrics <- s$validation$metrics
model_names <- metrics$model
test <- regression$predictions |> filter(model == model_names[2])
lim <- range(c(test$observed, test$predicted))
lim <- lim + c(-1, 1) * diff(lim) * 0.04
p4a <- ggplot(test, aes(observed, predicted)) +
  geom_abline(intercept = 0, slope = 1, linetype = "dashed", color = ink, linewidth = 0.7) +
  geom_point(color = ink, size = 1.25, alpha = 0.30, stroke = 0) +
  coord_equal(xlim = lim, ylim = lim, expand = FALSE) +
  scale_x_continuous(breaks = seq(-12, 2, 4)) +
  scale_y_continuous(breaks = seq(-12, 2, 4)) +
  labs(title = "A  Model including gene response", x = "Observed cell score", y = "Predicted cell score") +
  stat_theme() +
  theme(panel.grid.major.x = element_line(linewidth = 0.25, color = "#E6E6E6"))
metrics$display <- factor(c("Dose + time", "+ gene response"),
                           levels = c("+ gene response", "Dose + time"))
gain <- s$validation$improvement
reduction <- gain[gain$statistic == "rmse_reduction", ]
stopifnot(nrow(reduction) == 1L)
p4b <- ggplot(metrics, aes(RMSE, display)) +
  geom_segment(aes(x = lower, xend = upper, yend = display), linewidth = 1.1, color = ink) +
  geom_point(aes(shape = display), size = 3.6, color = ink, fill = "white", stroke = 0.9) +
  geom_text(aes(label = sprintf("%.2f", RMSE)), color = ink, vjust = -1.1, size = 4.2,
            family = "serif") +
  scale_shape_manual(values = c("+ gene response" = 16, "Dose + time" = 21)) +
  scale_x_continuous(limits = c(0, 1.6), breaks = seq(0, 1.5, 0.5)) +
  scale_y_discrete(expand = expansion(add = c(1.6, 0.6))) +
  annotate("text", x = 0.03, y = 0.03, hjust = 0, vjust = 0,
    label = sprintf("RMSE reduction = %.2f\n95%% CI %.2f to %.2f", reduction$estimate, reduction$lower, reduction$upper),
    size = 4.2, color = ink, lineheight = 1.35, family = "serif") +
  labs(title = "B  Test prediction error", x = "RMSE (lower is better)", y = NULL) +
  stat_theme() + theme(panel.grid.major.y = element_blank())
save_panels(list(p4a, p4b), "figure4_model_validation",
  "Prediction for drugs excluded from model fitting",
  paste0(metrics$test_drugs[1], " test drugs; ", format(metrics$test_conditions[1], big.mark = ","),
         " drug-condition observations; each drug has equal total weight"),
  "Panel A: dashed line is perfect prediction. Panel B: dots are RMSE estimates with 95% bootstrap intervals.\nThe same test drugs are resampled for both models; fitted models and the training/test split stay fixed.",
  widths = c(0.55, 0.45), height = 6.15)
message("Saved four statistical figures as 300-dpi PNGs and vector PDFs.")
