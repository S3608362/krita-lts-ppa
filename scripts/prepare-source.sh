#!/usr/bin/env bash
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
PACKAGE_REVISION="${PACKAGE_REVISION:-ppa1}"
FORCE="${FORCE:-0}"
KDE_BASES=(
    "https://download.kde.org/stable/krita"
    "https://download.kde.org/Attic/krita"
)
OUT="$ROOT/out"

log() {
    printf '[prepare-source] %s\n' "$*"
}

# The workflow can pass the version already published in the PPA. Local runs
# fall back to the packaging changelog.
current="${CURRENT_VERSION:-}"
if [ -z "$current" ]; then
    current="$(dpkg-parsechangelog -l "$ROOT/$PACKAGING_DIR/debian/changelog" -SVersion |
        sed -E 's/^[0-9]+://; s/-.*$//')"
fi
[ -n "$current" ] || current="0"

log "Target: $TARGET"
log "Packaging: $PACKAGING_DIR"
log "Current version: $current"

latest="$(
    for base in "${KDE_BASES[@]}"; do
        curl -fsSL "$base/" |
            grep -oE "href=\"${UPSTREAM_SERIES//./\\.}\\.[0-9]+/\"" |
            sed -E 's/^href="//; s|/"$||'
    done |
        sort -V |
        tail -n 1
)"

if [ -z "$latest" ]; then
    log "Could not determine the latest ${UPSTREAM_SERIES}.x release"
    exit 1
fi

if [ -n "$SOURCE_VERSION_PREFIX" ]; then
    source_version="${SOURCE_VERSION_PREFIX}.${latest##*.}"
else
    source_version="$latest"
fi

log "Latest upstream: $latest"
log "Source version: $source_version"

if [ -n "${GITHUB_ENV:-}" ]; then
    printf 'VERSION=%s\n' "$source_version" >> "$GITHUB_ENV"
fi

if [ "$FORCE" != "1" ] &&
    ! dpkg --compare-versions "$source_version" gt "$current"; then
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
    for base in "${KDE_BASES[@]}"; do
        if curl -fL --retry 3 --connect-timeout 20 \
            -o "$upstream_tar" \
            "${base}/${latest}/krita-${latest}.tar.xz"; then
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
        "${downloaded}/${latest}/krita-${latest}.tar.xz.sig"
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

DEBFULLNAME="Ahoge_Chan" \
DEBEMAIL="climacn@outlook.com" \
EDITOR=true \
dch --force-bad-version \
    --newversion "1:${source_version}-0ubuntu1~${PACKAGE_REVISION}~${SERIES_SUFFIX}" \
    --distribution "$SERIES" \
    --urgency medium \
    "New upstream release ${source_version}."

if [ -f debian/patches/series ]; then
    log "Validating Debian patches"
    QUILT_PATCHES=debian/patches quilt push -a
fi

log "Creating source package"
dpkg-source -b .

changes="krita_${source_version}-0ubuntu1~${PACKAGE_REVISION}~${SERIES_SUFFIX}_source.changes"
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
