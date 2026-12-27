#!/usr/bin/env bash
# tools/proven.sh — 三層驗證階梯的 L1「proven」層:儀器本身量得到嗎?
# (docs/self-improve-plan-v2.md §2 / SDL1;入口 = tools/baseline.sh proven)
#
#   tools/baseline.sh proven [--sample N] [--full] [--only selftests|controls] [--selftest]
#     --sample N   每個帶 selftest/good 的 pack 抽 N 題(預設 1;依 C-locale 排序取前 N,決定性)
#     --full       全部有正控的題(慢:ADB / ORFS 題每題數十秒到數分鐘;phase 收尾才用)
#     --only …     只跑一段:selftests(A)/ controls(B)
#     --selftest   本層自己的對照測試:正控 = demo pack 抽樣綠;負控 = 把 demo 的 good.sv
#                  換成 bad.sv → 本層必紅(儀器量不到「好解變壞解」= 儀器壞了)
#
# 內容(只接線既有檢查,**不新寫閘**):
#   A 儀器自測 — 每一支都自帶負控:
#     tools/lesson-lint.sh --selftest(正控 1 + 負控 11)· tools/plan-tests.sh --selftest(黃金案例)
#     · bun tools/dispatch.ts selftest(整合前閘壞題必擋;無 bun → SKIP 帶理由)
#     · tools/agentbench/agentbench.sh selftest(十八斷言)· tools/taskpack-lint.sh(E1–E8)
#     · ab.py check(AB5 私有題污染 grep)
#   B 正控 / 負控抽樣 — 每個帶 selftest/good 的 pack:
#     good(selftest/good 目錄或 selftest/good.* 檔)→ ab.py verify 期望 rc 0(PASS)
#     負控 = selftest/bad(目錄或 bad.* 檔)若在,否則空目錄當 solution → 期望 rc ≠ 0
#     (verifier 短路於 validity)。無 selftest/good 的 pack(cvdp / cvdp_agentic / veriscope:
#     上游不釋出參考解)記 NOTRUN 帶理由 — 不算過、不算錯、但一定列出。
#   產出:_builds/proven-<ts>.tsv(kind pack task control expect got rc secs note)+ 摘要;
#   任何「期望外」(good 不 PASS / 負控 PASS / selftest 紅)= rc 1。rc 3 = 題目平台閘 SKIP,如實記。
#   階梯規則:本層紅 = 儀器壞了,smoke / regression 的數字不可信 — baseline.sh local 先跑本層
#   (PROVEN=0 跳過),紅則 exit 4 不跑三件套。
# 環境變數:PROVEN_PACKS=<csv> 限 pack;PROVEN_ROOTS=<dir> 覆蓋 taskpack 根(selftest 用)。
# 相容性:bash 3.2 + BSD / GNU awk(regex 一律字串形;變數後緊接中文字元一律大括號)。
set -uo pipefail
cd "$(dirname "$0")/.." || exit 2
source builder/common.sh
set +e   # common.sh 開 -e;本層要「記錄紅燈後繼續量」,只保留 -u / pipefail(2026-12-22 首跑:第一個負控 rc≠0 就把腳本殺了)
export PATH="$STAGE_ROOT/bin:$PATH"
PY="$STAGE_ROOT/bin/python3"
[ -x "$PY" ] || { echo "proven: 缺 stage python(${PY})— 先跑 tools/build.sh" >&2; exit 2; }
[ -d "$STAGE_ROOT/share/tcl8.6" ] && export TCL_LIBRARY="$STAGE_ROOT/share/tcl8.6"
if [ "$(uname)" != "Darwin" ]; then
    export LD_LIBRARY_PATH="$STAGE_ROOT/lib:${LD_LIBRARY_PATH:-}"
else
    export DYLD_LIBRARY_PATH="$STAGE_ROOT/lib:${DYLD_LIBRARY_PATH:-}"
fi

