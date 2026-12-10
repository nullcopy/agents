#!/usr/bin/env python3
"""Render one single-version changelog section as a signed-tag message."""

import argparse
from pathlib import Path
import re
import sys


def render(crate: str, version: str, changelog: str) -> str:
    """Extract an unambiguous version section and convert its headings to setext."""
    lines = changelog.splitlines()
    heading = re.compile(
        r"^## +\[" + re.escape(version) + r"\]"
        r"(?: +- +\d{4}-\d{2}-\d{2})?(?: +\[YANKED\])?\s*$"
    )
    starts = [i for i, line in enumerate(lines) if heading.fullmatch(line)]
    if len(starts) != 1:
        raise ValueError(f"expected one `## [{version}]` section; found {len(starts)}")
    start = starts[0]
    end = next(
        (i for i in range(start + 1, len(lines)) if re.match(r"^#{1,2}\s+", lines[i])),
        len(lines),
    )
    title = lines[start].removeprefix("##").strip()
    out = [f"{crate} release version {version}", "", title, "=" * len(title)]
    for line in lines[start + 1 : end]:
        if line.startswith("### "):
            section = line.removeprefix("###").strip()
            out.extend([section, "-" * len(section)])
        else:
            out.append(line.rstrip())

    cleaned: list[str] = []
    for line in out:
        if line or not cleaned or cleaned[-1]:
            cleaned.append(line)
    while cleaned and not cleaned[-1]:
        cleaned.pop()
    return "\n".join(cleaned) + "\n"


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("crate")
    parser.add_argument("version")
    parser.add_argument("changelog", type=Path)
    args = parser.parse_args()
    try:
        message = render(args.crate, args.version, args.changelog.read_text(encoding="utf-8"))
    except (OSError, UnicodeError, ValueError) as error:
        parser.exit(1, f"{error}\n")
    sys.stdout.write(message)
    return 0


if __name__ == "__main__":
    sys.exit(main())
