"""Check the v1 publication files offline. Use --build to refresh the Zenodo ZIP."""

import argparse
import hashlib
import json
from pathlib import Path
import re
from zipfile import ZIP_DEFLATED, ZipFile, ZipInfo


ROOT = Path(__file__).resolve().parents[1]
NAME = "guarded-lattice-pruning-lean-v1"
BASE = "publication/" + NAME
ZIP = ROOT / (BASE + "-zenodo.zip")
SUMS = ROOT / (BASE + "-SHA256SUMS.txt")
PUBLIC = [BASE + ext for ext in (".pdf", ".tex", ".bib", "-claims.json")]
MODULES = ("Algorithm", "Buckets", "Calibration", "Certified", "Cost", "GroupFlag",
           "Hierarchy", "Pruning", "Reach", "Refinement", "Refit", "Scan", "Transfer", "Volume",
           "Witness")


def check(ok, message):
    if not ok:
        raise ValueError(message)


def read(path):
    return (ROOT / path).read_text(encoding="utf-8")


def validate():
    check(json.loads(read("certxiv.json")) == {"lean": ["proof"]}, "replay project")
    check(read("proof/lean-toolchain").strip() == "leanprover/lean4:v4.34.0", "toolchain")
    check(not json.loads(read("proof/lake-manifest.json"))["packages"], "external Lean package")
    tex = re.sub(r"(?<!\\)%[^\n]*", "", read(BASE + ".tex"))
    check("\\bibliography{" + NAME + "}" in tex, "BibTeX name")
    keys = re.findall(r"^@\w+\{([^,]+),", read(BASE + ".bib"), re.M)
    refs = set(re.findall(r"\\cite\{([^}]+)\}", tex))
    check(len(set(keys)) == len(keys) and refs == set(keys), "citation keys")
    pdf = (ROOT / (BASE + ".pdf")).read_bytes()
    check(pdf.startswith(b"%PDF-") and len(pdf) < 25_000_000, "PDF")
    claims = json.loads(read(BASE + "-claims.json"))
    check(1 <= len(claims) <= 64, "claim count")
    seen = set()
    for c in claims:
        key = c["key"]
        check(re.fullmatch(r"[a-z][a-z0-9-]*", key) and key not in seen, key)
        check(set(c["dependencies"]) <= seen, f"{key} prerequisites must precede it")
        check(set(c["references"] + c["background"]) <= refs, f"{key} citation")
        check(1 <= len(c["statement"].encode()) <= 4096, f"{key} statement")
        quote = c["quote"]
        check(1 <= len(quote.encode()) <= 1024 and tex.count(quote) == 1, f"{key} passage")
        seen.add(key)
    expected = [c["declaration"] for c in claims]
    lean = read("proof/Claims.lean")
    check(re.findall(r"^#check (\S+)$", lean, re.M) == expected, "claim declaration list")
    check(re.findall(r"^\s*"+chr(96)+r"([\w.]+)[,\]]", lean, re.M) == expected,
          "compiled theorem list")
    print(f"Matched {len(claims)} passages and {len(refs)} bibliography keys.")


def members():
    names = [
        "README.md", "LICENSE", "LICENSES/third-party-MIT.txt", "certxiv.json",
        "proof/lean-toolchain", "proof/lakefile.toml", "proof/lake-manifest.json",
        "proof/LatticeFiltration.lean", "proof/Audit.lean", "proof/Claims.lean",
        "experiment/README.md", "experiment/experiment.py", "experiment/neural_pruning.py",
        "experiment/reachability.py", "experiment/scalar.py", "experiment/scalar.json", "experiment/results.json",
        "tools/publication.py", *PUBLIC,
    ]
    names.extend(f"proof/LatticeFiltration/Neural{m}.lean" for m in MODULES)
    # These two files describe the project after publication. Package their
    # exact v1 inputs so later documentation edits leave the deposit intact.
    frozen = ROOT / "tools/v1-inputs"
    sources = {
        "README.md": frozen / "README.md.txt",
        "tools/publication.py": frozen / "publication.py.txt",
    }
    return {NAME + "/" + path: sources.get(path, ROOT / path).read_bytes()
            for path in sorted(names)}


def sums():
    return "".join(hashlib.sha256(path.read_bytes()).hexdigest() + "  " + path.name + "\n"
                   for path in [*(ROOT / name for name in PUBLIC), ZIP])


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--build", action="store_true", help="rebuild the ZIP and checksums")
    args = parser.parse_args()
    validate()
    files = members()
    if args.build:
        with ZipFile(ZIP, "w") as archive:
            for path, data in files.items():
                entry = ZipInfo(path, (2027, 1, 1, 0, 0, 0))
                entry.create_system = 3
                entry.external_attr = 0o100644 << 16
                archive.writestr(entry, data, compress_type=ZIP_DEFLATED, compresslevel=9)
        SUMS.write_text(sums(), encoding="utf-8")
    check(read(SUMS) == sums(), "download checksums")
    with ZipFile(ZIP) as archive:
        check(archive.namelist() == list(files), "archive entries")
        for path, data in files.items():
            check(archive.read(path) == data, path)
    print(f"Checked {len(files)} archived files and five download hashes.")


if __name__ == "__main__":
    main()
