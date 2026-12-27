#!/usr/bin/env bash
# tools/plan-tests.sh — CI trigger 規劃器:變更路徑 → 該跑哪些建置/回歸
#
# 用法:
#   tools/plan-tests.sh --diff <base>..<head>   # 依 git diff 變更檔清單規劃
#   tools/plan-tests.sh --all                   # 保守全量
#   tools/plan-tests.sh --selftest              # 黃金案例自檢(秒級;CI 閘 / baseline 前置)
#
# 輸出(逐行 KEY=VALUE):
#   BUILD=FULL | GROUP=<csv> | NONE   # 建置建議(GROUP csv 直接餵 tools/build.sh 求閉包)
#   SUITES=<glob,csv> | all | none    # regression 的 SUITES= 過濾(P2 語意;all=全量)
#   NOTE=<命中的規則說明>
#
# 規則第一命中勝;資料源 = builder/components.tsv。builder/vendor/patch 變更的
# 閉包 = 向下 deps ∪ 向上反向消費者(z3 改 → 連結它的 xls 一併重編;zlib 改 →
# 全部靜態連結的消費者重編)。矩陣以本腳本為唯一真相,文件僅轉錄(防漂移)。
# 相容性:bash 3.2(無 declare -A/mapfile;⚠️ GROUPS 是 bash 特殊陣列,禁用)
set -eu
cd "$(dirname "$0")/.."
TSV=builder/components.tsv
[ -f "$TSV" ] || { echo "缺 $TSV" >&2; exit 2; }

