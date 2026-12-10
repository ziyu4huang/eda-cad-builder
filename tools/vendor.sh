#!/usr/bin/env bash
# vendor.sh — localize ALL dependency sources into vendor/src/
#
# Run this on a NETWORKED machine. The produced tree (plus this whole repo)
# is then fully self-contained: tools/build.sh never touches the network.
#
# - git-based components: shallow clone at a pinned tag/commit, then strip .git
# - tarball-based components: download release tarballs (autotools ones ship a
#   pre-generated ./configure so the offline machine needs NO autoconf)
# - boost is slimmed (doc/status/tests/tools removed) to keep the repo sane
#
# Everything recorded in vendor/MANIFEST.txt.
set -euo pipefail
cd "$(dirname "$0")/.."

V="vendor/src"
TARBALLS="vendor/tarballs"
mkdir -p "$V" "$TARBALLS"
MANIFEST="vendor/MANIFEST.txt"
: > "$MANIFEST"
log() { printf '==> %s\n' "$*"; }

fetch_git() { # name url ref
    local name="$1" url="$2" ref="$3"
    log "[git] $name @ $ref"
    rm -rf "$V/$name"
    git clone --depth 1 --branch "$ref" --recurse-submodules --shallow-submodules \
        --jobs 8 "$url" "$V/$name" 2>&1 | sed 's/^/    /' || {
        # fallback: ref may be a branch/commit not reachable with --branch
        git clone --depth 1 --recurse-submodules --shallow-submodules \
            --jobs 8 "$url" "$V/$name" 2>&1 | sed 's/^/    /'
        git -C "$V/$name" checkout --detach "$ref" 2>&1 | sed 's/^/    /'
    }
    local rev; rev="$(git -C "$V/$name" rev-parse HEAD)"
    rm -rf "$V/$name/.git"
    find "$V/$name" -name .git -type d -exec rm -rf {} + 2>/dev/null || true
    echo "$name  git  $url  $ref  ($rev)" >> "$MANIFEST"
}

fetch_tar() { # name url
    local name="$1" url="$2"
    log "[tar] $name"
    local f="$TARBALLS/$(basename "$url")"
    rm -f "$f"
    curl -sSL --retry 3 -o "$f" "$url"
    rm -rf "$V/$name" && mkdir -p "$V/$name"
    case "$f" in
        *.tar.bz2) tar -xjf "$f" -C "$V/$name" --strip-components=1 ;;
        *.tar.xz) tar -xJf "$f" -C "$V/$name" --strip-components=1 ;;
        *.tar.gz|*.tgz) tar -xzf "$f" -C "$V/$name" --strip-components=1 ;;
        *) echo "unknown archive: $f"; exit 1 ;;
    esac
    echo "$name  tar  $url" >> "$MANIFEST"
}

# ---------------- build-bootstrapping tools (needed on offline machine) ------
fetch_tar m4         https://ftp.gnu.org/gnu/m4/m4-1.4.19.tar.gz
fetch_tar autoconf   https://ftp.gnu.org/gnu/autoconf/autoconf-2.72.tar.gz
fetch_tar bison      https://ftp.gnu.org/gnu/bison/bison-3.8.2.tar.gz
fetch_tar flex       https://github.com/westes/flex/releases/download/v2.6.4/flex-2.6.4.tar.gz
fetch_tar gperf      https://ftp.gnu.org/gnu/gperf/gperf-3.1.tar.gz
fetch_tar pkgconfig  https://distfiles.ariadne.space/pkgconf/pkgconf-1.9.5.tar.xz

# ---------------- core libraries ---------------------------------------------
fetch_tar zlib       https://github.com/madler/zlib/releases/download/v1.3.2/zlib-1.3.2.tar.gz
fetch_tar readline   https://ftp.gnu.org/gnu/readline/readline-8.3.tar.gz
fetch_tar libusb     https://github.com/libusb/libusb/releases/download/v1.0.30/libusb-1.0.30.tar.bz2
fetch_tar libftdi    https://www.intra2net.com/en/developer/libftdi/download/libftdi1-1.5.tar.bz2
fetch_tar eigen      https://gitlab.com/libeigen/eigen/-/archive/3.4.0/eigen-3.4.0.tar.gz

# ---------------- boost (slimmed) --------------------------------------------
# boostorg/boost is a superproject; libs are submodules.
BOOST_REF="boost-1.92.0"
log "[git] boost @ $BOOST_REF"
rm -rf "$V/boost"
git clone --depth 1 --branch "$BOOST_REF" --recurse-submodules --shallow-submodules \
    --jobs 8 https://github.com/boostorg/boost.git "$V/boost" 2>&1 | sed 's/^/    /'
log "[slim] boost: dropping doc/status/more/tools/tests/examples (KEEP libs/*/meta — Jamroot enumerates buildable libs via meta/libraries.json)"
(
    cd "$V/boost"
    rm -rf doc more status tools/boostbook tools/regex tools/litre tools/auto_index
    find tools -maxdepth 1 -mindepth 1 -not -name build -not -name boost_install -exec rm -rf {} +
    find libs -type d \( -name test -o -name example -o -name examples -o -name doc \
                        -o -name benchmark -o -name benchmarks \) -prune -exec rm -rf {} +
)
rev="$(cd "$V/boost" && rm -rf .git && git rev-parse HEAD 2>/dev/null || true)"
rm -rf "$V/boost/.git"
find "$V/boost" -name .git -type d -exec rm -rf {} + 2>/dev/null || true
echo "boost  git  https://github.com/boostorg/boost  $BOOST_REF  (slim)" >> "$MANIFEST"

# ---------------- EDA tools ---------------------------------------------------
fetch_git yosys            https://github.com/YosysHQ/yosys           yosys-0.44
fetch_git nextpnr          https://github.com/YosysHQ/nextpnr         nextpnr-0.11.1
fetch_git icestorm         https://github.com/YosysHQ/icestorm        main
fetch_git verilator        https://github.com/verilator/verilator     v5.054
fetch_git iverilog         https://github.com/steveicarus/iverilog    v13_0
fetch_git openfpgaloader   https://github.com/trabucayre/openFPGALoader v1.2.0

log "MANIFEST:"
cat "$MANIFEST"
log "du -sh per component:"
du -sh "$V"/* | sort -rh | head -20
log "done."
