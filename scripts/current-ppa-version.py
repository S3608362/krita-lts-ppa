#!/usr/bin/env python3
"""Print the newest upstream version published in the Krita LTS PPA."""

import json
import re
import sys


def main() -> int:
    try:
        data = json.load(sys.stdin)
    except Exception:
        return 0

    versions = []
    for entry in data.get("entries", []):
        if entry.get("status") not in ("Published", "Pending"):
            continue
        version = entry.get("source_package_version", "")
        version = re.sub(r"^[0-9]+:", "", version)
        version = version.split("-", 1)[0]
        if version:
            versions.append(version)

    def key(value: str):
        return [int(part) if part.isdigit() else part for part in value.split(".")]

    versions.sort(key=key)
    if versions:
        print(versions[-1])
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