# suite_glob|components(csv) — 較具體的在前(suites_for_comps 依序掃)
SUITE_NEEDS='
sby/bmc-z3|yosys,sby,z3
sby/bmc-yices|yosys,sby,yices
sby/bmc-boolector|yosys,sby,boolector
sby/bmc-btormc|yosys,sby,boolector
sby/bmc-bitwuzla|yosys,sby,bitwuzla
sby/prove-yices|yosys,sby,yices
sby/serv_alu-yices|yosys,sby,yices
sby/upstream-tests|yosys,sby
eqy/plugin-tests|yosys,eqy
mcy/counter-sim|yosys,mcy
e2e/ice40|yosys,nextpnr-ice40,icestorm
e2e/ecp5|yosys,nextpnr-ecp5,prjtrellis
e2e/serv-ecp5|yosys,nextpnr-ecp5,prjtrellis
e2e/serv-pnr|yosys,opensta,openroad
e2e/orfs-ibex-drc|orfs,pdk-sky130,klayout,openroad,yosys,magic
e2e/orfs-ibex|orfs,pdk-sky130,klayout,openroad,yosys
e2e/i2c-sv-gds|orfs,pdk-sky130,klayout,openroad,yosys,magic,netgen
e2e/i2c-xls-gds|xls,orfs,pdk-sky130,klayout,openroad,yosys,magic,netgen
icebox/tools|icestorm
pyhdl/amaranth|pypkgs
pyhdl/migen|pypkgs
python/compileall|python
xls/hls|xls,pypkgs
xls/synth-pnr|xls,yosys,opensta,openroad
xls/gds|xls,yosys,opensta,openroad
yosys/*|yosys
'

closure_csv() { # closure_csv <seed csv> → tsv 列序 csv;向下 deps ∪ boot ∪ 向上反向消費者
    local seeds="$1" name deps d KEPT=" toolchain cmake " changed=1 UP="" phase
    local IFS=,
    for i in $seeds; do KEPT="$KEPT$i "; done
    unset IFS
    # phase1:向下閉包(deps)
    while [ "$changed" = 1 ]; do
        changed=0
        while IFS=$'\t' read -r name _g _u _s deps; do
            case "$name" in ''|\#*) continue ;; esac
            case " $KEPT " in *" $name "*) ;; *) continue ;; esac
            [ "$deps" = "-" ] && continue
            local IFS=,
            for d in $deps; do
                case " $KEPT " in *" $d "*) ;; *) KEPT="$KEPT$d "; changed=1 ;; esac
            done
            unset IFS
        done < "$TSV"
    done
    # phase2:向上閉包(反向消費者;僅由 seeds 傳遞,避免「共用 lib 順帶全編」)
    # ⚠️ 集合字串一律以空白分隔(含頭尾)— 無尾空白會拼出 "z3xls" 這種黏字
    UP=" "
    local IFS=,
    for i in $seeds; do UP="$UP$i "; done
    unset IFS
    changed=1
    while [ "$changed" = 1 ]; do
        changed=0
        while IFS=$'\t' read -r name _g _u _s deps; do
            case "$name" in ''|\#*) continue ;; esac
            [ "$deps" = "-" ] && continue
            case " $KEPT $UP " in *" $name "*) continue ;; esac
            local hit=0
            local IFS=,
            for d in $deps; do
                case " $UP " in *" $d "*) hit=1; break ;; esac
            done
            unset IFS
            [ "$hit" = 1 ] && { UP="$UP$name "; changed=1; }
        done < "$TSV"
    done
    KEPT="$KEPT$UP "
    # phase3:向上帶入的組件可能帶新 deps → 再跑一輪向下閉包
    changed=1
    while [ "$changed" = 1 ]; do
        changed=0
        while IFS=$'\t' read -r name _g _u _s deps; do
            case "$name" in ''|\#*) continue ;; esac
            case " $KEPT " in *" $name "*) ;; *) continue ;; esac
            [ "$deps" = "-" ] && continue
            local IFS=,
            for d in $deps; do
                case " $KEPT " in *" $d "*) ;; *) KEPT="$KEPT$d "; changed=1 ;; esac
            done
            unset IFS
        done < "$TSV"
    done
    local out=""
    while IFS=$'\t' read -r name _g _u _s _d; do
        case "$name" in ''|\#*) continue ;; esac
        case " $KEPT " in *" $name "*) out="$out${out:+,}$name" ;; esac
    done < "$TSV"
    printf '%s' "$out"
    return 0
}

suites_for_comps() { # <comps csv> → 命中的 suite globs(csv;依 SUITE_NEEDS 序)
    local comps="$1" line glob needs hit out="" IFS0="$IFS"
    local IFS='
'
    set +e
    for line in $SUITE_NEEDS; do
        set -e
        [ -n "$line" ] || continue
        glob=${line%%|*}; needs=${line#*|}
        hit=0
        local IFS=,
        for c in $comps; do
            case ",$needs," in *",$c,"*) hit=1; break ;; esac
        done
        unset IFS
        IFS="$IFS0"
        if [ "$hit" = 1 ]; then out="$out${out:+,}$glob"; fi
    done
    set -e
    IFS="$IFS0"
    printf '%s' "$out"
    return 0
}

# —— 規則引擎:第一命中勝。輸入 stdin = 變更路徑(每行一個)——
plan_for_paths_core() {
    local path comp comps="" uniq="" out c IFS0="$IFS"
    while IFS= read -r path; do
        [ -n "$path" ] || continue
        case "$path" in
            builder/common.sh|tools/build.sh|builder/components.tsv|tools/test-linux-docker.sh)
                echo "BUILD=FULL"; echo "SUITES=all"
                echo "NOTE=基礎設施變更($path)→ 全量"; return 0 ;;
        esac
        case "$path" in
            builder/xls-cmake/*|tools/gen_xls_cmake.py|tools/xls_*)
                comps="$comps${comps:+,}xls"; continue ;;
        esac
        case "$path" in
            builder/*.sh)
                comp=$(basename "$path" .sh)
                [ "$comp" = common ] && continue
                comps="$comps${comps:+,}$comp"; continue ;;
        esac
        case "$path" in
            patches/*/*.patch)
                comp=$(echo "$path" | cut -d/ -f2)  # 目錄名 = 組件名(慣例 patches/README.md)
                # 目錄名是組件 → 直接觸發;否則為跨組件 patch(目錄名 = 來源名,如
                # patches/numpy 由 pypkgs 套用)→ 落到下一段的來源反查
                if awk -F'\t' -v c="$comp" '!/^#/ && $1==c {f=1} END {exit !f}' "$TSV"; then
                    comps="$comps${comps:+,}$comp"; continue
                fi ;;
        esac
        case "$path" in
            vendor/src/*|patches/*/*.patch)
                case "$path" in vendor/src/*) comp=$(echo "$path" | cut -d/ -f3) ;; esac  # patches: comp 已在上段設定
                while IFS=$'\t' read -r name _g _u srcs _d; do
                    case "$name" in ''|\#*) continue ;; esac
                    [ "$srcs" = "-" ] && continue
                    case ",$srcs," in *",$comp,"*) comps="$comps${comps:+,}$name" ;; esac
                done < "$TSV"
                continue ;;
        esac
        case "$path" in
            tests/pnr/*)
                echo "BUILD=NONE"; echo "SUITES=e2e/serv-pnr,xls/synth-pnr,xls/gds"
                echo "NOTE=tests/pnr fixture → P&R/XLS 下游 suites"; return 0 ;;
            tests/serv/*)
                echo "BUILD=NONE"; echo "SUITES=e2e/serv-ecp5,e2e/serv-pnr,sby/serv_alu-yices"
                echo "NOTE=tests/serv fixture → SERV 全鏈 suites"; return 0 ;;
            tests/orfs/*|tests/ibex/*)
                echo "BUILD=NONE"; echo "SUITES=e2e/orfs-ibex-drc,e2e/orfs-ibex"
                echo "NOTE=ORFS/Ibex fixture(A6)→ ORFS-ibex suites;建置不受影響"; return 0 ;;
            tests/*|tools/xls2gds.sh|tools/def2gds.py)
                echo "BUILD=NONE"; echo "SUITES=none"
                echo "NOTE=純 fixture/工具($path);verify 相關 gate 手動挑"; return 0 ;;
        esac
        case "$path" in
            tools/verify.sh|tools/regression.sh|tools/baseline.sh|tools/audit-offline.sh|tools/pack.sh)
                echo "BUILD=NONE"; echo "SUITES=none"
                echo "NOTE=harness 變更($path)→ 跑該腳本自身"; return 0 ;;
        esac
        case "$path" in
            docs/*|README.md|AGENTS.md|.agents/*|.zcode/*) continue ;;
        esac
        echo "BUILD=FULL"; echo "SUITES=all"
        echo "NOTE=未知路徑($path)→ 保守全量"; return 0
    done
    if [ -z "$comps" ]; then
        echo "BUILD=NONE"; echo "SUITES=none"; echo "NOTE=無觸發路徑"; return 0
    fi
    for c in $(echo "$comps" | tr ',' ' '); do
        case " $uniq " in *" $c "*) ;; *) uniq="$uniq $c" ;; esac
    done
    out=$(closure_csv "$(echo "$uniq" | sed 's/^ *//')")
    echo "BUILD=GROUP=$out"
    # suites 以「整個閉包」計算(xls 進閉包 → xls/* suites 該跑)
    suites=$(suites_for_comps "$out")
    if [ -n "$suites" ]; then echo "SUITES=$suites"; else echo "SUITES=none"; fi
    echo "NOTE=組件種子:$(echo "$uniq" | sed 's/^ *//')(閉包含向下 deps 與向上反向消費者)"
    return 0
}

