# Drug exposure and cellular response in the MoA dataset

For a Chinese guide to the submission and rehearsal files, start with
[`START_HERE_zh.md`](START_HERE_zh.md). The editable English deck and bilingual
rehearsal materials are in [`presentation/`](presentation/README.md).

BIOS 611 final project. This project asks whether dose and treatment duration
are associated with cellular-response measurements in Kaggle's **Mechanisms
of Action (MoA) Prediction** dataset. It also examines the association between
gene-expression changes and cell-viability scores, then tests whether the gene
summary improves linear-regression predictions for held-out drugs.

The report contains four statistical figures:

1. Cell-score distributions, with a central view and a separate full-range view.
2. Mean cell scores over time and paired D2-minus-D1 differences, with bootstrap intervals.
3. Gene-expression departure versus cell score, with one point per drug and a fitted regression line.
4. Predictions for held-out drugs and a comparison of model errors, with bootstrap intervals.

The first three figures use the same 3,084 drugs measured in all six dose/time
conditions. This keeps changes in the mix of drugs from driving the exposure
comparisons. The prediction analysis uses all eligible treated drugs and keeps
each drug entirely in either training or testing. PCA remains available as an
optional analysis; it is not part of the report's four main figures.

## Build and read the report

Install Docker, open a terminal in this repository, and run:

```bash
docker build -t moa-final-project .
docker run --rm --user "$(id -u):$(id -g)" \
  -v "$PWD:/project" -w /project \
  moa-final-project make report
```

Open `report.pdf` for the six-page A4 report, or open `report.html` in a web
browser. Both are built from `report.Rmd` by the same Make pipeline. The HTML
is self-contained, so it can be copied without its `figures/` directory.
Figures are also written separately as PNG and PDF files in `figures/`.
The PDF renderer uses WeasyPrint, the HTML's print styles, and packaged
DejaVu fonts. It does not require a manual browser-print step or LaTeX.
`make report.pdf` builds both files because the PDF depends on the HTML.

The first build needs an internet connection to download the software and three
source CSV files. Subsequent report builds reuse the downloaded data. The
container uses GNU Make 4.4.1 and a versioned official micromamba image.
R, the directly used R packages, and the PDF tools match the native validation
environment; their specifications are in `config/environment.yml`. Transitive
dependencies are resolved by conda-forge, so this is not a complete binary
environment lock.

On macOS, use the commands above from Terminal with Docker Desktop running. On
Windows, run them in WSL2 from the project directory. For a consistent Linux
x86-64 environment on Apple Silicon, add `--platform linux/amd64` to both the
`docker build` and `docker run` commands.

For an interactive terminal in the same environment:

```bash
docker run --rm -it --user "$(id -u):$(id -g)" \
  -v "$PWD:/project" -w /project \
  moa-final-project bash
```

To build natively with the declared R, Python, PDF, and font dependencies:

```bash
micromamba create -n moa -f config/environment.yml
micromamba run -n moa make report
micromamba run -n moa make check
```

If only the R dependencies are installed, `make report.html` can build the
HTML report; the PDF target also needs the declared WeasyPrint, pypdf, and
DejaVu font dependencies.

## Data and provenance

