#!/usr/bin/env bash
# tools/make_rtlbenchls_taskpack.sh — RTL-BenchLS(hkust-zhiyao;Direct 1.1 / 2.1 / 3.1)
# 的 fixture 與 taskpack 產生器入口(鐵則 3:網路前置寫成 tools/ 產生器,成品 commit、離線可重跑)。
#
# 來源:git https://github.com/hkust-zhiyao/RTL-BenchLS @ f502753(評分程式 MIT)
#      + Hugging Face sebsastianWJ007/RTL-BenchLS(資料彙編 CC BY 4.0;題內 RTL 保留上游原授權)
#      — pin 全在 tools/agentbench/rtlbenchls_select.json。
# 收錄範圍 = 授權查證(2026-12-20)判定「來源授權明確允許再散布」且「開源評分路線控制組已驗」
# 的 692 題;其餘不收並留痕(pack 的 REJECTS.md)。
#
# 用法:
#   tools/make_rtlbenchls_taskpack.sh fixture     # 【網路機】抓 repo + HF shard(逐檔驗 sha256)
#                                               #   → 還原 → 追蹤式修剪 → vendor/src/rtlbenchls-fixture
#   tools/make_rtlbenchls_taskpack.sh fixture-check   # 離線可跑:以既有完整樹重算修剪並逐位元組對照
#   tools/make_rtlbenchls_taskpack.sh selftest [--jobs N] [--only PREFIX] [--emit-budget]
#                                               # 離線:全數題雙向自檢(正控 / 官方負控 / 起始檔)
#   tools/make_rtlbenchls_taskpack.sh transcribe  # 離線:決定性轉錄 → tools/agentbench/taskpack/rtlbenchls
#   tools/make_rtlbenchls_taskpack.sh check       # 離線:重算並逐位元組對照(換 cwd 再跑一次)
#   tools/make_rtlbenchls_taskpack.sh negctl …    # 初步驗證的負控驅動(同 selftest;參數轉給)
#
# HF 資料集 3.8 GiB(壓縮),只在重生 fixture 時需要;下載快取 vendor/tarballs/rtlbenchls/
# (gitignored)。成品 fixture ≈ 30 MiB(只有選中各題實際會被評分器 / 物化器開啟的檔)。
# 評分 = 上游官方評分器原文(Yosys + 內建 read_slang,經 tools/agentbench/rtlbenchls-shim/)。
set -e
cd "$(dirname "$0")/.."
REPO="$PWD"
PY="$REPO/output/stage/bin/python3"
[ -x "$PY" ] || { echo "缺 stage python($PY)— 先跑 tools/build.sh" >&2; exit 2; }
export PATH="$REPO/output/stage/bin:$PATH"   # 評分器呼叫 python3 / yosys
mode="${1:-}"; [ $# -gt 0 ] && shift
A="$REPO/tools/agentbench"

case "$mode" in
  fixture)
    "$PY" -B "$A/rtlbenchls_fixture.py" restore      # 抓(已快取則略過)+ 還原完整樹
    "$PY" -B "$A/rtlbenchls_fixture.py" prune
    ;;
  fixture-check)  "$PY" -B "$A/rtlbenchls_fixture.py" prune --check ;;
  selftest|negctl) "$PY" -B "$A/rtlbenchls_transcribe.py" selftest "$@" ;;
  transcribe)
    "$PY" -B "$A/rtlbenchls_transcribe.py" transcribe
    ;;
  check)
    "$PY" -B "$A/rtlbenchls_transcribe.py" check
    ( cd "$REPO/tools" && "$PY" -B agentbench/rtlbenchls_transcribe.py check )   # cwd 無關性
    ;;
  *) echo "用法:$0 {fixture|fixture-check|selftest|transcribe|check}"; exit 2 ;;
esac
