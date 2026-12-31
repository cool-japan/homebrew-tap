#!/usr/bin/env python3
"""bump.py [FORMULA...]: write the newest version on crates.io and its checksum into the formulas that compile it."""

import json
import re
import sys
import urllib.request
from pathlib import Path

FORMULAS = Path(__file__).resolve().parent.parent / "Formula"
SOURCE = re.compile(
    r'url "https://static\.crates\.io/crates/(?P<crate>[\w-]+)/(?P=crate)-(?P<version>[\d.]+)\.crate"\n'
    r'  sha256 "(?P<sum>[0-9a-f]{64})"'
)


def newest(crate: str) -> tuple[str, str]:
    """The highest version that is neither yanked nor a pre-release, and the checksum of its package."""
    name = crate.lower()
    folder = f"{len(name)}" if len(name) < 3 else f"3/{name[0]}" if len(name) == 3 else f"{name[:2]}/{name[2:4]}"
    request = urllib.request.Request(
        f"https://index.crates.io/{folder}/{name}", headers={"User-Agent": "homebrew-tap-bump"}
    )
    with urllib.request.urlopen(request, timeout=30) as answer:
        entries = [json.loads(line) for line in answer.read().splitlines()]
    released = [e for e in entries if not e["yanked"] and re.fullmatch(r"\d+\.\d+\.\d+", e["vers"])]
    entry = max(released, key=lambda e: tuple(map(int, e["vers"].split("."))))
    return entry["vers"], entry["cksum"]


def bump(path: Path) -> None:
    text = path.read_text(encoding="utf-8")
    source = SOURCE.search(text)
    if source is None:
        print(f"{path.stem}: comes from the release page; scripts/update-homebrew-formula.sh {path.stem} renews it")
        return
    crate, version, checksum = source["crate"], *newest(source["crate"])
    if version == source["version"] and checksum == source["sum"]:
        print(f"{path.stem} {version}: is the newest")
        return
    new = (
        f'url "https://static.crates.io/crates/{crate}/{crate}-{version}.crate"\n'
        f'  sha256 "{checksum}"'
    )
    text = text[: source.start()] + new + text[source.end() :]
    # A rebuild of the old version says nothing about the new one.
    text = re.sub(r"^  revision \d+\n", "", text, flags=re.M)
    path.write_text(text, encoding="utf-8")
    print(f"{path.stem} {source['version']} -> {version}")


def main() -> None:
    names = sys.argv[1:] or sorted(p.stem for p in FORMULAS.glob("*.rb"))
    for name in names:
        path = FORMULAS / f"{name}.rb"
        if not path.is_file():
            sys.exit(f"there is no formula {name}")
        bump(path)


if __name__ == "__main__":
    main()
