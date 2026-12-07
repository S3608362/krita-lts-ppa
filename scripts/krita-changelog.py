#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
"""Print Debian changelog bullets from the upstream Krita release notes.

Usage: krita-changelog.py VERSION [VERSION ...]

Looks the versions up in krita.org's release history, fetches the linked
release announcement and prints its "Changelog" list as changelog bullets.
Point releases without an announcement (for example 6.0.5.1) produce no
output. Network or parsing failures are silently ignored: the changelog is
best-effort and must never break the build.
"""

import html
import re
import sys
import textwrap
import urllib.parse
import urllib.request

RELEASE_HISTORY = "https://krita.org/en/release-history/"
USER_AGENT = "krita-lts-ppa/1.0 (+https://github.com/S3608362/krita-lts-ppa)"
MAX_ITEMS = 30


def fetch(url: str) -> str:
    request = urllib.request.Request(url, headers={"User-Agent": USER_AGENT})
    with urllib.request.urlopen(request, timeout=20) as response:
        return response.read().decode("utf-8", "replace")


def version_pattern(version: str) -> re.Pattern:
    # Match the version as a whole token, so 6.0.5 does not match 6.0.5.1.
    return re.compile(r"(?<![\d.])" + re.escape(version) + r"(?![\d.])")


def strip_tags(fragment: str) -> str:
    text = re.sub(r"<[^>]+>", "", fragment)
    return re.sub(r"\s+", " ", html.unescape(text)).strip()


def find_announcement(page: str, versions: list) -> str:
    for match in re.finditer(r"<li[^>]*>(.*?)</li>", page, re.S):
        item = match.group(1)
        text = strip_tags(item)
        if any(version_pattern(version).search(text) for version in versions):
            link = re.search(r"href=[\"']?([^\"'>\s]+)", item)
            if link:
                return link.group(1)
    return ""


def extract_changelog(page: str) -> list:
    heading = re.search(r"<h2[^>]*>\s*Changelog\s*</h2>", page, re.I)
    if not heading:
        return []
    section = re.split(r"<h2", page[heading.end():], maxsplit=1)[0]
    listing = re.search(r"<ul[^>]*>(.*?)</ul>", section, re.S)
    if not listing:
        return []
    items = []
    for entry in re.findall(r"<li[^>]*>(.*?)</li>", listing.group(1), re.S):
        text = strip_tags(entry)
        if text:
            items.append(text)
    return items


def main() -> int:
    versions = [version for version in sys.argv[1:] if version]
    if not versions:
        return 0

    try:
        history = fetch(RELEASE_HISTORY)
        href = find_announcement(history, versions)
        if not href:
            return 0
        url = urllib.parse.urljoin("https://krita.org/", href)
        items = extract_changelog(fetch(url))
    except Exception:
        return 0

    if not items:
        return 0

    print(f"  * Upstream changelog ({url}):")
    for item in items[:MAX_ITEMS]:
        print(
            "\n".join(
                textwrap.wrap(
                    item,
                    width=74,
                    initial_indent="    - ",
                    subsequent_indent="      ",
                )
            )
        )
    if len(items) > MAX_ITEMS:
        print(f"    - ... ({len(items) - MAX_ITEMS} more entries)")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
