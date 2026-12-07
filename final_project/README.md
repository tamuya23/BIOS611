# Drug exposure and cellular response in the MoA dataset

This project asks how cell-response scores differ across recorded dose and time
categories, and whether gene-expression information improves prediction for
held-out drugs. It uses the public Kaggle Mechanisms of Action (MoA) training
files. The report contains four statistical figures, a description of the data,
control-based score construction, linear regression, uncertainty estimates,
conclusions and future directions.

## Build the report with Docker

From the project directory (`final_project/` in the BIOS611 repository), with
Docker running:

```bash
docker build --platform linux/amd64 -t moa-final-project .
docker run --rm --platform linux/amd64 \
  --user "$(id -u):$(id -g)" \
  -v "$PWD:/project" -w /project \
  moa-final-project make report.pdf
```

The first command installs the declared R/Python dependencies and the LaTeX
packages needed to compile the report. The second downloads and verifies the
input data, runs the analysis, creates the figures and writes `report.pdf`.
The amd64 platform also runs through Docker Desktop's emulation on Apple
Silicon. Internet access is needed to build the image and obtain the inputs.

To check the outputs or rebuild after cleaning:

```bash
docker run --rm --platform linux/amd64 \
  --user "$(id -u):$(id -g)" \
  -v "$PWD:/project" -w /project \
  moa-final-project make check

docker run --rm --platform linux/amd64 \
  --user "$(id -u):$(id -g)" \
  -v "$PWD:/project" -w /project \
  moa-final-project make clean
```

`make clean` removes generated analysis/report artifacts and retains downloaded
raw data. The submitted `report.pdf`, `report.tex` and four PNG/PDF figure pairs
are included in Git for direct inspection. A fresh clone contains no downloaded
raw CSVs or derived analysis data. The scripts use paths relative to this
project directory.

For a full container check in a separate clean clone, run:

```bash
bash scripts/verify_docker.sh
```

That script clones the course repository, selects this project, cleans its
submitted deliverables in the isolated clone, builds the image, runs the
report/check targets, cleans and rebuilds, and compares numerical outputs.
It checks for uncommitted changes only within this project, so unrelated course
files do not prevent verification. It preserves logs and does not clean the
original working directory. See `docs/reproducibility.md` for its options and
rootless-Docker behavior. Actual completed checks are recorded in
`docs/validation.md`; an included Dockerfile is not itself proof of a successful
container run.

## Data

The original source is [Kaggle MoA](https://www.kaggle.com/competitions/lish-moa/data).
The download script obtains three original training tables from a
[fixed public mirror revision](https://github.com/pablormier/kaggle-lish-moa-annotated/tree/dd5df1650c25c88617759cf07506372f7f9a0a64/dataset/kaggle):

| File | Contents |
| --- | --- |
| `source_data/train_features.csv` | 23,814 signatures; treatment metadata, 772 gene features and 100 cell features |
| `source_data/train_drug.csv` | Signature-to-drug mapping for repeated-measurement groups |
| `source_data/train_targets_scored.csv` | 206 scored mechanism labels used to describe the dataset |

The mirror revision is pinned, and both archive and CSV SHA-256 hashes are
checked against `provenance/data_manifest.json`. No Kaggle credential is needed
for this download route. The original data remain subject to the
[competition rules](https://www.kaggle.com/competitions/lish-moa/rules).
`source_data/README.md` records the source details. Generated data and raw
training CSVs are excluded from Git.

One original row is a measurement signature. The analysis averages repeated
signatures within each drug, dose and time before comparisons. The first three
figures use the same 3,084 drugs with all six conditions. Models retain the
available conditions for all 3,288 treated drugs; training and testing are split
by drug, with equal total weight per drug. D1/D2 concentrations are unavailable,
and the processed cell score is not a survival percentage.

## Makefile and development

The project is organized as a dependency-aware Makefile. Each analysis script
reads declared inputs and writes explicit intermediate artifacts. Report
rendering reads the completed results; it does not rerun statistical fitting.

| Stage | Source | Outputs |
| --- | --- | --- |
| Download and verify | `scripts/download_data.py` | Three source CSVs |
| Prepare and audit | `scripts/01_prepare.R` | Prepared R object, data dictionary and audit tables |
| Fit and evaluate models | `scripts/04_regression.R` | Regression object and model metrics |
| Estimate uncertainty | `scripts/06_statistical_summaries.R` | Paired effects, associations and bootstrap intervals |
| Draw figures | `scripts/05_figures.R` | Four monochrome figures, each in PNG and vector PDF |
| Compile report | `report.Rmd`, `assets/latex-header.tex`, `scripts/render_report.R`, `scripts/render_pdf.py` | LaTeX source and PDF report |

Useful targets are `make data`, `make analysis`, `make figures`,
`make report.pdf`, `make check` and `make clean`. The R scripts share
`scripts/common.R` and `config/analysis.json`. The random seed, drug-level split
and bootstrap settings are fixed in that configuration. Report equations,
subscripts and tables are typeset by LaTeX; figures use grayscale, line types
and point shapes.

For native development, install the environment in `config/environment.yml`
and a working XeLaTeX/TeX Live installation with the packages declared in the
Dockerfile, then run the same Make targets. The normal reproduction route is
the Docker command above.

## Repository and submission

The project is in the `final_project/` directory of the BIOS611 course
repository. The submission directory is
<https://github.com/tamuya23/BIOS611/tree/main/final_project>.
Run the Make and Docker commands from that directory after cloning the course
repository.

The instructor or TA must be able to clone the submitted repository. The course
[rubric](https://gitlab.com/vincent-toups/outer-planets/-/blob/main/project/rubric.md)
requires Git, a README, a Dockerfile, a Makefile, a detailed data description,
4–6 figures, 1–2 course methods and conclusions/future directions. GitHub and
public visibility are not explicitly mandated. The submission package contains
the project and final report, without presentation or rehearsal materials.