The original data source is the
[Kaggle MoA competition](https://www.kaggle.com/competitions/lish-moa/data).
The analysis uses these training tables:

| File | Role |
| --- | --- |
| `train_features.csv` | Sample identifier, treatment/control status, duration, dose, gene-expression features, and cell-viability assay features. |
| `train_drug.csv` | Drug identifiers used to recognize repeated measurements of the same compound. |
| `train_targets_scored.csv` | Binary mechanism-of-action labels used to describe the dataset. |

`make data` downloads a public
[archived mirror](https://github.com/pablormier/kaggle-lish-moa-annotated/tree/dd5df1650c25c88617759cf07506372f7f9a0a64/dataset/kaggle)
at a fixed Git commit. `provenance/data_manifest.json` records the exact URLs,
file sizes, and SHA-256 checksums for the archives and extracted CSV files.
`scripts/download_data.py` verifies those checksums. The files are written to
`source_data/`; the large source files are not stored in this Git repository.

The mirror is a download route, not the original data producer. Consult the
[official competition rules](https://www.kaggle.com/competitions/lish-moa/rules)
for the data's terms. Downloaded official Kaggle copies can also be placed in
`source_data/` using these exact filenames; the validation and preparation
steps check the required columns and identifiers.

The report describes the data dimensions and quality checks. Assay features
are processed measurements, not directly interpretable percentages of living
cells. Dose categories do not establish comparable absolute concentrations
across compounds. Repeated observations are handled at the drug level in the
exposure comparisons and prediction evaluation.

## How the project is organized

The whole project is organized as a Makefile. Each analysis script has explicit
file inputs and outputs, and all paths are relative to the project root.

| Stage | Script | Main outputs |
| --- | --- | --- |
| Download and verify | `scripts/download_data.py` | `source_data/*.csv` |
| Validate and prepare | `scripts/01_prepare.R` | `derived/prepared.rds`, audit, design counts, data dictionary |
| Summarize responses | `scripts/02_summaries.R` | Condition summaries and within-drug contrasts |
| Fit and evaluate regression | `scripts/04_regression.R` | Regression results and held-out prediction metrics |
| Estimate uncertainty | `scripts/06_statistical_summaries.R` | `derived/statistical_summaries.rds`, complete-cohort summaries, paired dose effects, correlation intervals, model-error intervals, prediction-gain intervals |
| Draw figures | `scripts/05_figures.R` | Four PNG figures and four PDF versions |
| Assemble report | `scripts/render_report.R` | `report.html` |
| Print and validate PDF | `scripts/render_pdf.py` | `report.pdf` from the same HTML and print styles |
| Optional PCA | `scripts/03_pca.R` | `derived/pca.rds`; separate from the main report |

Useful targets, executed in the container or the declared native environment:

```bash
make data          # Download and verify the required CSV files
make analysis      # Rebuild derived data and statistical analyses
make pca           # Run the optional PCA analysis
make figures       # Rebuild the four figures
make report        # Build both HTML and PDF reports; also the default target
make report.html   # Build the self-contained HTML report
make report.pdf    # Build HTML, then render its A4 PDF
make check         # Verify the analysis, HTML, PDF pages, and embedded figures
make clean         # Delete reproducible outputs; retain source data
```

Make rebuilds affected downstream outputs after a script or input changes.
Grouped targets ensure that a script producing several files runs only once,
including during `make -j2`. Do not delete `source_data/` merely to rebuild
figures or the report.

The figure files are `figure1_cell_distributions`, `figure2_paired_effects`,
`figure3_gene_cell_association`, and `figure4_model_validation`, each with
`.png` and `.pdf` versions. The statistical summary script also writes
`cohort_summary.csv`, `dose_effects.csv`, `association_correlations.csv`,
`model_uncertainty.csv`, and `prediction_gain.csv` to `derived/`.

Bootstrap samples resample whole drugs, preserving the pairing across
conditions. The association plot first averages each complete drug over its
six conditions, so repeated measurements are not counted as independent
points. Its regression band describes uncertainty in the fitted mean, not
the spread of individual drugs. Model-error intervals resample the same test
drugs for both models; they are conditional on the fitted models and the
chosen training/test split. They do not estimate uncertainty from repeatedly
refitting the entire analysis.

## Development and reproducibility

Start from a fresh clone to test reproducibility. If the project was supplied
as a Git bundle, create a working repository with:

```bash
git clone /path/to/moa-final-project.bundle moa-final-project
cd moa-final-project
```

If you received the project ZIP with its `.git` directory, extract it and open
that directory instead. A repository created from either form can be pushed
to your own GitHub or GitLab remote; no remote URL is assumed here.

For an isolated container verification, run:

```bash
bash scripts/verify_docker.sh
```

This checks the committed source in a fresh temporary Git clone, builds the
Docker image, regenerates both reports, and compares numeric results across
two clean builds. It leaves the original working directory's results intact.
It needs a clean Git working tree and a running local Docker engine. Platform
choices, logs, rootless Docker, macOS, and WSL2 are covered in
[`docs/reproducibility.md`](docs/reproducibility.md).

For a manual check, build the Docker image, then run `make clean`,
`make report.pdf`, and `make check` inside the container. A second
`make report.pdf` should report that the target is up to date.
The code fixes random seeds for sampling and
evaluation, and uses drug identifiers to keep the same compound out of both
training and test sets.

The course requirements and relevant lecture links are mapped in
[`docs/course_alignment.md`](docs/course_alignment.md). This repository
contains the source needed to regenerate the analysis. Validation claims
should be read together with the supplied build/validation record; a working
native R build alone is not evidence that Docker was executed.
See [`docs/validation.md`](docs/validation.md) for the completed checks and
[`docs/reading_guide_zh.md`](docs/reading_guide_zh.md) for a short Chinese
walkthrough of the analysis.
