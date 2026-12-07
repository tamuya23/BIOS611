#!/usr/bin/env python3
"""Print the self-contained HTML report to A4 and validate the resulting PDF."""

from __future__ import annotations

import argparse
import hashlib
from pathlib import Path
import sys
import tempfile

from pypdf import PdfReader
from weasyprint import CSS, HTML
from weasyprint.text.fonts import FontConfiguration


TITLE = "Dose, Duration, and Cellular Response"
FONT_FILES = (
    ("DejaVuSansCondensed.ttf", "normal", 400),
    ("DejaVuSansCondensed-Bold.ttf", "normal", 700),
    ("DejaVuSansCondensed-Oblique.ttf", "italic", 400),
    ("DejaVuSansCondensed-BoldOblique.ttf", "italic", 700),
)


def print_styles(font_config: FontConfiguration) -> CSS:
    """Use declared font files, independent of fonts installed on the host."""
    required = [item[0] for item in FONT_FILES] + ["DejaVuSansMono.ttf"]
    candidates = (
        Path(sys.prefix) / "fonts",  # conda-forge font-ttf-dejavu
        Path("/usr/share/fonts/truetype/dejavu"),
    )
    font_dir = next(
        (path for path in candidates if all((path / name).is_file() for name in required)),
        None,
    )
    if font_dir is None:
        raise RuntimeError(
            "DejaVu font files are missing. Use the environment declared in "
            "config/environment.yml (font-ttf-dejavu=2.37)."
        )
    rules = [
        '@font-face { font-family: "MoA Report"; '
        f'font-style: {style}; font-weight: {weight}; '
        f'src: url("{(font_dir / filename).as_uri()}"); }}'
        for filename, style, weight in FONT_FILES
    ]
    rules.append(
        '@font-face { font-family: "MoA Code"; '
        f'src: url("{(font_dir / "DejaVuSansMono.ttf").as_uri()}"); }}'
    )
    # The HTML already embeds assets/report.css, including A4 size, margins,
    # and section page breaks. User styles need !important to override its
    # system-font fallback; other layout rules remain in the shared CSS.
    rules.append(
        'body { font-family: "MoA Report" !important; }\n'
        'code, pre { font-family: "MoA Code" !important; }\n'
        '@page { @bottom-right { content: counter(page); '
        'font: 9pt "MoA Report"; color: #526573; } }'
    )
    return CSS(string="\n".join(rules), font_config=font_config)


def validate_pdf(path: Path) -> tuple[int, int]:
    """Parse all pages, image streams, and key report text; reject bad output."""
    if not path.is_file() or path.stat().st_size < 5000:
        raise ValueError(f"Missing or unexpectedly small PDF: {path}")
    reader = PdfReader(path, strict=True)
    if reader.is_encrypted or not reader.pages:
        raise ValueError("The report PDF must contain readable, unencrypted pages.")
    texts = []
    images = set()
    for number, page in enumerate(reader.pages, start=1):
        width, height = float(page.mediabox.width), float(page.mediabox.height)
        if abs(width - 595.276) > 1 or abs(height - 841.890) > 1:
            raise ValueError(f"PDF page {number} is not portrait A4.")
        contents = page.get_contents()
        if contents is None or not contents.get_data():
            raise ValueError(f"PDF page {number} has no content stream.")
        texts.append(page.extract_text() or "")
        # WeasyPrint shares the image resource dictionary across pages.
        # Count unique decoded images rather than counting it once per page.
        for image in page.images:
            images.add(hashlib.sha256(image.data).hexdigest())
    text = " ".join(" ".join(texts).split())
    required = [TITLE, "What I learned", "Running the analysis"] + [
        f"Figure {number}." for number in range(1, 5)
    ]
    missing = [phrase for phrase in required if phrase not in text]
    if missing:
        raise ValueError(f"Expected report text is missing from the PDF: {missing}")
    if len(images) != 4:
        raise ValueError(f"Expected four embedded figures; found {len(images)}.")
    return len(reader.pages), len(images)


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--input", type=Path, default=Path("report.html"))
    parser.add_argument("--output", type=Path, default=Path("report.pdf"))
    parser.add_argument("--check", action="store_true", help="Validate the existing PDF only")
    args = parser.parse_args()
    if args.check:
        pages, figures = validate_pdf(args.output)
        print(f"Verified {args.output}: {pages} A4 pages, {figures} embedded figures")
        return
    if not args.input.is_file():
        raise FileNotFoundError(f"Missing {args.input}; run make report.html first.")
    output = args.output.resolve()
    if args.input.resolve() == output:
        raise ValueError("Input HTML and output PDF must have different paths.")
    output.parent.mkdir(parents=True, exist_ok=True)
    font_config = FontConfiguration()
    with tempfile.NamedTemporaryFile(
        prefix=f".{output.stem}-", suffix=".tmp.pdf", dir=output.parent, delete=False
    ) as stream:
        temporary = Path(stream.name)
    try:
        HTML(filename=str(args.input.resolve())).write_pdf(
            str(temporary),
            stylesheets=[print_styles(font_config)],
            font_config=font_config,
        )
        pages, figures = validate_pdf(temporary)
        temporary.replace(output)
    finally:
        temporary.unlink(missing_ok=True)
    print(f"Built {args.output}: {pages} A4 pages, {figures} embedded figures")


if __name__ == "__main__":
    try:
        main()
    except Exception as error:
        print(f"PDF error: {error}", file=sys.stderr)
        sys.exit(1)
