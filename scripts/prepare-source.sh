#!/usr/bin/env bash
# Prepare an unsigned Krita source package for the 26.04 PPA.
# No compilation is done here; Launchpad builds the binaries.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

SERIES="resolute"
SERIES_SUFFIX="26.04.1"
UPSTREAM_SERIES="6.0"
KDE_URL="https://download.kde.org/stable/krita/"
OUT="$ROOT/out"

log() {
    printf '[prepare-source] %s\n' "$*"
}

# The workflow can pass the version already published in the PPA. Local runs
# fall back to the top entry in debian/changelog.
current="${CURRENT_VERSION:-}"
if [ -z "$current" ]; then
    current="$(dpkg-parsechangelog -SVersion | sed -E 's/^[0-9]+://; s/-.*$//')"
fi
[ -n "$current" ] || current="0"

log "Current version: $current"

latest="$(
    curl -fsSL "$KDE_URL" |
        grep -oE "href=\"${UPSTREAM_SERIES//./\\.}\\.[0-9]+/\"" |
        sed -E 's/^href="//; s|/"$||' |
        sort -V |
        tail -n 1
)"

if [ -z "$latest" ]; then
    log "Could not determine the latest ${UPSTREAM_SERIES}.x release"
    exit 1
fi

log "Latest upstream: $latest"

if [ -n "${GITHUB_ENV:-}" ]; then
    printf 'VERSION=%s\n' "$latest" >> "$GITHUB_ENV"
fi

if ! dpkg --compare-versions "$latest" gt "$current"; then
    log "No newer upstream release; nothing to prepare"
    exit 0
fi

work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT

orig="$work/krita_${latest}.orig.tar.xz"
log "Downloading $orig"
curl -fL --retry 3 --connect-timeout 20 \
    -o "$orig" \
    "${KDE_URL}${latest}/krita-${latest}.tar.xz"

tar -xf "$orig" -C "$work"
src="$work/krita-${latest}"
[ -d "$src" ] || {
    log "Upstream tarball did not contain krita-${latest}"
    exit 1
}

cp -a "$ROOT/debian" "$src/debian"

cd "$src"

DEBFULLNAME="Ahoge_Chan" \
DEBEMAIL="climacn@outlook.com" \
EDITOR=true \
dch --newversion "1:${latest}-0ubuntu1~ppa1~${SERIES_SUFFIX}" \
    --distribution "$SERIES" \
    --urgency medium \
    "New upstream release ${latest}."

log "Validating Debian patches"
QUILT_PATCHES=debian/patches quilt push -a

log "Creating source package"
dpkg-source -b .

changes="krita_${latest}-0ubuntu1~ppa1~${SERIES_SUFFIX}_source.changes"
dpkg-genchanges -S -sa > "../${changes}"

mkdir -p "$OUT"
cp "$work"/krita_${latest}*.dsc \
   "$work"/krita_${latest}*.debian.tar.xz \
   "$orig" \
   "$work/$changes" \
   "$OUT/"

log "Prepared ${changes}"
ls -lh "$OUT"
