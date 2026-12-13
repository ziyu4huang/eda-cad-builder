#!/usr/bin/env bash
# fetch-external.sh — 依 vendor/EXTERNAL.txt 取得 / 更新 external repo 的本地 mirror
#
# ⚠️ 只在「有網路的機器」跑(與 tools/vendor.sh 同類;離線契約不涵蓋本腳本)。
# 離線機不跑這支:mirror 目錄(vendor/external/<name>/)以 tar / git bundle 搬入即可,
# builder 只讀本地 mirror。
#
#   tools/fetch-external.sh            # 全部
#   tools/fetch-external.sh sky130     # 只取一個
#   EXTERNAL_UPDATE=1 tools/fetch-external.sh <name>   # (維護者)把 pin 更新到遠端 main
#                                                 並寫回 vendor/EXTERNAL.txt
set -euo pipefail
cd "$(dirname "$0")/.."
EXT="vendor/external"
PIN="vendor/EXTERNAL.txt"
want="${1:-}"
mkdir -p "$EXT"

while read -r name url commit; do
    case "$name" in ''|\#*) continue ;; esac
    [ -z "$want" ] || [ "$want" = "$name" ] || continue
    dir="$EXT/$name"
    if [ -n "${EXTERNAL_UPDATE:-}" ]; then
        commit=$(git ls-remote "$url" refs/heads/main | cut -f1)
        [ -n "$commit" ] || { echo "無法取得 $name 的遠端 main" >&2; exit 1; }
    fi
    cur=""
    [ -d "$dir/.git" ] && cur=$(git -C "$dir" rev-parse HEAD 2>/dev/null || true)
    if [ "$cur" != "$commit" ]; then
        echo "==> [external] $name @ ${commit:0:9}"
        if [ ! -d "$dir/.git" ]; then
            rm -rf "$dir"; mkdir -p "$dir"
            git -C "$dir" init -q
            git -C "$dir" remote add origin "$url"
        fi
        # 單一快照歷史:只取該 commit(--depth 1),mirror 不累積歷史
        git -C "$dir" fetch -q --depth 1 origin "$commit"
        git -C "$dir" checkout -q --detach FETCH_HEAD
        git -C "$dir" gc -q --prune=now
    else
        echo "==> [external] ${name} 已是 pin 的 commit(${commit:0:9})"
    fi
    # 完整性:repo 自帶的 manifest(有的話)
    if [ -f "$dir/MANIFEST.sha256" ]; then
        ( cd "$dir" && shasum -a 256 -c --quiet MANIFEST.sha256 2>/dev/null ) \
            || ( cd "$dir" && shasum -a 256 -c MANIFEST.sha256 >/dev/null )
        echo "    manifest 驗證通過"
    fi
    if [ -n "${EXTERNAL_UPDATE:-}" ]; then
        sed -i.bak -E "s|^($name[[:space:]]+https?://[^[:space:]]+[[:space:]]+)[0-9a-f]+|\1$commit|" "$PIN" && rm -f "$PIN.bak"
        echo "    pin 已寫回 $PIN"
    fi
done < "$PIN"
