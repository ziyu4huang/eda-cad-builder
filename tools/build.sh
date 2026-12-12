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

# 依賴順序:建置工具鏈 →【vendored cmake 自舉(host make+gcc bootstrap):
#            自此一切 cmake 組件都用 _toolchain cmake,host 版本無關】→ 靜態第三方庫
#            → libffi →【套件 CPython:自此一切 python 都用 $STAGE_ROOT/bin/python3】
#            → USB 庫 → STA/PnR 依賴鏈(tcl/swig/or-tools 系列)
#            → SMT 依賴鏈(gmp/mpfr/meson/ninja/cadical/btor2tools)
#            → icestorm(chipdb/bba + icebox 工具群)→ nextpnr → yosys → 模擬器
#            → 燒錄器 → OpenSTA(單一建置)→ OpenROAD(外部連結 OpenSTA)
#            → SMT solvers(z3/yices/boolector/bitwuzla)→ formal 前端(sby/eqy/mcy)
#            → 純 python 套件(amaranth/migen、cocotb/fusesoc)→ prjtrellis
#            → nextpnr-ecp5 → ngspice(SPICE 模擬,連 readline 依賴置於模擬器群)
#            → boringssl(XLS big_int 的 BN 後端,只建 crypto)
#            → xls(DSLX→IR→Verilog HLS 前端;最尾,吃 protobuf/ortools/z3/boringssl/pypkgs)
COMPONENTS=(
    toolchain
    cmake
    zlib
    bzip2
    readline
    libffi
    sqlite
    python
    eigen
    boost
    libusb
    libftdi
    tcl
    pcre2
    swig
    spdlog
    lemon
    cudd
    abseil
    protobuf
    re2
    ortools
    yaml-cpp
    gmp
    mpfr
    meson
    ninja
    cadical
    btor2tools
    icestorm
    icestorm-bba
    nextpnr-ice40
    yosys
    iverilog
    verilator
    ngspice
    openfpgaloader
    opensta
    openroad
    z3
    yices
    boolector
    bitwuzla
    boringssl
    pypkgs
    sby
    eqy
    mcy
    prjtrellis
    nextpnr-ecp5
    xls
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
