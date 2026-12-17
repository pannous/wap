#!/usr/bin/env python3
"""Every line of a Markdown file ends with two spaces, so each written line break shows as a line break.

Usage: md-line-breaks.py [--check] <file.md|folder>...
Lines inside ``` fences and empty lines stay as they are. --check lists the files that would change and exits 1.
"""
import sys
from pathlib import Path

HARD_BREAK = "  "
FENCE = "```"


def with_breaks(text: str) -> str:
    lines, fenced = [], False
    for line in text.split("\n"):
        starts_fence = line.lstrip().startswith(FENCE)
        if fenced or starts_fence or not line.strip():
            lines.append(line)
        else:
            lines.append(line.rstrip() + HARD_BREAK)
        if starts_fence:
            fenced = not fenced
    return "\n".join(lines)


def markdown_files(paths):
    for path in map(Path, paths):
        yield from sorted(path.rglob("*.md")) if path.is_dir() else [path]


def main(args):
    check = "--check" in args
    paths = [a for a in args if a != "--check"]
    if not paths:
        sys.exit(__doc__)
    changed = []
    for file in markdown_files(paths):
        text = file.read_text()
        new = with_breaks(text)
        if new != text:
            changed.append(file)
            if not check:
                file.write_text(new)
    for file in changed:
        print(file)
    sys.exit(1 if check and changed else 0)


if __name__ == "__main__":
    main(sys.argv[1:])
