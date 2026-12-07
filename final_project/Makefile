# Run all targets from the project root. GNU Make >= 4.3 is required for &:
# (grouped targets), so deleting one output reruns its producing script once.
SHELL := /bin/bash
.DEFAULT_GOAL := report
.DELETE_ON_ERROR:

RSCRIPT ?= Rscript
PYTHON ?= python3

# Keep numerical execution reproducible and avoid oversubscribing the container.
export OMP_NUM_THREADS := 1
export OPENBLAS_NUM_THREADS := 1
export MKL_NUM_THREADS := 1

COMMON_R := scripts/common.R config/analysis.json
RAW := source_data/train_features.csv \
       source_data/train_drug.csv \
       source_data/train_targets_scored.csv
PREPARED := derived/prepared.rds derived/audit.csv \
            derived/design_counts.csv derived/data_dictionary.csv
SUMMARIES := derived/condition_summary.csv derived/paired_contrasts.csv \
             derived/summary_stats.rds
PCA := derived/pca.rds
REGRESSION := derived/regression.rds derived/model_metrics.csv
STATISTICAL := derived/statistical_summaries.rds derived/cohort_summary.csv \
               derived/dose_effects.csv derived/association_correlations.csv \
               derived/model_uncertainty.csv derived/prediction_gain.csv
FIGURES := figures/figure1_cell_distributions.png figures/figure1_cell_distributions.pdf \
           figures/figure2_paired_effects.png figures/figure2_paired_effects.pdf \
           figures/figure3_gene_cell_association.png figures/figure3_gene_cell_association.pdf \
           figures/figure4_model_validation.png figures/figure4_model_validation.pdf

.PHONY: all report data analysis pca figures check clean help

all report: report.html report.pdf
data: $(RAW)
	$(PYTHON) scripts/download_data.py --verify
analysis: $(PREPARED) $(SUMMARIES) $(REGRESSION) $(STATISTICAL)
pca: $(PCA)
figures: $(FIGURES)

$(RAW) &: scripts/download_data.py provenance/data_manifest.json
	$(PYTHON) scripts/download_data.py

$(PREPARED) &: $(RAW) scripts/01_prepare.R $(COMMON_R)
	mkdir -p derived
	$(RSCRIPT) --vanilla scripts/01_prepare.R

$(SUMMARIES) &: derived/prepared.rds scripts/02_summaries.R $(COMMON_R)
	$(RSCRIPT) --vanilla scripts/02_summaries.R

$(PCA): derived/prepared.rds scripts/03_pca.R $(COMMON_R)
	$(RSCRIPT) --vanilla scripts/03_pca.R

$(REGRESSION) &: derived/prepared.rds scripts/04_regression.R $(COMMON_R)
	$(RSCRIPT) --vanilla scripts/04_regression.R

$(STATISTICAL) &: derived/prepared.rds derived/regression.rds \
                  scripts/06_statistical_summaries.R $(COMMON_R)
	$(RSCRIPT) --vanilla scripts/06_statistical_summaries.R

$(FIGURES) &: $(STATISTICAL) $(REGRESSION) scripts/05_figures.R $(COMMON_R)
	mkdir -p figures
	$(RSCRIPT) --vanilla scripts/05_figures.R

report.html: report.Rmd assets/report.css scripts/render_report.R \
             $(PREPARED) $(STATISTICAL) $(REGRESSION) $(FIGURES)
	$(RSCRIPT) --vanilla scripts/render_report.R

report.pdf: report.html scripts/render_pdf.py config/environment.yml
	$(PYTHON) scripts/render_pdf.py

check: report.html report.pdf scripts/check_outputs.R
	$(PYTHON) scripts/download_data.py --verify
	$(RSCRIPT) --vanilla scripts/check_outputs.R
	$(PYTHON) scripts/render_pdf.py --check

# Raw downloads are retained so a rebuild does not require another transfer.
clean:
	rm -rf derived figures report.html report.pdf report_files report.knit.md report.utf8.md

help:
	@printf '%s\n' \
	  'make report       Build both HTML and PDF reports (the default target)' \
	  'make report.html  Download/verify data and build the self-contained HTML report' \
	  'make report.pdf   Build the HTML report and print its six-page A4 PDF' \
	  'make data         Obtain the three checksum-verified source CSV files' \
	  'make analysis     Build prepared data, regression, and statistical summaries' \
	  'make pca          Build the optional PCA artifact (not in the main report)' \
	  'make figures      Build all four figures in PNG and PDF format' \
	  'make check        Build both reports and check analysis artifacts and PDF content' \
	  'make clean        Remove derived outputs; keep downloaded source data'
