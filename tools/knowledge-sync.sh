#!/usr/bin/env bash
# tools/knowledge-sync.sh — docs/lessons.tsv → DSH 知識庫(dsh-plugins/knowledge)單向同步的入口
#
# 落點 = tools/knowledge-sync.py(stage python;邏輯、紀錄衍生規則、selftest 全在那裡的檔頭)。
# 這裡只做:切到 repo 根、找 stage python(絕不落到系統 python — AGENTS.md 環境段)、轉交參數。
#
# 用法:
#   bash -c 'source builder/common.sh; export PATH="$STAGE_ROOT/bin:$PATH"; tools/knowledge-sync.sh --selftest'
#   tools/knowledge-sync.sh              # 同步(寫 ~/.dsh/knowledge/pitfalls.jsonl;DSH_HOME 可改)
#   tools/knowledge-sync.sh --check      # rc 1 = 帳本有新 / 改的列沒進知識庫(audit 接線用)
#   tools/knowledge-sync.sh --dry-run    # 只印計畫
# rc:0 = 完成 / 已同步;1 = --check 過期;2 = 帳本 / 偵測表 / 環境壞掉(fail-closed)
set -u
cd "$(dirname "$0")/.." || exit 2
PY="${STAGE_ROOT:-$PWD/output/stage}/bin/python3"
if [ ! -x "$PY" ]; then
    echo "knowledge-sync: 缺 stage python(${PY})— 先跑 tools/build.sh" >&2
    exit 2
fi
exec "$PY" tools/knowledge-sync.py "$@"
