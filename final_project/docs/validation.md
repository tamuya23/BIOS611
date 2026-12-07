# Validation record

## Presentation and rehearsal materials

- The final ten-slide deck has eight main slides and two backups, with seven
  native chart objects, one native table, and seven embedded chart-data workbooks.
- Checked chart caches against their workbook ranges and verified the original
  3,084 association points and 3,779 held-out prediction points were retained.
- Opened/exported the actual PPTX through LibreOffice and visually inspected
  all ten resulting PDF pages. Corrected missing-series and transparency
  interoperability issues before packaging; all boxes, intervals, points and
  reference lines are present in the final export.
- Inspected all fourteen pages of the bilingual rehearsal guide and updated
  the four figure thumbnails to match the final presentation charts.
- The supplied deck is an editable snapshot of the R results. The report
  pipeline remains independent of the presentation-authoring tools.
- Microsoft PowerPoint was not available for a native application test.
  Presentation counts and its file hash are recorded in
  `provenance/presentation_validation.json`.

## Statistical-figure revision

- The three original input tables passed their pinned archive/CSV SHA-256
  checks. Score preparation and the original drug-level training/test split
  were retained.
- Executed the complete-drug statistical analysis: 3,084 drugs, all six
  dose/time conditions, and 2,000 bootstrap resamples at the drug level.
- Checked that paired contrasts match direct D2-minus-D1 differences and
  that test RMSE equals the square root of mean per-drug squared error.
- Confirmed disjoint training/test drug IDs, valid interval ordering, and
  exactly four embedded figures in the self-contained HTML report.
- Inspected all four 300-dpi PNGs, their vector PDF versions, and the six-page
  report PDF. The PDF is a print export of the same HTML report.
- Created an isolated fresh Git clone with no raw CSVs, derived files, or
  figures. The build downloaded and verified all three inputs and regenerated
  preparation, regression, bootstrap summaries, and the four figures.
- That fresh build revealed a reference to an old figure filename in the
  rendering precondition. The precondition now explicitly checks all four
  current figures and their statistical summaries. After the correction,
  `make -j2 check` passed at commit `a5d2b89` without any old figure or PCA
  artifact present.
- Compared `cohort_summary.csv`, `dose_effects.csv`,
  `association_correlations.csv`, `model_uncertainty.csv`,
  `prediction_gain.csv`, and `model_metrics.csv` between the fresh clone and
  working project. All six were byte-identical.
- A subsequent `make report.html` correctly reported the target up to date.

The earlier project version was also tested by deleting a generated figure;
Make scheduled only the affected plotting and report steps. The revised
figures retain the same grouped-output rule.

## PDF build integration

- Added WeasyPrint 70.0, pypdf 7.2.0, and DejaVu 2.37 to the declared
  environment. The frozen installation plans replaced no existing packages;
  all 165 pre-existing packages, including R and its packages, retained their
  versions and builds.
- `make report.pdf` now renders the HTML source, then creates the PDF with
  `scripts/render_pdf.py`. It uses the existing A4 margins and section breaks
  plus explicit packaged fonts and page numbers.
- The PDF validator parses every page and image stream, checks portrait A4
  dimensions, confirms the report title and four figure captions, and checks
  that four distinct figure images are embedded. The validator runs both
  during rendering and as part of `make check`.
- Native execution and visual inspection of the first page, a figure page,
  and the last page confirmed the six-page layout, readable charts and text,
  and correctly placed page numbers.

These checks validate native PDF generation. The separate Docker check below
has not been completed, and this section does not claim a container build.

## Final clean-clone native build

On 2026-11-30, commit `d67afecd5bf84228c59054708a06f33e34f14718`
was checked out in a new isolated local Git clone. Before building, all three
source CSVs, `derived/`, `figures/`, `report.html`, and `report.pdf` were
confirmed absent. No generated files were copied into this clone.

Using the declared native environment, `make -j2 check` exited successfully.
The build downloaded and checksum-verified all three inputs, regenerated the
preparation, regression, bootstrap summaries and four figures, and produced
both HTML and PDF reports. PDF validation confirmed six portrait A4 pages and
four distinct embedded figures. A subsequent
`make -q report.html report.pdf` exited 0, confirming both reports were up to
date. The isolated clone's Git working tree remained clean.

The following nine CSV files in `derived/` were byte-identical between the
fresh clone and the working project, with SHA-256 hashes recorded for both:

- `audit.csv`
- `design_counts.csv`
- `data_dictionary.csv`
- `model_metrics.csv`
- `cohort_summary.csv`
- `dose_effects.csv`
- `association_correlations.csv`
- `model_uncertainty.csv`
- `prediction_gain.csv`

The clean-build record includes the exact commit, initial absence checks,
command exit codes, build log, incremental-check log, and all nine file
comparisons. This was a native rebuild; Docker was not used.

## Execution scope

**Docker was not executed:** the validation workspace has no Docker or Podman
engine. Native execution used the R/package specification declared in
`config/environment.yml`. The Dockerfile uses the official micromamba
entrypoint and installs that specification; successful native execution is
not being represented as a tested container image.

To verify the committed source in an isolated clone on a machine with Docker:

```bash
bash scripts/verify_docker.sh
```

The verifier regenerates both HTML and PDF reports, performs the scientific
and PDF checks, cleans the isolated clone, rebuilds, and compares nine numeric
tables byte for byte. See `docs/reproducibility.md` for platform requirements
and log locations.

The delivery includes a real local Git repository with commit history and a
portable Git bundle. It has not been pushed to a GitHub or GitLab account,
and no remote repository URL is claimed.
