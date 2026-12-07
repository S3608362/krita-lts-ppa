#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
# Prepare an unsigned Krita source package for an Ubuntu LTS target.
# No compilation is done here; Launchpad builds the binaries.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

TARGET="${TARGET:-26.04}"
PACKAGING_DIR="${PACKAGING_DIR:-.}"
SERIES="${SERIES:-resolute}"
SERIES_SUFFIX="${SERIES_SUFFIX:-26.04.1}"
UPSTREAM_SERIES="${UPSTREAM_SERIES:-6.0}"
SOURCE_VERSION_PREFIX="${SOURCE_VERSION_PREFIX:-}"
PACKAGE_REVISION="${PACKAGE_REVISION:-}"
FORCE="${FORCE:-0}"
KDE_BASES=(
    "https://download.kde.org/stable/krita"
    "https://download.kde.org/Attic/krita"
)
OUT="$ROOT/out"

log() {
    printf '[prepare-source] %s\n' "$*"
}

# The workflow passes the version already published in the PPA. Local runs
# fall back to the packaging changelog. Keep the full version: the revision
# (ppaN) is derived from it below.
current="${CURRENT_VERSION:-}"
if [ -z "$current" ]; then
    current="$(dpkg-parsechangelog -l "$ROOT/$PACKAGING_DIR/debian/changelog" -SVersion)"
fi
current="${current:-0}"
current_upstream="$(printf '%s' "$current" | sed -E 's/^[0-9]+://; s/-.*$//')"
[ -n "$current_upstream" ] || current_upstream="0"
current_revision="$(printf '%s' "$current" | sed -nE 's/.*~ppa([0-9]+)~.*/\1/p')"
[ -n "$current_revision" ] || current_revision=0

log "Target: $TARGET"
log "Packaging: $PACKAGING_DIR"
log "Current version: $current"

# Upstream sometimes publishes a point release (e.g. 6.0.5.1) as a tarball
# inside the previous version's directory, without creating a new directory.
# Scan every matching directory and collect the tarballs it contains.
releases="$(
    for base in "${KDE_BASES[@]}"; do
        index="$(curl -fsSL --connect-timeout 20 --max-time 60 "$base/" || true)"
        [ -n "$index" ] || continue

        dirs="$(
            printf '%s\n' "$index" |
                grep -oE "href=\"${UPSTREAM_SERIES//./\\.}\\.[0-9]+(\\.[0-9]+)*/\"" |
                sed -E 's/^href="//; s|/"$||' |
                sort -u
        )"

        for dir in $dirs; do
            listing="$(curl -fsSL --connect-timeout 20 --max-time 60 "$base/$dir/" || true)"
            [ -n "$listing" ] || continue

            printf '%s\n' "$listing" |
                grep -oE "krita-${UPSTREAM_SERIES//./\\.}\\.[0-9]+(\\.[0-9]+)*\\.tar\\.xz" |
                sed -E 's/^krita-(.*)\.tar\.xz$/\1/' |
                while read -r version; do
                    printf '%s\t%s\t%s\n' "$version" "$base" "$dir"
                done
        done
    done
)"

latest_line="$(printf '%s\n' "$releases" | sort -V | tail -n 1)"
latest="$(printf '%s' "$latest_line" | cut -f1)"
latest_base="$(printf '%s' "$latest_line" | cut -f2)"
latest_dir="$(printf '%s' "$latest_line" | cut -f3)"

if [ -z "$latest" ]; then
    log "Could not determine the latest ${UPSTREAM_SERIES}.x release"
    exit 1
fi

if [ -n "$SOURCE_VERSION_PREFIX" ]; then
    source_version="${SOURCE_VERSION_PREFIX}${latest#"$UPSTREAM_SERIES"}"
else
    source_version="$latest"
fi

log "Latest upstream: $latest"
log "Source version: $source_version"

# A new upstream version starts at ppa1 again; rebuilding the same upstream
# increments the revision already published in the PPA.
if [ -n "$PACKAGE_REVISION" ]; then
    revision="$PACKAGE_REVISION"
