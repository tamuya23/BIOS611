#!/usr/bin/env python3
"""Fetch or verify the exact inputs. Run from the project root (stdlib only)."""
import argparse
import hashlib
import json
from pathlib import Path
import shutil
import tempfile
import urllib.request
import zipfile


def sha256(path):
    digest = hashlib.sha256()
    with path.open("rb") as handle:
        for block in iter(lambda: handle.read(1024 * 1024), b""):
            digest.update(block)
    return digest.hexdigest()


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--file", help="Retrieve/verify just one manifest filename")
    parser.add_argument("--verify", action="store_true", help="Verify only; never download")
    args = parser.parse_args()
    manifest = json.loads(Path("provenance/data_manifest.json").read_text())
    if args.file:
        manifest = [entry for entry in manifest if entry["file"] == args.file]
        if not manifest:
            parser.error("--file must be a filename in the manifest")
    data_dir = Path("source_data")
    data_dir.mkdir(exist_ok=True)
    for entry in manifest:
        destination = data_dir / entry["file"]
        if destination.exists():
            if sha256(destination) != entry["csv_sha256"]:
                raise SystemExit(f"Checksum mismatch: {destination}. Preserve your file and check its provenance.")
            print(f"Verified {destination}", flush=True)
            # A changed downloader/manifest retriggers this Make recipe once.
            # Mark successful validation as current, but keep --verify read-only.
            if not args.verify:
                destination.touch()
            continue
        if args.verify:
            raise SystemExit(f"Missing {destination}; run make data or obtain it from Kaggle.")
        print(f"Retrieving {entry['file']} from the pinned research mirror", flush=True)
        with tempfile.TemporaryDirectory(prefix="moa-download-", dir=data_dir) as temp:
            archive = Path(temp) / "download.zip"
            request = urllib.request.Request(entry["url"], headers={"User-Agent": "BIOS611-MoA-course-project/1.0"})
            try:
                with urllib.request.urlopen(request, timeout=120) as response, archive.open("wb") as target:
                    shutil.copyfileobj(response, target)
            except Exception as error:
                raise SystemExit(f"Download failed: {error}. You can instead obtain the three files from Kaggle; see source_data/README.md.") from error
            if sha256(archive) != entry["zip_sha256"]:
                raise SystemExit(f"Archive checksum mismatch for {entry['file']}")
            candidate = Path(temp) / entry["file"]
            with zipfile.ZipFile(archive) as zipped:
                # Read only the expected member: no archive paths are extracted.
                with zipped.open(entry["file"]) as source, candidate.open("wb") as target:
                    shutil.copyfileobj(source, target)
            if sha256(candidate) != entry["csv_sha256"]:
                raise SystemExit(f"CSV checksum mismatch for {entry['file']}")
            candidate.replace(destination)
        print(f"Saved and verified {destination}", flush=True)


if __name__ == "__main__":
    main()

