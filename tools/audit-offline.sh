#!/usr/bin/env bash
# tools/audit-offline.sh — 離線性稽核:確認建置路徑零網路操作
# (vendor 已就地化;build.sh/builder/* 不應含任何 fetch/curl/wget/git clone)
set -e
cd "$(dirname "$0")/.."
fails=0
patterns='(curl|wget)[[:space:]]|git[[:space:]]+(clone|fetch|pull|submodule[[:space:]]+update)|https?://(ftp\.gnu|github\.com|gitlab|pkgconf|intra2net|zlib\.net|distfiles|people\.eecs)'

# 排除 vendor.sh(它本來就是「有網路機」專用)與文件
hits=$(grep -rEn "$patterns" tools/build.sh tools/pack.sh tools/verify.sh builder/ 2>/dev/null || true)
if [ -n "$hits" ]; then
    echo "FAIL: 建置路徑發現疑似網路操作:"
    echo "$hits"
    fails=1
else
    echo "PASS: tools/build.sh + builder/* 零網路操作"
fi

# vendor 完整性:每個 MANIFEST 項目都要在 vendor/src 有實體
while read -r line; do
    name=$(echo "$line" | awk '{print $1}')
    if [ ! -d "vendor/src/$name" ] || [ -z "$(ls -A "vendor/src/$name" 2>/dev/null)" ]; then
        echo "FAIL: vendor/src/$name 缺失或空"
        fails=1
    fi
done < vendor/MANIFEST.txt
[ $fails -eq 0 ] && echo "PASS: vendor/src 與 MANIFEST.txt 一致($(grep -c . vendor/MANIFEST.txt) 個來源)"

# vendor 純淨性:不得殘留任何建置產物(in-source 建置會汙染 vendor)
artifacts=$(find vendor/src \( -name config.status -o -name config.log -o -name config.cache \
    -o -name .libs -o -name bin.v2 -o -name CMakeCache.txt -o -name conftest \! -name conftest.\* \) 2>/dev/null | head -10)
if [ -n "$artifacts" ]; then
    echo "FAIL: vendor/src 有建置殘留:"
    echo "$artifacts"
    fails=1
else
    echo "PASS: vendor/src 無建置產物殘留"
fi

exit $fails