SAMPLE=1; FULL=0; ONLY=""; SELFTEST=0
while [ $# -gt 0 ]; do
    case "$1" in
        --sample)   SAMPLE="$2"; shift 2 ;;
        --full)     FULL=1; shift ;;
        --only)     ONLY="$2"; shift 2 ;;
        --selftest) SELFTEST=1; shift ;;
        -h|--help)  sed -n '2,/^set -uo/p' "$0" | sed '$d'; exit 0 ;;
        *) echo "proven: 未知參數 $1" >&2; exit 2 ;;
    esac
done
ROOTS="${PROVEN_ROOTS:-$REPO_ROOT/tools/agentbench/taskpack}"
TS="$(date +%Y%m%d-%H%M%S)"; RD="$BUILDS_ROOT/proven-$TS"; OUT="$RD.tsv"
mkdir -p "$RD"; printf 'kind\tpack\ttask\tcontrol\texpect\tgot\trc\tsecs\tnote\n' > "$OUT"
total=0; bad=0; skip=0; notrun=0

record() { # record <kind> <pack> <task> <control> <expect> <got> <rc> <secs> <note>
    printf '%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\n' "$@" >> "$OUT"
    total=$((total+1))
    case "$6" in
        OK) printf '  \033[32mPASS\033[0m %-9s %-14s %-36s %-5s %ss %s\n' "$1" "$2" "$3" "$4" "$8" "$9" ;;
        SKIP) skip=$((skip+1)); printf '  SKIP     %-9s %-14s %-36s %-5s %ss %s\n' "$1" "$2" "$3" "$4" "$8" "$9" ;;
        NOTRUN) notrun=$((notrun+1)); printf '  NOTRUN   %-9s %-14s %-36s %-5s %s\n' "$1" "$2" "$3" "$4" "$9" ;;
        *) bad=$((bad+1)); printf '  \033[31mFAIL\033[0m %-9s %-14s %-36s %-5s expect=%s got=%s rc=%s %ss %s\n' "$1" "$2" "$3" "$4" "$5" "$6" "$7" "$8" "$9" ;;
    esac
}

# ---- A 儀器自測 ---------------------------------------------------------------
run_selftest() { # <name> <expect-rc> <cmd...>
    local name="$1" exprc="$2"; shift 2; local t0 rc got
    t0=$(date +%s); "$@" > "$RD/st-$name.log" 2>&1; rc=$?; t0=$(( $(date +%s) - t0 ))
    if [ "$rc" -eq "$exprc" ]; then got=OK; else got="rc=$rc"; fi
    record selftest - - "$name" "rc=$exprc" "$got" "$rc" "$t0" "log:$RD/st-$name.log"
}
section_selftests() {
    echo "== A 儀器自測(全部 selftest;每一支都自帶負控)=="
    run_selftest lesson-lint   0 tools/lesson-lint.sh --selftest
    run_selftest plan-tests    0 tools/plan-tests.sh --selftest
    if command -v bun >/dev/null 2>&1; then
        run_selftest dispatch   0 bun tools/dispatch.ts selftest
    else
        record selftest - - dispatch "rc=0" SKIP - 0 "SKIP:無 bun(整合前閘對照測試需要 bun)"
    fi
    run_selftest agentbench    0 tools/agentbench/agentbench.sh selftest
    run_selftest taskpack-lint 0 tools/taskpack-lint.sh
    run_selftest ab-check      0 "$PY" tools/agentbench/ab.py check
    run_selftest knowledge-sync 0 tools/knowledge-sync.sh --selftest
    run_selftest sdl5-triage  0 tools/agentbench/sdl5-triage.sh --selftest
    run_selftest dispatch-log 0 tools/agentbench/sdl5-dispatch-log.sh --selftest
}

