# Alignment with the BIOS 611 final-project rubric

The course's [project rubric](https://gitlab.com/vincent-toups/outer-planets/-/blob/main/project/rubric.md)
asks for a Git repository, a complete README, a Dockerfile, a dependency-aware
Makefile with a clean target, a detailed data description, four to six figures,
one or two course methods, and conclusions with future directions.

| Requirement | This project |
| --- | --- |
| Git repository | Versioned analysis scripts, configuration, report source, and documentation; generated data are ignored. |
| README | Project question, data provenance, container commands, build instructions, and developer workflow. |
| Dockerfile | Installs R, the required R packages, GNU Make, Pandoc, and Python from `config/environment.yml`. |
| Makefile | Separate download, preparation, summary, regression, uncertainty estimation, plotting, and report-rendering targets; an optional PCA target; `.PHONY` aliases and a clean target. |
| Data description | Source tables, row/column structure, variable types, preprocessing, repeated drug observations, and limitations. |
| Four figures | Cell-score distributions; paired dose/time comparisons with intervals; gene/cell association with regression; prediction and model errors for held-out drugs. |
| Course methods | Linear regression and held-out evaluation, with a drug-level train/test split. Bootstrap intervals supplement these course methods. |
| Conclusions | Answers to the study questions and limitations/future directions. |

The architecture follows the course's
[project-organization chapter](https://gitlab.com/vincent-toups/outer-planets/-/blob/main/12-project-organization/concatenated.md):
small scripts write explicit artifacts, Make tracks dependencies, and R Markdown
assembles the report. The working directory is always the project root.

Relevant methodological lectures are
[regression and classification](https://gitlab.com/vincent-toups/outer-planets/-/tree/main/13-regression-and-classification),
[regression evaluation](https://gitlab.com/vincent-toups/outer-planets/-/blob/main/13-regression-and-classification/14_cross_validation.md),
and [centering and scaling](https://gitlab.com/vincent-toups/outer-planets/-/blob/main/06-dimensionality-reduction/04_scaling-and-centering.md).

The report does not need PCA to satisfy the requirement for one or two course
methods. The earlier PCA script remains available through `make pca`, with
the [PCA lecture](https://gitlab.com/vincent-toups/outer-planets/-/blob/main/06-dimensionality-reduction/03_principal-component-analysis.md)
as a reference for that optional analysis.

The first three figures use a fixed cohort of drugs with all six dose/time
conditions. Paired comparisons and bootstrap samples retain each drug's
measurements together. The association figure uses one averaged point per
drug, while regression evaluation holds out entire drugs. These choices make
the observational unit and the meaning of each interval explicit.

The course [AI discussion](https://gitlab.com/vincent-toups/outer-planets/-/blob/main/01-course-orientation-and-setup/02-ai-policy.md)
emphasizes that students must understand their own code and methods. Read the
analysis scripts and figure explanations before presenting this project.
