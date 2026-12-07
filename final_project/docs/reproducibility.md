# Reproducing the submission

## Build outputs and dependencies

The submitted report is `report.pdf`. The build follows this sequence:

1. Download three input CSV files and verify their SHA-256 checksums.
2. Prepare the control-based scores and drug-condition data.
3. Fit the two regression models and calculate the bootstrap summaries.
4. Draw four figures as monochrome PNG files and vector PDF files.
5. Knit `report.Rmd` to `report.tex`, then compile it with XeLaTeX.

Equations and mathematical subscripts are LaTeX. Tables use the LaTeX
`booktabs` package, and the report includes the vector PDF versions of the
figures. The build has no browser, HTML-to-PDF, or manual printing step.

`config/environment.yml` pins the direct R packages, Pandoc, Make, and Python
PDF-validation dependencies. The Dockerfile installs XeLaTeX, the required
TeX packages, and Noto fonts for the figure labels. `config/latex.json`
specifies the compiler and repeat-pass limit.
Make records the file dependencies between download, preparation, analysis,
figures, LaTeX source, and the final PDF.

The source data are fetched automatically; a Kaggle login is not required for
the checksum-verified public mirror recorded in `provenance/data_manifest.json`.
The first image build and first data download require internet access.

## Build with Docker

Run these commands from the project root (`final_project/` within the BIOS611
course repository) using a local Docker engine or Docker Desktop. Windows
users should use a WSL2 terminal with Docker integration.

```bash
docker build --platform linux/amd64 -t moa-final-project .
docker run --rm --platform linux/amd64 --user "$(id -u):$(id -g)" \
  -v "$PWD:/project" -w /project moa-final-project make report.pdf
docker run --rm --platform linux/amd64 --user "$(id -u):$(id -g)" \
  -v "$PWD:/project" -w /project moa-final-project make check
```

Open `report.pdf`. Its intermediate source, `report.tex`, remains available for
inspection. The PDF, LaTeX source and four PNG/PDF figure pairs are included in
Git for direct reading. `make` and `make report` also build the PDF. `make help` lists the
other targets. `make clean` removes the generated report, figures, and derived
data while retaining the downloaded, checksum-verified inputs.

For an already configured rootless Docker engine, use `--user 0:0` in the
manual run commands. The automated verifier below detects this configuration.
The default validation platform is `linux/amd64`; `linux/arm64` has not been
validated for this project.

## Check a fresh Git clone

The course's reproducibility check starts from a fresh checkout. After
committing the intended source files, run:

```bash
bash scripts/verify_docker.sh
```

The script needs Git, a running local Docker engine, and internet access. A
public GitHub repository is not needed: it clones the local Git repository.
It checks the committed version and stops if uncommitted changes within this
project would make that version differ from the working copy. Unrelated course
files, including untracked assignments, do not prevent the check.

The verifier:

1. Creates an isolated clone of the repository, selects the project directory,
   and confirms raw CSVs and derived analysis data are absent.
2. Builds the supplied Dockerfile, removes the submitted report and figure
   deliverables with `make clean` only inside the isolated project, and runs
   `make -j2 check` in the container.
3. Confirms that `make -q report.pdf` requires no additional work.
4. Runs `make clean` in the isolated clone, then builds and checks it again in
   the same container image.
5. Compares all nine numerical CSV tables byte for byte between the builds.
6. Saves the regenerated PDF, LaTeX source, figures, commit and image IDs,
   checks, and logs in `validation/docker-<UTC timestamp>-<PID>/`.

Only successful completion writes `PASS` to `status.txt`. A failure writes
`FAIL` and retains the isolated clone for diagnosis. The original working
copy is never cleaned. The image is retained, and the script prints its
optional cleanup command. Additional options are documented by:

```bash
bash scripts/verify_docker.sh --help
```

## Validation status

The native R analysis was rebuilt from downloaded, verified inputs. All nine
numerical CSV outputs matched the previous analysis byte for byte. The
submission uses the four regenerated monochrome statistical figures and a
native XeLaTeX build. The exact build and PDF-validation record is in
`docs/validation.md`.

On 2026-12-07, the Docker image build and two complete container builds
passed for `linux/amd64` in an isolated course-repository layout. The
incremental check passed and all nine numerical CSV tables were byte-identical
between those builds. The regenerated seven-page report was checked, and its
LaTeX source exactly matches the submitted source. Full details and source
hashes are in `docs/validation.md` and
`provenance/docker_build/verification.json`. Native `linux/arm64` execution
has not been verified. No external or private local data files are needed.
