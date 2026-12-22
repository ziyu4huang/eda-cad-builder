#!/usr/bin/env bash
# tools/taskpack-lint.sh — taskpack 契約靜態檢查的入口(實作與檢查項說明見
# tools/agentbench/taskpack_lint.py)。用 stage 的 python(需要 PyYAML);
# 沒有 stage python 時回 SKIP(rc 0)— audit 在無 stage 的環境不因此紅燈。
# 用法與 TP_ROOT 環境變數見實作檔頭。
set -e
REPO="${TP_ROOT:-$(cd "$(dirname "$0")/.." && pwd)}"
PY="$REPO/output/stage/bin/python3"
# Linux:stage python 是 --enable-shared,libpython 在 stage/lib;build 子殼層以外的呼叫端(audit)
# 不帶 LD_LIBRARY_PATH 會以 127 收場(看起來像 command not found)— 2026-12-21 Linux audit 實證。
# macOS 由 @rpath 解析、不需要,故只在 lib 目錄存在時前置。
[ -d "$REPO/output/stage/lib" ] && export LD_LIBRARY_PATH="$REPO/output/stage/lib:${LD_LIBRARY_PATH:-}"
if [ ! -x "$PY" ]; then
    echo "SKIP: taskpack-lint(無 stage python:$PY)"
    exit 0
fi
exec "$PY" "$(cd "$(dirname "$0")" && pwd)/agentbench/taskpack_lint.py" "$@"
