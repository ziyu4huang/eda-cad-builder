#!/usr/bin/env bash
# tools/pack.sh — 把 output/stage 打包成可搬遷 tarball
set -e
cd "$(dirname "$0")/.."
source builder/common.sh

[ -d "$STAGE_ROOT/bin" ] || die "找不到 $STAGE_ROOT/bin — 請先 tools/build.sh"

name="oss-eda-suite-$ARCH-$(date +%Y%m%d)"
root="$REPO_ROOT/output/$name"
rm -rf "$root"
mkdir -p "$root"
# GNUInstallDirs 在 prefix=/ 時把 share 放進 usr/ — 併回套件根
if [ -d "$STAGE_ROOT/usr/share" ]; then
    mkdir -p "$STAGE_ROOT/share"
    cp -R "$STAGE_ROOT/usr/share"/. "$STAGE_ROOT/share"/ 2>/dev/null || true
    rm -rf "$STAGE_ROOT/usr"
fi
cp -R "$STAGE_ROOT"/. "$root"/
cp "$PATCHES_DIR/environment" "$root/environment"
chmod +x "$root/environment"

log "打包 $name.tar.xz ..."
tar -cJf "$REPO_ROOT/output/$name.tar.xz" -C "$REPO_ROOT/output" "$name"
rm -rf "$root"
log "完成: output/$name.tar.xz ($(du -h "$REPO_ROOT/output/$name.tar.xz" | cut -f1))"
