#!/usr/bin/env bash
# fetch-external.sh — 依 vendor/EXTERNAL.txt 取得 / 更新 external repo 的本地實體
#
# 2026-12-20 起雙模式(轉型過渡;契約 docs/external-repos.md §2):
#   - 已轉 submodule 的 external(vendor/external/<name>/.git 是檔案):
#     本腳本只做「驗證 / 更新 submodule + 寫回 pin」;離線機直接
#     git submodule update --init vendor/external/<name> 或 bundle/tar 搬入。
#   - 未轉的 external(.git 是目錄):維持舊 gitignored mirror 模式。
#
# ⚠️ 只在「有網路的機器」跑(與 tools/vendor.sh 同類;離線契約不涵蓋本腳本)。
# 離線機不跑這支:mirror 目錄(vendor/external/<name>/)以 tar / git bundle 搬入即可,
# builder 只讀本地 mirror。
#
#   tools/fetch-external.sh            # 全部
#   tools/fetch-external.sh pdk-sky130     # 只取一個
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
    if [ -f "$dir/.git" ]; then
        # ── submodule 模式 ──
        if [ -n "${EXTERNAL_UPDATE:-}" ]; then
            newcommit=$(git -C "$dir" fetch -q origin main && git -C "$dir" rev-parse origin/main)
            git -C "$dir" checkout -q --detach "$newcommit"
            commit="$newcommit"
            sed -i.bak -E "s|^($name[[:space:]]+https?://[^[:space:]]+[[:space:]]+)[0-9a-f]+|\1$commit|" "$PIN" && rm -f "$PIN.bak"
            echo "==> [external] $name submodule 已推進到 origin/main(${commit:0:9});pin 寫回 $PIN"
            echo "    記得:git add $dir 後 commit(gitlink 進 core)"
        else
            if ! git -C "$dir" rev-parse HEAD >/dev/null 2>&1; then
                git submodule update --init --depth 1 "$dir"
            fi
            cur=$(git -C "$dir" rev-parse HEAD 2>/dev/null || true)
            if [ "$cur" != "$commit" ]; then
                echo "==> [external] $name submodule @ ${cur:0:9} ≠ pin ${commit:0:9} — git submodule update --init $dir 或 EXTERNAL_UPDATE=1"
            else
                echo "==> [external] $name submodule 已對齊 pin(${commit:0:9})"
            fi
        fi
        if [ -f "$dir/MANIFEST.sha256" ]; then
            ( cd "$dir" && shasum -a 256 -c --quiet MANIFEST.sha256 2>/dev/null ) \
                || ( cd "$dir" && shasum -a 256 -c MANIFEST.sha256 >/dev/null )
            echo "    manifest 驗證通過"
        fi
        continue
    fi
    # ── 舊 mirror 模式(尚未轉 submodule 的 external)──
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
