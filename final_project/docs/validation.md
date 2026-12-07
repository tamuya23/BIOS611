# Submission validation record

## Analysis and figures

The three source CSVs were downloaded from the pinned public mirror and
passed their archive and CSV SHA-256 checks. The native R pipeline regenerated
the data preparation, regression and 2,000-resample drug-level bootstrap
analysis. All nine numerical CSV outputs were byte-identical to the earlier
analysis; the formatting changes did not change the scientific results.

The four monochrome figures preserve the 3,084 complete drugs in the
descriptive comparisons and all 3,779 held-out drug-condition observations
in the prediction plot. Both distribution panels use the same 18,504 rows.
Plotted mean, paired-difference, fitted-mean and RMSE interval endpoints were
checked against their saved summaries. Training and test drug identifiers
are disjoint, and the prediction metrics give each test drug equal total
weight.

All four PNGs and rasterized PDF figures have equal red, green and blue
channels. The vector figures were also inspected visually. Dose categories
use grayscale, solid/dashed lines, and filled/open symbols. Mathematical
labels have proper subscripts rather than literal underscore characters.

## LaTeX report

The report is generated as `report.Rmd` → `report.tex` → `report.pdf`.
XeLaTeX typesets the equations, mathematical subscripts and two booktabs
tables, and includes the four vector PDF figures. The final document has
seven portrait A4 pages with black text on white pages.

Every page was inspected for legibility, clipped text, overlapping elements,
formula formatting and table layout. Each results subsection keeps its
figure with the explanatory text. The PDF validator checks the page
structure, required sections, four figure captions, vector-figure references
and genuine LaTeX mathematics. `make -j2 check` completed successfully in the
native environment.

## Fresh-clone native build

On 2026-12-07, source commit
`58336ee81dfec78bb9e877b94ad81a6eafc92e94` was checked out in a new
isolated Git clone. The three raw CSVs, derived data, figures, LaTeX source
and PDF were all absent before the build. The clone downloaded and verified
the inputs, then `make -j2 check` exited 0. The generated PDF has seven A4
pages, four vector figures and correctly typeset mathematics.

`make -q report.pdf` then exited 0. All nine numerical CSV tables were
byte-identical to the working analysis, and both initial and final Git
status were clean. Every rendered PDF page and its extracted text also
matched the visually reviewed report. The delivered PDF and figures were
copied from this fresh build.

`provenance/native_build/verification.json` records the commit, initial
absence checks, exit codes, table SHA-256 hashes and final status. The same
directory contains the build logs, runtime versions and page-appearance
checks. A later documentation-only commit records this completed validation;
it does not change the tested build or analysis code.

## Docker validation in the course-repository layout

On 2026-12-07, Docker Engine 29.7.2 built the final-submission Dockerfile for
`linux/amd64` and passed `scripts/verify_docker.sh` end to end. This check used
an isolated preflight Git repository with the project in `final_project/` and
an unrelated untracked file outside it. The verifier accepted that unrelated
file, cloned the committed project, and cleaned only the clone's submitted
PDF, LaTeX source and figures before building.

The image build, first `make -j2 check`, incremental `make -q report.pdf`,
`make clean`, second `make -j2 check`, and all nine byte-for-byte table
comparisons exited 0. Both builds verified all three source-data checksums.
The regenerated report has seven A4 pages and four vector figures, and its
`report.tex` is byte-identical to the submitted LaTeX source. The regenerated
figure pages were also visually checked for English labels, monochrome
appearance, correctly typeset mathematics, and unclipped layout.

`provenance/docker_build/verification.json` records the preflight commit,
image ID, exit codes, table hashes and hashes of every tested build source.
The adjacent logs record both builds and the table comparison. This is a
local preflight commit, not a commit in the BIOS611 course history. Build
sources remain unchanged; later documentation and provenance additions do
not alter the tested pipeline.

Six table hashes also match the archived native build exactly. The three
regression-related tables differ across environments only in floating-point
last digits; comparison with the earlier container results is within
`1e-12`. This does not change the generated LaTeX source or reported values.
All nine tables are byte-identical between the two new container builds.
The submitted PDF and figure files are retained from the original final ZIP.

## English-only submission check

All project filenames and UTF-8 text files were scanned for Chinese Han
characters. Text and metadata from the report and four figure PDFs were
checked, as were text metadata and visible labels in the four PNG figures.
No Chinese text or Chinese helper materials were found. The seven report
pages and all four standalone figures were visually reviewed.

## Provenance and execution scope

The preceding native-build record is historical evidence from the original
submission package. Its commit belongs to that package's original Git
history; the nested `.git` was deliberately excluded when integrating into
BIOS611. `provenance/submission_package.json` records the exact ZIP and report
hashes. The project is submitted in the existing course repository at
<https://github.com/tamuya23/BIOS611/tree/main/final_project>.

Docker is the tested reproduction route. Native execution requires GNU Make
4.3 or later, the declared R/Python/Pandoc dependencies and XeLaTeX. The first
image build and data download require internet access. The tested platform
is `linux/amd64`; a native `linux/arm64` image has not been verified.
