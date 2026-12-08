#!/usr/bin/env python3
"""Regenerate APPEND_SYSTEM.md (tool name index) from the exegol tool CSV.

Usage: python gen-append-system.py <path/to/latest_free_amd64.csv>

The generated file is baked into the worker image at
/tmp/cairn-pi/<worker>/APPEND_SYSTEM.md, where pi reads it and appends it to
the system prompt of every worker session (this works even with
--no-context-files, because APPEND_SYSTEM.md is agent-dir config, not a
context file).
"""
import csv
import sys

def main(csv_path: str) -> None:
    rows = list(csv.DictReader(open(csv_path, encoding="utf-8")))
    names = sorted({r["Tool"].strip() for r in rows if r["Tool"].strip()}, key=str.lower)
    with open("APPEND_SYSTEM.md", "w", encoding="utf-8") as f:
        f.write("# Worker Environment\n\n")
        f.write("Exegol pentest container (Debian 12, running as root). "
                "Security tools are installed under `/opt/tools/` and on PATH.\n\n")
        f.write("Tools available:\n\n")
        f.write(", ".join(names) + "\n")
    print(f"wrote APPEND_SYSTEM.md with {len(names)} tools")

if __name__ == "__main__":
    if len(sys.argv) != 2:
        sys.exit(__doc__)
    main(sys.argv[1])
