#!/usr/bin/env bash
# tools/build.sh — 全量/選擇性離線建置(組件順序 = 依賴拓撲序,定義於 builder/components.tsv)
# 用法:
#   tools/build.sh              # 全建(清組件 marker 從頭)
#   ONLY=nextpnr-ice40 tools/build.sh   # 只跑單組件(除錯增量;優先於 GROUP/STAGE,互斥即 die)
#   START=boost tools/build.sh          # 從 boost 開始(前面組件已完成;優先於 GROUP/STAGE)
#   GROUP=fpga,synth tools/build.sh     # 選擇性建置:群組閉包 = 群組命中組件 ∪ 傳遞 deps ∪ boot
#   STAGE=boot|libs|frozen tools/build.sh # 階段前綴(boot=前2;libs=基礎庫段;frozen=unit A 全部
#                                         #  — P3b 重排前 = 前 29,重排後 = 前 35)
#   tools/build.sh --list               # 列印建置順序(逐行組件名)
#   tools/build.sh --list-sources       # 印閉包需要的 vendor/src 來源(partial clone sparse 食譜;
#                                       #  GROUP=/STAGE= 由環境給定,未給 = 全量)
#   tools/build.sh --check              # 校驗 components.tsv(唯一性/builder 對應/deps 已定義/
#   tools/build.sh --force              # 同 FORCE=1:忽略「已建即跳過」marker,全部重編
#                                       # (FORCE=<csv> 只重編指定組件;marker = stage/share/eda/components.d/<name>,
#                                       #  指紋 = builder 腳本 + common.sh + tsv 列 + 來源 MANIFEST pin + patches + deps marker)
#   tools/build.sh --bless              # 為 stage 裡已建的組件補寫指紋 marker(不建置;暖採用既有樹用)
#                                       #  來源 ∈ MANIFEST/unit 合法)
# 建置成功標記:$STAGE_ROOT/share/eda/components(部分建置檢查用;全建模式先清空)
# 相容性:macOS bash 3.2(無 declare -A / mapfile;關聯查表用平行陣列 + 線性查找)
set -e
cd "$(dirname "$0")/.."
source builder/common.sh

TSV=builder/components.tsv
[ -f "$TSV" ] || die "缺 $TSV"

# --- 載入 TSV(欄位見檔頭;空欄位以 '-' 佔位,見 pitfalls 的 IFS=$'\t' 摺疊問題) ---
T_NAMES=(); T_GROUPS=(); T_UNITS=(); T_SOURCES=(); T_DEPS=()
while IFS=$'\t' read -r name group unit sources deps; do
    case "$name" in ''|\#*) continue ;; esac
    T_NAMES+=("$name"); T_GROUPS+=("$group"); T_UNITS+=("$unit"); T_SOURCES+=("$sources"); T_DEPS+=("$deps")
done < "$TSV"

kept() { case " $1 " in *" $2 "*) return 0 ;; *) return 1 ;; esac; }  # KEPT 字串集合成員測試

closure_of() { # <group1,group2> → 依 COMPONENTS 序印出閉包(boot 恆在;deps 正向閉包至不動點)
    local want_g="$1" i c g d changed=1 hit KEPT=" toolchain cmake "
    for i in "${!T_NAMES[@]}"; do
        c=${T_NAMES[$i]}; hit=0
        local IFS=,
        for g in ${T_GROUPS[$i]}; do
            case ",$want_g," in *",$g,"*) hit=1; break ;; esac
        done
        unset IFS
        [ "$hit" = 1 ] && KEPT="$KEPT$c "
    done
    while [ "$changed" = 1 ]; do
        changed=0
        for i in "${!T_NAMES[@]}"; do
            c=${T_NAMES[$i]}
            kept "$KEPT" "$c" || continue
            [ "${T_DEPS[$i]}" = "-" ] && continue
            local IFS=,
            for d in ${T_DEPS[$i]}; do
                kept "$KEPT" "$d" || { KEPT="$KEPT$d "; changed=1; }
            done
            unset IFS
        done
    done
    for i in "${!T_NAMES[@]}"; do
        c=${T_NAMES[$i]}; kept "$KEPT" "$c" && printf '%s\n' "$c"
    done
    return 0   # 末輪 kept 測試回 1 會污染函式返回值(set -e 陷阱)
}

