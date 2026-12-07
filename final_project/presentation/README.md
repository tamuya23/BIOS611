# Presentation materials

The deck has eight main slides and two backup slides. It uses the same estimates,
complete-drug cohort, held-out split, and bootstrap intervals as the report.

- `MoA_Presentation.pptx`: editable English slides with English and Chinese
  presenter notes. The four result slides contain native chart objects and
  embedded chart-data workbooks; the data-count slide is a native table.
- `MoA_Presentation.pdf`: a fixed-layout copy for review and backup display.
- `MoA_Presentation_Guide.pdf`: the Chinese rehearsal guide, English full/short
  scripts, figure explanations, and questions and answers.
- `content.json`: structured slide text, notes, source references, and Q&A.
- `speaker_script_en.txt`: a plain-text English rehearsal copy.
- `chart_data.json`: the complete derived chart-data snapshot at full R export
  precision, including all plotted drug points and the calculated intervals.
- `export_chart_data.R`: rebuilds that snapshot from the saved R analysis.
- `../docs/presentation_guide_zh.md`: the editable guide source.

The main script is designed for roughly 6–8 minutes. The course materials did
not specify a speaking duration; adjust to the instructor's announcement.
Slides 9 and 10 are for questions rather than the main presentation.

## Charts and source data

The presentation charts are editable snapshots of the report's R results.
Boxplots use exact R quartiles, medians, whiskers, and outliers represented by
native XY series. They do not recalculate quartiles when an individual chart
coordinate is edited. The report also shows violin densities on Figure 1 and a
shaded fitted-mean interval on Figure 3; the deck uses boxes and interval-boundary
lines for the same data. No observations were removed from the statistical
calculations to obtain the central display range.

The association chart contains all 3,084 drug-level points. The prediction
chart contains all 3,779 held-out drug-condition points. Confidence limits are
the calculated asymmetric endpoints, not decorative or symmetric error bars.
Embedded Excel chart coordinates use at most 15 significant digits for file
compatibility; the full-precision R results and chart-data snapshot are unchanged.

After the analysis has been built, the snapshot can be regenerated with:

```bash
Rscript presentation/export_chart_data.R . presentation/chart_data.json
```

`make report.pdf` rebuilds the analysis and report. The presentation is an
editable, separately prepared deliverable and is not a Make build target.
If the analysis or input data change, regenerate the report and update the
corresponding chart snapshots and spoken values together. Source tables and
script references appear in each slide's presenter notes.

## Verification status

The exported PPTX was opened and converted through LibreOffice; all ten PDF
slides were inspected for readable text, complete charts, and layout.
Package checks confirm native charts/tables and matching embedded chart data. These
checks do not substitute for opening the deck in the actual classroom's
PowerPoint installation. Keep the PDF as a backup and check the presentation
computer before class if possible.

The deck states the current execution scope: native rebuilding was verified;
actual Docker execution is still pending. GitHub work is deferred.