elif [ "$source_version" = "$current_upstream" ]; then
    revision="ppa$((current_revision + 1))"
else
    revision="ppa1"
fi
log "Package revision: $revision"

if [ -n "${GITHUB_ENV:-}" ]; then
    printf 'VERSION=%s\n' "$source_version" >> "$GITHUB_ENV"
fi

if [ "$FORCE" != "1" ] &&
    ! dpkg --compare-versions "$source_version" gt "$current_upstream"; then
    log "No newer upstream release; nothing to prepare"
    exit 0
fi

work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT

upstream_tar="$work/krita-${latest}.tar.xz"
if [ -n "${SOURCE_TARBALL:-}" ]; then
    log "Using local source $SOURCE_TARBALL"
    cp "$SOURCE_TARBALL" "$upstream_tar"
else
    log "Downloading $upstream_tar"
    downloaded=""
    for base in "$latest_base" "${KDE_BASES[@]}"; do
        if curl -fL --retry 3 --connect-timeout 20 \
            -o "$upstream_tar" \
            "${base}/${latest_dir}/krita-${latest}.tar.xz"; then
            downloaded="$base"
            break
        fi
    done
    [ -n "$downloaded" ] || {
        log "Could not download Krita ${latest}"
        exit 1
    }
    log "Downloaded from $downloaded"

    sig="${upstream_tar}.sig"
    log "Downloading and verifying upstream signature"
    curl -fL --retry 3 --connect-timeout 20 \
        -o "$sig" \
        "${downloaded}/${latest_dir}/krita-${latest}.tar.xz.sig"
    status="$(gpg --status-fd=1 --verify "$sig" "$upstream_tar" 2>/dev/null || true)"
    if ! printf '%s\n' "$status" |
        grep -q 'VALIDSIG E9FB29E74ADEACC5E3035B8AB69EB4CF7468332F'; then
        log "Upstream signature verification failed"
        exit 1
    fi
    log "Upstream signature verified"
fi

tar -xf "$upstream_tar" -C "$work"
src="$work/krita-${latest}"
[ -d "$src" ] || {
    log "Upstream tarball did not contain krita-${latest}"
    exit 1
}

orig="$work/krita_${source_version}.orig.tar.xz"
if [ "$source_version" = "$latest" ]; then
    cp "$upstream_tar" "$orig"
else
    mv "$src" "$work/krita-${source_version}"
    src="$work/krita-${source_version}"
    tar -C "$work" -cJf "$orig" "krita-${source_version}"
fi

cp -a "$ROOT/$PACKAGING_DIR/debian" "$src/debian"

cd "$src"

upstream_changelog="$(
    python3 "$ROOT/scripts/krita-changelog.py" "$latest" "$source_version" 2>/dev/null || true
)"

{
    printf 'krita (1:%s-0ubuntu1~%s~%s) %s; urgency=medium\n\n' \
        "$source_version" "$revision" "$SERIES_SUFFIX" "$SERIES"
    printf '  * New upstream release %s.\n' "$source_version"
    if [ -n "$upstream_changelog" ]; then
        printf '%s\n' "$upstream_changelog"
    fi
    printf '\n -- %s <%s>  %s\n\n' \
        "Ahoge_Chan" "climacn@outlook.com" "$(date -R)"
    cat debian/changelog
} > debian/changelog.new
mv debian/changelog.new debian/changelog

if [ -f debian/patches/series ]; then
    log "Validating Debian patches"
    QUILT_PATCHES=debian/patches quilt push -a
fi

log "Creating source package"
dpkg-source -b .

changes="krita_${source_version}-0ubuntu1~${revision}~${SERIES_SUFFIX}_source.changes"
dpkg-genchanges -S -sa > "../${changes}"

rm -rf "$OUT"
mkdir -p "$OUT"
cp "$work"/krita_${source_version}*.dsc \
   "$work"/krita_${source_version}*.debian.tar.xz \
   "$orig" \
   "$work/$changes" \
   "$OUT/"

log "Prepared ${changes}"
ls -lh "$OUT"