stage_rows() { # <boot|libs|frozen> → 階段前綴(沿建置序取到第一個不匹配列為止)
    local stage="$1" i c
    for i in "${!T_NAMES[@]}"; do
        c=${T_NAMES[$i]}
        case "$stage" in
            boot)   case ",${T_GROUPS[$i]}," in *,boot,*) ;; *) break ;; esac ;;
            libs)   case ",${T_GROUPS[$i]}," in *,boot,*|*,libs,*) ;; *) break ;; esac ;;
            frozen) [ "${T_UNITS[$i]}" = A ] || break ;;
            *) die "未知 STAGE=$stage(可用:boot|libs|frozen)" ;;
        esac
        printf '%s\n' "$c"
    done
    return 0
}

cmd_check_units() { # P6:每個 tracked path 恰屬一 unit(A 凍結/B 活躍/D 資料/H 驗收)
    # 規則與 docs/repo-layout.md §4 同源;分類表一次建成,主迴圈 awk(175k 路徑秒級)
    if [ "$(git rev-parse --is-inside-work-tree 2>/dev/null || echo false)" != "true" ]; then
        echo "SKIP: unit 歸屬檢查(非 git 工作樹 — 容器/archive 樹);有 git 工作樹時強制" \
            && return 0
    fi
    local tmp mapf
    tmp=$(mktemp -d) || return 1
    mapf="$tmp/map.txt"
    # 來源→unit(含 D 資料類:serv 快照、asap7 fixture 來源快取;benchmark 來源快取 = B,
    # 與 cvdp-fixture 同規:veriscope / pdagent-open / iclayout / analoglayoutworld / adb / rtllm)
    awk -F'\t' '!/^#/ && NF>=4 && $4!="-" {n=split($4,a,","); for(j=1;j<=n;j++) print "S:" a[j], $3}' "$TSV" > "$mapf"
    printf 'S:serv D\nS:ibex D\nS:asap7-pnr-fixture D\nS:cvdp-fixture B\n' >> "$mapf"
    printf 'S:rtlbenchls-fixture B\nS:veriscope-fixture B\nS:pdagent-open-fixture B\nS:iclayout-fixture B\nS:analoglayoutworld-fixture B\nS:adb-fixture B\nS:rtllm-fixture B\nS:verilogeval-fixture B\nS:fveval-fixture B\nS:correctbench-fixture B\nS:hls-eval-fixture B\nS:floorset-fixture B\nS:netlistbench-fixture B\n' >> "$mapf"
    # builder/<comp>.sh → unit
    awk -F'\t' '!/^#/ && NF>=3 {print "B:builder/" $1 ".sh", $3}' "$TSV" >> "$mapf"
    # patches/<comp>/NNNN-*.patch → builder unit(目錄名 = 組件名;慣例 patches/README.md)。
    # 非目錄檔 = README.md / environment(執行期契約)記 H;含 .patch 的目錄若組件名
    # 不在 TSV,消費端查無 unit 會 fail = 孤兒 patch 系列紅燈。
    # 跨組件 patch(如 patches/numpy — 目錄名 = 來源名,套用者是 pypkgs):目錄名不是
    # 組件時,反查「來源清單含該名的組件」的 unit
    local p u
    for p in patches/*; do
        [ -e "$p" ] || continue
        if [ -d "$p" ] && ls "$p"/*.patch >/dev/null 2>&1; then
            u=$(awk -F'\t' -v c="$(basename "$p")" '
                !/^#/ && $1==c {print $3; exit}' "$TSV")
            [ -n "$u" ] || u=$(awk -F'\t' -v c="$(basename "$p")" '
                !/^#/ && NF>=4 && $4!="-" { n=split($4,a,","); for(j=1;j<=n;j++) if(a[j]==c) { print $3; exit } }' "$TSV")
            printf 'P:%s %s\n' "$p" "${u:-?}" >> "$mapf"
        else
            printf 'P:%s H\n' "$p" >> "$mapf"
        fi
    done
    local fails=0
    fails=$(git ls-files | awk -v mapf="$mapf" '
        BEGIN {
            while ((getline line < mapf) > 0) { k = line; sub(/ .*/, "", k); v = line; sub(/^[^ ]* /, "", v); m[k] = v }
        }
        function fail(p, why) { printf "FAIL: %s(%s)\n", p, why; bad++ }
        {
            p = $0
            if      (p == "builder/common.sh")                                u = "H"
            else if (index(p, "builder/xls-cmake/") == 1)                     u = "B"
            else if (index(p, "builder/") == 1 && substr(p, length(p)-3) == ".sh") u = m["B:" p]
            else if (p == "tools/gen_xls_cmake.py" || index(p, "tools/xls_") == 1 || \
                     p == "tools/def2gds.py" || p == "tools/xls2gds.sh")      u = "B"
            else if (p == "tools/make_asap7_pnr_fixture.sh")                  u = "D"
            else if (index(p, "patches/") == 1) {
                u = m["P:" p]
                if (u == "") {                       # 子目錄(如 patches/lemon/)→ 退回兩層前綴
                    n = split(p, seg, "/")
                    u = m["P:" seg[1] "/" seg[2]]
                }
            }
            else if (index(p, "vendor/src/") == 1) {
                s = substr(p, 12); sub(/\/.*$/, "", s)
                u = m["S:" s]
            }
            else                                                              u = "H"
            if (u == "" || u == "?") fail(p, "無 unit 歸屬")
            else cnt[u]++
        }
        END {
            printf "units: A=%d B=%d D=%d H=%d\n", cnt["A"], cnt["B"], cnt["D"], cnt["H"]
            exit (bad > 0 ? 1 : 0)
        }') || true   # awk 的 END exit 1(bad>0)會被 set -e 當指派失敗殺掉函式
    printf '%s\n' "$fails" | /usr/bin/grep "^FAIL:" || true
    printf '%s\n' "$fails" | /usr/bin/grep "^units:"
    rm -f "$mapf"
    [ -z "$(printf '%s\n' "$fails" | /usr/bin/grep '^FAIL:')" ] \
        && { echo "PASS: 每個 tracked path 恰屬一 unit(--check-units)"; return 0; } \
        || return 1
}
cmd_check() {
    local err=0 seen="|" i c d s b f
    for i in "${!T_NAMES[@]}"; do
        c=${T_NAMES[$i]}
        case "$seen" in *"|$c|"*) echo "FAIL: 重複組件 $c"; err=1 ;; esac
        seen="$seen$c|"
        [ -f "builder/$c.sh" ] || { echo "FAIL: builder/$c.sh 不存在"; err=1; }
        case ",${T_UNITS[$i]}," in *,A,*|*,B,*) ;; *) echo "FAIL: $c unit 須為 A|B"; err=1 ;; esac
        if [ "${T_DEPS[$i]}" != "-" ]; then
            local IFS=,
            for d in ${T_DEPS[$i]}; do
                case "$seen" in
                    *"|$d|"*) ;;
                    *) echo "FAIL: $c 的 dep「$d」未定義於 tsv"; err=1 ;;
                esac
            done
            unset IFS
        fi
        if [ "${T_SOURCES[$i]}" != "-" ]; then
            local IFS=,
            for s in ${T_SOURCES[$i]}; do
                awk '{print $1}' vendor/MANIFEST.txt | grep -qx "$s" \
                    || { echo "FAIL: $c 的 source「$s」不在 vendor/MANIFEST.txt"; err=1; }
            done
            unset IFS
        fi
    done
    # builder/*.sh 恰有一列(common.sh 除外)
    for f in builder/*.sh; do
        b=$(basename "$f" .sh)
        [ "$b" = common ] && continue
        case "$seen" in *"|$b|"*) ;; *) echo "FAIL: builder/$b.sh 無對應 tsv 列"; err=1 ;; esac
    done
    if [ "$err" = 0 ]; then
        echo "PASS: components.tsv(${#T_NAMES[@]} 組件;唯一性/builder 對應/deps 已定義/來源 ∈ MANIFEST/unit)"
    fi
    return $err
}
cmd_list_sources() {
    local list c s i
    if [ -n "${GROUP:-}" ]; then list=$(closure_of "$GROUP")
    elif [ -n "${STAGE:-}" ]; then list=$(stage_rows "$STAGE")
    else list=$(printf '%s\n' "${T_NAMES[@]}"); fi
    for c in $list; do
        for i in "${!T_NAMES[@]}"; do
            [ "${T_NAMES[$i]}" = "$c" ] || continue
            [ "${T_SOURCES[$i]}" = "-" ] && continue
            local IFS=,
            for s in ${T_SOURCES[$i]}; do printf 'vendor/src/%s\n' "$s"; done
            unset IFS
        done
    done | sort -u
}

# --- 選擇模式:ONLY/START(舊行為,優先;與 GROUP/STAGE 互斥)> GROUP/STAGE > 全量 ---
mode=full
if [ -n "${ONLY:-}" ] || [ -n "${START:-}" ]; then
    mode=legacy
    [ -n "${GROUP:-}${STAGE:-}" ] && die "ONLY/START 與 GROUP/STAGE 互斥"
elif [ -n "${GROUP:-}" ] || [ -n "${STAGE:-}" ]; then
    mode=group
    [ -n "${GROUP:-}" ] && [ -n "${STAGE:-}" ] && die "GROUP 與 STAGE 互斥"
fi

cmd_bless() { # 為已建好的 stage 補 marker(不動任何產物)— 前提:此 stage 確由目前 builder / 來源建出
    local m="$STAGE_ROOT/share/eda/components" n=0 c
    [ -f "$m" ] || die "--bless:stage 沒有組件名 marker($m)— 先全量建置"
    mkdir -p "$STAGE_ROOT/share/eda/components.d"
    while read -r c; do
        [ -n "$c" ] || continue
        [ -f "$REPO_ROOT/builder/$c.sh" ] || continue
        component_fingerprint "$c" > "$STAGE_ROOT/share/eda/components.d/$c"; n=$((n+1))
    done < "$m"
    log "--bless:為 $n 個已建組件寫入指紋 marker(假設 stage 由目前 builder / 來源建出;不是的話 FORCE=1 或冷建置)"
}

case "${1:-}" in
    --force)   FORCE=1; export FORCE; shift; [ -z "${1:-}" ] || die "--force 不可與其他旗標併用" ;;
    --list)
        if [ "$mode" = group ]; then
            if [ -n "${GROUP:-}" ]; then closure_of "$GROUP"; else stage_rows "$STAGE"; fi
        else
            printf '%s\n' "${T_NAMES[@]}"
        fi
        exit 0 ;;
    --list-sources) cmd_list_sources; exit 0 ;;
    --check) cmd_check; exit $? ;;
    --check-units) cmd_check_units; exit $? ;;
    --bless)   cmd_bless; exit $? ;;
    "") : ;;
    *) die "用法: tools/build.sh [--force|--list|--list-sources|--check|--check-units|--bless];選擇:ONLY=/START=/GROUP=/STAGE=" ;;
esac

log "oss-eda-suite builder: arch=$ARCH  nproc=$NPROC"
log "sources=$SRC_DIR  stage=$STAGE_ROOT  mode=$mode"

run_list=()
case "$mode" in
    full|legacy) run_list=("${T_NAMES[@]}") ;;
    group)
        if [ -n "${GROUP:-}" ]; then list=$(closure_of "$GROUP"); else list=$(stage_rows "$STAGE"); fi
        [ -n "$list" ] || die "選擇結果為空(GROUP=$GROUP STAGE=$STAGE)"
        while IFS= read -r c; do run_list+=("$c"); done <<< "$list"
        ;;
esac
# 實際會跑的組件數:ONLY / START 的過濾與下面主迴圈同語義(舊版印的是組件表總數 —
# ONLY=單組件時看起來像全量重建,曾因此誤殺進行中的建置);選擇結果為空 = 選錯名稱 → die
n_sel=0; _skip=1
for c in "${run_list[@]}"; do
    if [ "$mode" = legacy ]; then
        if [ -n "${START:-}" ] && [ "$_skip" = 1 ]; then
            if [ "$c" = "$START" ]; then _skip=0; else continue; fi
        fi
        if [ -n "${ONLY:-}" ] && [ "$ONLY" != "$c" ]; then continue; fi
    fi
    n_sel=$((n_sel + 1))
done
log "選擇組件 $n_sel 個(順序見 builder/components.tsv)"
[ "$n_sel" -gt 0 ] || die "選擇結果為空(ONLY=${ONLY:-} START=${START:-} 不在 components.tsv)"

MARKER="$STAGE_ROOT/share/eda/components"
mkdir -p "$STAGE_ROOT/share/eda" "$STAGE_ROOT/share/eda/components.d"
# 冷建守衛(2026-12-23 L0063):全量模式且 marker 不全(或 FORCE=1)= 這一跑其實是 20–40 分的冷建,
# 不是秒級暖跑 — 一律經 tools/eda-run.sh(tmux + ledger)啟動。直接在下拉 shell / 工具呼叫前景跑過
# 一次 14 分鐘被丟成背景 job。放行條件:ONLY/START(legacy)、EDA_RUN=1(啟動器)、ALLOW_COLD=1
# (tools/cold-build.sh)、PHASES(容器驅動)。負控:拔一個 marker → tools/build.sh 必拒(rc 1)。
if [ "$mode" = full ] && [ -z "${EDA_RUN:-}" ] && [ -z "${ALLOW_COLD:-}" ] && [ -z "${PHASES:-}" ]; then
    have=0; for c in "${run_list[@]}"; do [ -f "$STAGE_ROOT/share/eda/components.d/$c" ] && have=$((have+1)); done
    if [ "$have" -ne "${#run_list[@]}" ] || [ "${FORCE:-0}" = "1" ]; then
        die "這是冷建(marker $have / ${#run_list[@]}$([ "${FORCE:-0}" = "1" ] && echo ';FORCE=1'))— 全量建置一律經 tools/eda-run.sh 啟動(tmux + log + EXIT + ledger),或 ALLOW_COLD=1 / tools/cold-build.sh;單組件迭代用 ONLY=<comp>"
    fi
fi
if [ "$mode" = full ]; then rm -f "$MARKER"; fi

skip=1
for c in "${run_list[@]}"; do
    if [ "$mode" = legacy ]; then
        if [ -n "${START:-}" ] && [ "$skip" = 1 ]; then
            if [ "$c" = "$START" ]; then skip=0; else continue; fi
        fi
        if [ -n "${ONLY:-}" ] && [ "$ONLY" != "$c" ]; then continue; fi
    fi
    run_component "$c"
    grep -qxF "$c" "$MARKER" 2>/dev/null || echo "$c" >> "$MARKER"
done

if [ -z "${ONLY:-}" ]; then
    log "組件建置完成(${#run_list[@]})→ $STAGE_ROOT"
    log "下一步: tools/pack.sh 打包;tools/verify.sh 驗證。"
fi
