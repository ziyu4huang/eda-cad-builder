#!/usr/bin/env bash
# tools/build.sh — 全量離線建置(組件順序 = 依賴拓撲序)
# 用法:
#   tools/build.sh              # 全建
#   ONLY=nextpnr-ice40 tools/build.sh   # 只跑單組件(除錯增量)
#   START=boost tools/build.sh          # 從 boost 開始(前面組件已完成)
set -e
cd "$(dirname "$0")/.."
source builder/common.sh

log "oss-eda-suite builder: arch=$ARCH  nproc=$NPROC"
log "sources=$SRC_DIR  stage=$STAGE_ROOT"

# 依賴順序:建置工具鏈 → 靜態第三方庫 → USB 庫 → icestorm(chipdb/bba)
#            → nextpnr → yosys → 模擬器 → 燒錄器
COMPONENTS=(
    toolchain
    zlib
    readline
    eigen
    boost
    libusb
    libftdi
    icestorm
    icestorm-bba
    nextpnr-ice40
    yosys
    iverilog
    verilator
    openfpgaloader
)

skip=1
for c in "${COMPONENTS[@]}"; do
    if [ -n "${START:-}" ] && [ "$skip" = 1 ]; then
        if [ "$c" = "$START" ]; then skip=0; else continue; fi
    fi
    if [ -n "${ONLY:-}" ] && [ "$ONLY" != "$c" ]; then continue; fi
    run_component "$c"
done

if [ -z "${ONLY:-}" ]; then
    log "全部組件建置完成 → $STAGE_ROOT"
    log "下一步: tools/pack.sh 打包;tools/verify.sh 驗證。"
fi