# ---- B 正控 / 負控抽樣 --------------------------------------------------------
packs_wanted() { # 列出 pack 目錄(可被 PROVEN_PACKS 限縮)
    local p
    for p in "$ROOTS"/*/; do
        p="${p%/}"; [ -d "$p" ] || continue
        [ -n "${PROVEN_PACKS:-}" ] && case ",$PROVEN_PACKS," in *",$(basename "$p"),"*) ;; *) continue ;; esac
        basename "$p"
    done | LC_ALL=C sort
}
eligible_tasks() { # <pack> → 有 task.yaml 且有 good 解的題目(排序)
    local pack="$1" t
    for t in "$ROOTS/$pack"/*/; do
        t="${t%/}"; [ -f "$t/task.yaml" ] || continue
        if [ -e "$t/selftest/good" ] || ls "$t"/selftest/good* >/dev/null 2>&1; then basename "$t"; fi
    done | LC_ALL=C sort
}
good_path()  { local t="$1"; if [ -e "$t/selftest/good" ]; then echo "$t/selftest/good"; else ls "$t"/selftest/good* | head -1; fi; }
bad_path()   { local t="$1"; if [ -e "$t/selftest/bad" ]; then echo "$t/selftest/bad"; elif ls "$t"/selftest/bad* >/dev/null 2>&1; then ls "$t"/selftest/bad* | head -1; else echo "-"; fi; }
first_literal_glob() { # <taskdir> → validity 第一個無萬用字元的 glob(如 solution/floorplan.json);無 → 空
    grep -E '^[[:space:]]*-?[[:space:]]*glob:' "$1/task.yaml" 2>/dev/null \
        | sed -E 's/.*glob:[[:space:]]*//; s/[[:space:]]+#.*$//; s/^["'"'"']//; s/["'"'"']$//' \
        | grep -vE '[*?\[]' | head -1
}
stage_solution() { # <taskdir> <good/bad 路徑> <stage 目錄> → 要交給 ab.py 的路徑
    # 自備解的檔名未必等於 validity 的字面檔名(floorset good.json → solution/floorplan.json、
    # fveval good.sva → solution/assertion.sva);verify.sh 各自手拼暫存目錄,這裡由 task.yaml
    # 的 validity glob 推出來(萬用字元 glob → 檔名不拘,原樣)。
    local t="$1" p="$2" sd="$3" lit name f
    lit="$(first_literal_glob "$t")"
    [ -n "$lit" ] || { echo "$p"; return; }
    name="${lit#solution/}"
    if [ -d "$p" ]; then
        [ -e "$p/$name" ] && { echo "$p"; return; }       # 目錄內已有預期檔名
        f="$(ls "$p" 2>/dev/null | head -1)"; [ -n "$f" ] || { echo "$p"; return; }
        mkdir -p "$sd"; cp "$p/$f" "$sd/$name"; echo "$sd"; return
    fi
    [ "$(basename "$p")" = "$name" ] && { echo "$p"; return; }
    mkdir -p "$sd"; cp "$p" "$sd/$name"; echo "$sd"
}
run_control() { # <pack> <task> <control> <expect rc-spec> <solution>
    local pack="$1" task="$2" ctl="$3" expect="$4" sol="$5" t0 rc got
    local note="solution:$sol"   # 分行:bash 3.2 同一行 local 的右邊讀不到左邊剛設的變數
    t0=$(date +%s)
    "$PY" tools/agentbench/ab.py verify "$ROOTS/$pack/$task" "$sol" --agent gate --results "$RD/results" > "$RD/$pack-$task-$ctl.log" 2>&1; rc=$?
    t0=$(( $(date +%s) - t0 ))
    got="rc=$rc"
    if [ "$rc" -eq 3 ]; then got=SKIP; note="$note(平台閘 SKIP)"
    elif [ "$expect" = "rc=0" ] && [ "$rc" -eq 0 ]; then got=OK
    elif [ "$expect" = "rc!=0" ] && [ "$rc" -ne 0 ]; then got=OK; fi
    record control "$pack" "$task" "$ctl" "$expect" "$got" "$rc" "$t0" "$note"
}
section_controls() {
    local pack tasks n take t task gp bp cnt
    echo "== B 正控 / 負控抽樣(每 pack 前 $SAMPLE 題$( [ "$FULL" -eq 1 ] && echo ';--full 全部'))=="
    for pack in $(packs_wanted); do
        tasks="$(eligible_tasks "$pack")"
        if [ -z "$tasks" ]; then
            record control "$pack" - - "good→PASS" NOTRUN - 0 "NOTRUN:無 selftest/good(上游不釋出參考解;負控面 = verify.sh 既有 stub 閘)"
            continue
        fi
        n=$(printf '%s\n' "$tasks" | wc -l | tr -d ' ')
        if [ "$FULL" -eq 1 ]; then take="$tasks"; else take="$(printf '%s\n' "$tasks" | head -n "$SAMPLE")"; fi
        cnt=0
        while read -r task; do
            [ -n "$task" ] || continue
            gp="$(good_path "$ROOTS/$pack/$task")"
            gp="$(stage_solution "$ROOTS/$pack/$task" "$gp" "$RD/stage-$pack-$task-good")"
            run_control "$pack" "$task" "good" "rc=0" "$gp"
            bp="$(bad_path "$ROOTS/$pack/$task")"
            if [ "$bp" = "-" ]; then
                mkdir -p "$RD/empty-$pack-$task"; bp="$RD/empty-$pack-$task"
            fi
            bp="$(stage_solution "$ROOTS/$pack/$task" "$bp" "$RD/stage-$pack-$task-bad")"
            run_control "$pack" "$task" "neg" "rc!=0" "$bp"
            cnt=$((cnt+1))
        done <<< "$take"
        [ "$cnt" -lt "$n" ] && echo "           ($pack:抽 $cnt / $n 題)"
    done
}