plan_for_paths() { # 包住 plan_for_paths_core:既有 BUILD / SUITES / NOTE 之後附加 SMOKE=
    # SMOKE=<verify 閘 id csv> = tools/verify-gates.tsv 登錄表中與這次變更相關的閘(三層階梯的 L2 子集;
    # 改單一組件時先跑這些再跑全量 — 全量 verify 只剩 ~4 分,子集的價值是「先看相關的」與覆蓋矩陣)
    local out build smoke="" ids
    out="$(plan_for_paths_core "$@")" || return $?
    printf '%s\n' "$out"
    build="$(printf '%s\n' "$out" | sed -n 's/^BUILD=//p')"
    vg=tools/verify-gates.sh
    [ -f tools/verify-gates.tsv ] || { echo "SMOKE=none"; return 0; }
    case "$build" in
        FULL) smoke=all ;;
        GROUP=*) smoke=$("$vg" list --comps "${build#GROUP=}" | awk -F'\t' '$1 ~ /^[0-9]+$/ {print $1}') ;;
        NONE)  case "$out" in
                   *tests/orfs*|*tests/ibex*) smoke=$("$vg" list --area "Phase 7"; "$vg" list --area "Phase 8"; "$vg" list --area "ORFS") ;;
                   *tests/serv*)              smoke=$("$vg" list --area "SERV") ;;
                   *tests/pnr*)               smoke=$("$vg" list --area "P&R"; "$vg" list --area "STA") ;;
                   *tests/xls*|*xls2gds*)     smoke=$("$vg" list --area "Phase 5") ;;
                   *harness*變更*)            smoke=all ;;
               esac ;;
    esac
    [ "$smoke" = all ] && { echo "SMOKE=all"; return 0; }
    ids="$(printf '%s\n' "$smoke" | awk -F'\t' '$1 ~ /^[0-9]+$/ {print $1}' | sort -n | uniq | paste -s -d, -)"
    echo "SMOKE=${ids:-none}"
}
cmd_selftest() {
    local fail=0 vg=tools/verify-gates.sh
    check() { # check <desc> <path> <key> <expected>
        local desc="$1" path="$2" key="$3" want="$4" got
        got=$(printf '%s\n' "$path" | plan_for_paths | grep "^$key=" | cut -d= -f2-)
        if [ "$got" = "$want" ]; then
            echo "ok   $desc: $key=$got"
        else
            echo "FAIL $desc: $key want=[$want] got=[$got]"; fail=1
        fi
    }
    check "基礎設施"     "tools/build.sh"                    BUILD FULL
    check "基礎設施suites" "builder/common.sh"                SUITES all
    check "單一builder"  "builder/openroad.sh"               BUILD "GROUP=toolchain,cmake,zlib,bzip2,readline,libffi,sqlite,python,eigen,boost,tcl,pcre2,swig,spdlog,lemon,cudd,abseil,protobuf,re2,ortools,yaml-cpp,opensta,openroad"
    check "z3連動xls"    "builder/z3.sh"                     BUILD "GROUP=toolchain,cmake,zlib,bzip2,readline,libffi,sqlite,python,eigen,spdlog,abseil,protobuf,re2,ortools,z3,xls"
    check "z3 suites"    "builder/z3.sh"                     SUITES "sby/bmc-z3,e2e/i2c-xls-gds,python/compileall,xls/hls,xls/synth-pnr,xls/gds"
    check "xls patch"    "patches/xls/0001-grpc-cut.patch"   BUILD "GROUP=toolchain,cmake,zlib,bzip2,readline,libffi,sqlite,python,eigen,spdlog,abseil,protobuf,re2,ortools,z3,xls"
    check "numpy patch跨組件" "patches/numpy/0001-distutils-msvc-import-stub.patch" BUILD "GROUP=toolchain,cmake,zlib,bzip2,readline,libffi,sqlite,python,pypkgs"
    check "vendor反查"   "vendor/src/z3/src/api/cpp/z3.cpp"  BUILD "GROUP=toolchain,cmake,zlib,bzip2,readline,libffi,sqlite,python,eigen,spdlog,abseil,protobuf,re2,ortools,z3,xls"
    check "tests/pnr"    "tests/pnr/gcd.sdc"                 SUITES "e2e/serv-pnr,xls/synth-pnr,xls/gds"
    check "tests/serv"   "tests/serv/top.sv"                 SUITES "e2e/serv-ecp5,e2e/serv-pnr,sby/serv_alu-yices"
    check "文件免測"     "docs/notes.md"                     BUILD NONE
    check "harness"      "tools/regression.sh"               SUITES none
    check "unknown保守"  "Makefile"                          BUILD FULL
    check "SMOKE:單一builder 給閘 id" "builder/openroad.sh"       SMOKE "$("$vg" list --comps toolchain,cmake,zlib,bzip2,readline,libffi,sqlite,python,eigen,boost,tcl,pcre2,swig,spdlog,lemon,cudd,abseil,protobuf,re2,ortools,yaml-cpp,opensta,openroad | awk -F'\t' '$1 ~ /^[0-9]+$/ {print $1}' | sort -n | uniq | paste -s -d, -)"
    check "SMOKE:文件免測"  "docs/notes.md"                     SMOKE none
    check "SMOKE:未知保守"  "Makefile"                          SMOKE all
    check "SMOKE:tests/serv → SERV 區閘" "tests/serv/top.sv"      SMOKE "$("$vg" list --area SERV | awk -F'\t' '$1 ~ /^[0-9]+$/ {print $1}' | sort -n | uniq | paste -s -d, -)"
    if [ "$fail" = 0 ]; then echo "SELFTEST: ALL GREEN"; else echo "SELFTEST: RED"; fi
    return $fail
}

case "${1:-}" in
    --selftest) cmd_selftest; exit $? ;;
    --all)      echo "BUILD=FULL"; echo "SUITES=all"; echo "SMOKE=all"; echo "NOTE=--all 保守全量"; exit 0 ;;
    --diff)
        shift
        [ -n "${1:-}" ] || { echo "用法: --diff <base>..<head>" >&2; exit 2; }
        git diff --name-only "$1" | plan_for_paths
        ;;
    "") echo "用法: tools/plan-tests.sh --diff <base>..<head> | --all | --selftest" >&2; exit 2 ;;
    *) echo "未知參數 $1" >&2; exit 2 ;;
esac
