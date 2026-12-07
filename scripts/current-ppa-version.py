#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
"""Print the newest source version published in the Krita LTS PPA."""

import json
import os
import re
import sys


def main() -> int:
    try:
        data = json.load(sys.stdin)
    except Exception:
        return 0

    series = os.environ.get("PPA_SERIES", "").strip()
    best_key = None
    best_version = ""
    for entry in data.get("entries", []):
        if entry.get("status") not in ("Published", "Pending"):
            continue
        if series:
            series_link = entry.get("distro_series_link", "").rstrip("/")
            if not series_link.endswith("/" + series):
                continue
        version = entry.get("source_package_version", "")
        upstream = re.sub(r"^[0-9]+:", "", version).split("-", 1)[0]
        parts = [int(part) for part in upstream.split(".") if part.isdigit()]
        if not parts:
            continue
        key = tuple(parts)
        if best_key is None or key > best_key:
            best_key = key
            best_version = version

    if best_version:
        print(best_version)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
