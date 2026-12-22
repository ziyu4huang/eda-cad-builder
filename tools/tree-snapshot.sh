#!/usr/bin/env bash
# tools/tree-snapshot.sh — 工作樹快照 / volume 同步的「可執行知識」(2026-12-21)
#
#   tree                              HEAD + 工作樹變更(含 untracked、尊重 .gitignore)→ tree sha。
#                                     走暫存 index:不動 branch / HEAD / index / stash。
#   sync-volume <vol> <image> [tree]   git archive <tree> 串流進容器解包(保留 _builds/output 供續建)。
#   seed-volume <vol> <image> [tree]   sync-volume + 補 submodule mirror(vendor/external/*)。
#                                     git archive 只帶 gitlink 不帶內容;缺了 → 消費組件 die 或被 SKIP。
#   verify-volume <vol> <image>        消費端驗證(fail-closed):0 個 AppleDouble、external 非空、
#                                     主機 in-flight 檔(修改 + untracked)與 volume 雜湊一致。
#
# 為什麼存在(教訓):
#   * 為了 git archive 把未 commit 工作 commit 到暫存分支 = 動使用者的 git 狀態;暫存 index 即可。
#   * macOS bsdtar 把 xattr(com.apple.provenance)合成 ._* AppleDouble 項目,而且自家 tar -tf
#     「不顯示」它們(假綠燈);Linux GNU tar 解出 73+ 個 ._* 檔炸 glob。預防 COPYFILE_DISABLE=1 --no-xattrs;
#     驗證一律在消費端(容器內 GNU tar / find)做。
set -euo pipefail
cd "$(dirname "$0")/.."
cmd="${1:-}"
case "$cmd" in
    tree)
        idx="$(mktemp "${TMPDIR:-/tmp}/eda-snap-index.XXXXXX")"
        trap 'rm -f "$idx"' EXIT
        GIT_INDEX_FILE="$idx" git read-tree HEAD
        GIT_INDEX_FILE="$idx" git add -A 2>/dev/null   # CRLF 正規化警告是雜訊;失敗以退出碼判定
        GIT_INDEX_FILE="$idx" git write-tree
        ;;
    sync-volume)
        vol="${2:?vol}"; image="${3:?image}"; tree="${4:-$(tools/tree-snapshot.sh tree)}"
        git archive "$tree" | docker run --rm -i -v "$vol:/work" "$image" tar -x -C /work
        echo "synced: git archive ${tree:0:12} → volume $vol"
        ;;
    seed-volume)
        vol="${2:?vol}"; image="${3:?image}"; tree="${4:-$(tools/tree-snapshot.sh tree)}"
        tools/tree-snapshot.sh sync-volume "$vol" "$image" "$tree"
        for m in $(git config -f .gitmodules --get-regexp path 2>/dev/null | awk '$2 ~ /^vendor\/external\// {print $2}'); do
            [ -n "$(ls -A "$m" 2>/dev/null | head -1)" ] || { echo "seed-volume: 主機 $m 是空的(submodule 未 init)— 跳過,消費組件會 SKIP/die" >&2; continue; }
            # COPYFILE_DISABLE=1 + --no-xattrs:不合成 AppleDouble(見檔頭)
            COPYFILE_DISABLE=1 tar --no-xattrs -C "$m" -cf - . 2>/dev/null \
                | docker run --rm -i -v "$vol:/work" "$image" bash -c "mkdir -p /work/$m && tar -x -C /work/$m"
            echo "seeded: $m → volume $vol"
        done
        ;;
    verify-volume)
        vol="${2:?vol}"; image="${3:?image}"
        run() { docker run --rm -i -v "$vol:/work" "$image" bash -c "$1"; }
        ad="$(run 'find /work -name "._*" | wc -l')"
        [ "$ad" = "0" ] || { echo "FAIL: volume 有 $ad 個 AppleDouble(._*)檔 — 重跑 seed-volume COPYFILE_DISABLE=1" >&2; exit 1; }
        for m in $(git config -f .gitmodules --get-regexp path 2>/dev/null | awk '$2 ~ /^vendor\/external\// {print $2}'); do
            n="$(run "[ -d /work/$m ] && ls -A /work/$m | wc -l || echo 0")"
            [ "${n:-0}" -gt 1 ] || { echo "FAIL: volume $m 是空的(git archive 不帶 submodule 內容)— 跑 seed-volume" >&2; exit 1; }
        done
        # in-flight 檔雜湊:主機 vs volume
        list="$(mktemp)"; trap 'rm -f "$list"' EXIT
        git ls-files -m -o --exclude-standard -z | tr "\0" "\n" > "$list"
        if [ -s "$list" ]; then
            while IFS= read -r f; do printf "%s  %s\n" "$(md5 -q "$f" 2>/dev/null || echo MISSING)" "$f"; done < "$list" | sort > "$list.host"
            run 'cd /work && while IFS= read -r f; do printf "%s  %s\n" "$(md5sum "$f" 2>/dev/null | cut -d" " -f1 || echo MISSING)" "$f"; done' < "$list" | sort > "$list.vol"
            if ! diff "$list.host" "$list.vol" > "$list.diff"; then
                echo "FAIL: in-flight 檔與 volume 不一致:" >&2; head -n 20 "$list.diff" >&2; rm -f "$list.host" "$list.vol" "$list.diff"; exit 1
            fi
            rm -f "$list.host" "$list.vol" "$list.diff"
            echo "in-flight 檔與 volume 一致: $(wc -l < "$list" | tr -d " ") 個"
        fi
        echo "verify-volume: OK(AppleDouble 0、external 齊、in-flight 一致)"
        ;;
    *)  sed -n '2,16p' "$0"; exit 2 ;;
esac