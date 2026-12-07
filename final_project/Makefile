# Run from the project root. GNU Make >= 4.3 supports grouped outputs (&:).
SHELL := /bin/bash
.DEFAULT_GOAL := report.pdf
.DELETE_ON_ERROR:

RSCRIPT ?= Rscript
PYTHON ?= python3

export OMP_NUM_THREADS := 1
export OPENBLAS_NUM_THREADS := 1
export MKL_NUM_THREADS := 1

COMMON_R := scripts/common.R config/analysis.json
RAW := source_data/train_features.csv source_data/train_drug.csv \
       source_data/train_targets_scored.csv
PREPARED := derived/prepared.rds derived/audit.csv derived/design_counts.csv \
            derived/data_dictionary.csv
REGRESSION := derived/regression.rds derived/model_metrics.csv
STATISTICAL := derived/statistical_summaries.rds derived/cohort_summary.csv \
               derived/dose_effects.csv derived/association_correlations.csv \
               derived/model_uncertainty.csv derived/prediction_gain.csv
FIGURES := figures/figure1_cell_distributions.png figures/figure1_cell_distributions.pdf \
           figures/figure2_paired_effects.png figures/figure2_paired_effects.pdf \
           figures/figure3_gene_cell_association.png figures/figure3_gene_cell_association.pdf \
           figures/figure4_model_validation.png figures/figure4_model_validation.pdf

.PHONY: all report data analysis figures check clean help
all report: report.pdf
data: $(RAW)
	$(PYTHON) scripts/download_data.py --verify
analysis: $(PREPARED) $(REGRESSION) $(STATISTICAL)
figures: $(FIGURES)

$(RAW) &: scripts/download_data.py provenance/data_manifest.json
	$(PYTHON) scripts/download_data.py

$(PREPARED) &: $(RAW) scripts/01_prepare.R $(COMMON_R)
	mkdir -p derived
	$(RSCRIPT) --vanilla scripts/01_prepare.R

$(REGRESSION) &: derived/prepared.rds scripts/04_regression.R $(COMMON_R)
	$(RSCRIPT) --vanilla scripts/04_regression.R

$(STATISTICAL) &: derived/prepared.rds derived/regression.rds scripts/06_statistical_summaries.R $(COMMON_R)
	$(RSCRIPT) --vanilla scripts/06_statistical_summaries.R

$(FIGURES) &: $(STATISTICAL) $(REGRESSION) scripts/05_figures.R $(COMMON_R)
	mkdir -p figures
	$(RSCRIPT) --vanilla scripts/05_figures.R

report.tex: report.Rmd assets/latex-header.tex scripts/render_report.R $(PREPARED) $(STATISTICAL) $(REGRESSION) $(FIGURES)
	$(RSCRIPT) --vanilla scripts/render_report.R

report.pdf: report.tex scripts/render_pdf.py config/latex.json config/environment.yml
	$(PYTHON) scripts/render_pdf.py

check: report.pdf scripts/check_outputs.R
	$(PYTHON) scripts/download_data.py --verify
	$(RSCRIPT) --vanilla scripts/check_outputs.R
	$(PYTHON) scripts/render_pdf.py --check

# Keep checksum-verified source downloads for the next build.
clean:
	rm -rf derived figures report.pdf report.tex report.log report.aux report.out report.toc report.xdv report.synctex.gz report.knit.md report.utf8.md report_files

help:
	@printf '%s\n' \
	  'make report.pdf  Download/check data, analyze, draw four figures, and typeset the LaTeX PDF' \
	  'make data        Obtain the three checksum-verified source CSV files' \
	  'make analysis    Build prepared data, models, and statistical summaries' \
	  'make figures     Build the four black-and-white figures as PNG and PDF' \
	  'make report.tex  Knit the R Markdown report and write its LaTeX source' \
	  'make check       Build and check the analysis and PDF report' \
	  'make clean       Remove generated analysis/report files; retain verified data'
