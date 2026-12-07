#!/usr/bin/env python3
"""Compile the generated LaTeX report with XeLaTeX and validate the PDF."""

from __future__ import annotations

import argparse
import json
from pathlib import Path
import re
import shutil
import subprocess
import sys

from pypdf import PdfReader


TITLE = "Dose, Duration, and Cellular Response"
FIGURES = (
    "figures/figure1_cell_distributions.pdf",
    "figures/figure2_paired_effects.pdf",
    "figures/figure3_gene_cell_association.pdf",
    "figures/figure4_model_validation.pdf",
)


def validate_source(source: Path) -> int:
    """Check the actual TeX input for four vector figures and typeset maths."""
    text = source.read_text(encoding="utf-8")
    included = re.findall(r"\\includegraphics(?:\[[^\]]*\])?\{([^}]+)\}", text)
    # knitr may omit the .pdf suffix; XeLaTeX prefers PDF for these graphics.
    included = [name if Path(name).suffix else name + ".pdf" for name in included]
    if sorted(included) != sorted(FIGURES):
        raise ValueError(f"Expected the four statistical PDF figures; found {included}.")
    if not all((source.parent / name).is_file() for name in FIGURES):
        raise FileNotFoundError("A figure referenced by the LaTeX report is missing.")
    if not re.search(r"(?<!\\)_[{A-Za-z0-9]", text) or "\\[" not in text:
        raise ValueError("The report must contain genuine LaTeX maths and subscripts.")
    if "\\toprule" not in text or "\\bottomrule" not in text:
        raise ValueError("The report's LaTeX tables are missing booktabs rules.")
    return len(included)


def validate_pdf(path: Path, source: Path) -> tuple[int, int]:
    """Parse every page and check the text accompanying the four figures."""
    figures = validate_source(source)
    if not path.is_file() or path.stat().st_size < 5000:
        raise ValueError(f"Missing or unexpectedly small PDF: {path}")
    reader = PdfReader(path, strict=True)
    if reader.is_encrypted or not reader.pages:
        raise ValueError("The report PDF must contain readable, unencrypted pages.")
    texts = []
    for number, page in enumerate(reader.pages, start=1):
        width, height = float(page.mediabox.width), float(page.mediabox.height)
        if abs(width - 595.276) > 1 or abs(height - 841.890) > 1:
            raise ValueError(f"PDF page {number} is not portrait A4.")
        contents = page.get_contents()
        if contents is None or not contents.get_data():
            raise ValueError(f"PDF page {number} has no content stream.")
        if not contents.operations:
            raise ValueError(f"PDF page {number} has no drawing operations.")
        texts.append(page.extract_text() or "")
    text = " ".join(" ".join(texts).split())
    required = (TITLE, "Questions and data", "Methods", "Results",
                "Conclusions and next steps", "Reproducing the analysis", "References")
    # TeX positioning may affect extracted whitespace without changing the words.
    compact = re.sub(r"\s+", "", text)
    missing = [phrase for phrase in required
               if re.sub(r"\s+", "", phrase) not in compact]
    if missing:
        raise ValueError(f"Expected report text is missing from the PDF: {missing}")
    for number in range(1, 5):
        if not re.search(rf"Figure\s*{number}\s*[:.]", text):
            raise ValueError(f"The caption for Figure {number} is missing from the PDF.")
    if re.search(r"\b(?:PLACEHOLDER|TODO|NaN)\b", text):
        raise ValueError("The PDF contains an unfinished or invalid result marker.")
    return len(reader.pages), figures


def compile_pdf(source: Path, output: Path, configuration: Path) -> tuple[int, int]:
    settings = json.loads(configuration.read_text(encoding="utf-8"))
    engine = settings["engine"]
    minimum = int(settings["minimum_passes"])
    maximum = int(settings["maximum_passes"])
    if engine != "xelatex" or not 2 <= minimum <= maximum <= 6:
        raise ValueError("Invalid XeLaTeX configuration in config/latex.json.")
    executable = shutil.which(engine)
    if executable is None:
        raise RuntimeError("XeLaTeX is missing. Build and use the supplied Dockerfile.")
    validate_source(source)
    build_dir = source.parent / "derived" / "build" / "latex"
    build_dir.mkdir(parents=True, exist_ok=True)
    # Do not reuse cross-references from an older document.
    for suffix in ("aux", "log", "out", "toc", "xdv", "pdf"):
        (build_dir / f"{source.stem}.{suffix}").unlink(missing_ok=True)
    command = [executable, "-interaction=nonstopmode", "-halt-on-error",
               "-file-line-error", "-no-shell-escape",
               f"-output-directory={build_dir}", source.name]
    rerun = re.compile(
        r"Rerun to get cross-references right|Label\(s\) may have changed|"
        r"Table widths have changed|Package rerunfilecheck Warning:"
    )
    for number in range(1, maximum + 1):
        result = subprocess.run(command, cwd=source.parent, stdout=subprocess.PIPE,
                                stderr=subprocess.STDOUT, text=True, check=False)
        transcript = build_dir / f"pass-{number}.log"
        transcript.write_text(result.stdout, encoding="utf-8")
        if result.returncode:
            print("\n".join(result.stdout.splitlines()[-45:]), file=sys.stderr)
            raise RuntimeError(f"XeLaTeX failed; see {transcript}.")
        if number >= minimum and not rerun.search(result.stdout):
            break
    else:
        raise RuntimeError(f"XeLaTeX still requests a rerun after {maximum} passes.")
    candidate = build_dir / f"{source.stem}.pdf"
    pages, figures = validate_pdf(candidate, source)
    output.parent.mkdir(parents=True, exist_ok=True)
    # Publish only a PDF that compiled and passed its content checks.
    candidate.replace(output)
    return pages, figures


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--input", type=Path, default=Path("report.tex"))
    parser.add_argument("--output", type=Path, default=Path("report.pdf"))
    parser.add_argument("--config", type=Path, default=Path("config/latex.json"))
    parser.add_argument("--check", action="store_true", help="Validate the existing PDF only")
    args = parser.parse_args()
    source, output = args.input.resolve(), args.output.resolve()
    if not source.is_file():
        raise FileNotFoundError(f"Missing {args.input}; run make report.tex first.")
    if source == output:
        raise ValueError("Input LaTeX and output PDF must have different paths.")
    if args.check:
        pages, figures = validate_pdf(output, source)
        verb = "Verified"
    else:
        pages, figures = compile_pdf(source, output, args.config.resolve())
        verb = "Built"
    print(f"{verb} {args.output}: {pages} A4 pages, {figures} vector figures, LaTeX maths")


if __name__ == "__main__":
    try:
        main()
    except Exception as error:
        print(f"PDF error: {error}", file=sys.stderr)
        sys.exit(1)