# ---- 本層自己的對照測試 --------------------------------------------------------
selftest_proven() {
    local tmp rc1=0 rc2=0
    echo "== proven selftest:正控(demo 抽樣應綠)+ 負控(good.sv 換成 bad.sv 必紅)=="
    PROVEN_PACKS=demo bash "$0" --only controls > "$RD/selftest-pos.out" 2>&1 || rc1=$?
    tmp="$(mktemp -d "${TMPDIR:-/tmp}/proven-neg.XXXXXX")"; mkdir -p "$tmp/demo"
    cp -R "$ROOTS/demo/cocotb2-demo" "$tmp/demo/"
    cp "$tmp/demo/cocotb2-demo/selftest/bad.sv" "$tmp/demo/cocotb2-demo/selftest/good.sv"
    PROVEN_PACKS=demo PROVEN_ROOTS="$tmp" bash "$0" --only controls > "$RD/selftest-neg.out" 2>&1 || rc2=$?
    rm -rf "$tmp"
    local pass=0 n=2
    if [ "$rc1" -eq 0 ]; then echo "PASS: 正控 — demo good → PASS、負控 → FAIL,本層 rc 0"; pass=$((pass+1))
    else echo "FAIL: 正控應綠(rc=$rc1;見 $RD/selftest-pos.out)"; fi
    if [ "$rc2" -ne 0 ] && grep -q 'good.*expect=rc=0 got=rc=' "$RD/selftest-neg.out"; then
        echo "PASS: 負控 — good.sv 換成 bad.sv → 本層紅(rc=$rc2)"; pass=$((pass+1))
    else echo "FAIL: 負控應紅且報出 good 期望外(rc=$rc2;見 $RD/selftest-neg.out)"; fi
    echo "proven selftest: $pass / $n"
    [ "$pass" -eq "$n" ]
}

if [ "$SELFTEST" -eq 1 ]; then selftest_proven; exit $?; fi
case "$ONLY" in
    selftests) section_selftests ;;
    controls)  section_controls ;;
    "")        section_selftests; section_controls ;;
    *) echo "proven: --only 只接受 selftests|controls" >&2; exit 2 ;;
esac
echo
echo "== proven summary: $total checks, $((total-bad-skip-notrun)) ok, $bad unexpected, $skip skip, $notrun notrun =="
echo "明細:$OUT(每筆 log 在 $RD/)"
[ "$bad" -eq 0 ]
