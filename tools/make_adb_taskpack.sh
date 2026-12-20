#!/usr/bin/env bash
# make_adb_taskpack.sh —(鐵則 3)ADB(Analog Design Bench)dataset 快取 → 轉錄 committed taskpack。
# 來源快取 vendor/src/adb-fixture/(HF Arcadia-2026/analog-design-bench @ PIN.txt;audit 對
# *-fixture 免 MANIFEST);成品 commit 進 repo;離線端零觸網。
# 轉錄核心 = tools/agentbench/adb_transcribe.py(官方 verifier image 內容鏡像 + 容器路徑
# 改寫;改寫表與原則見該檔表頭;S0 單元自檢恆開)。官方結構閘 check_circuit.py 取自
# base image,置 tools/agentbench/verifiers/adb/(原文,Apache-2.0)。
# 用法:tools/make_adb_taskpack.sh [--check] [--selftest] [--only TASK …]
#   (無參數)= 重生全部 pack(冪等:同快取重跑必 byte-identical;不再產出的題 = 過期 pack,清掉)
#   --check    = 只對照不寫:既有 pack 須與重算結果 byte-identical(含 exec bit;不得有過期 pack)
#   --selftest = 雙向自檢(靜默壞題在產生時現形 — SL2 慣例):每題跑**真 verifier 管線**
#                (ab.py verify):官方 solution 必 PASS(正控)、官方 starter 必不 PASS
#                (負控);負控若 harness-error = verifier 在 starter 上炸,同樣不過。
#                結果 → _builds/adb-gen-selftest/(gitignored)。改了轉錄器 / verifier /
#                快取之後必跑;未自檢的 pack 不可信。
#                另對「動態拒收表」(adb_transcribe.py DYNAMIC_REJECT)的本平台題做新鮮度檢查:
#                表內題產到暫存目錄、跑正控,必須仍 FAIL — PASS = 表過期(工具鏈 / 平台換了)。
#                平台限定題(task.yaml `platforms:`,adb_transcribe.py PLATFORM_ONLY)在本機非
#                支援平台改驗:預設 = SKIP(rc 3)、--allow-platform 強制評分時正控仍 FAIL
#                (PASS = 限定過期,須除名)、負控 FAIL;本機為支援平台時走一般雙向自檢。
#   --only     = 只處理指定題(除錯;--selftest 同步只跑這些;不清過期 pack)
set -e
REPO="$(cd "$(dirname "$0")/.." && pwd)"
CACHE="$REPO/vendor/src/adb-fixture"
OUT="$REPO/tools/agentbench/taskpack/adb"
ADB_DIR="$REPO/tools/agentbench/verifiers/adb"
PY="$REPO/output/stage/bin/python3"
CHECK=0; SELFTEST=0; ONLY=()
while [ $# -gt 0 ]; do
    case "$1" in
        --check) CHECK=1; shift ;;
        --selftest) SELFTEST=1; shift ;;
        --only) shift
                while [ $# -gt 0 ] && [ "${1#--}" = "$1" ]; do ONLY+=("$1"); shift; done ;;
        *) echo "未知參數:$1" >&2; exit 2 ;;
    esac
done
[ -x "$PY" ] || { echo "stage python3 缺(先 tools/build.sh)" >&2; exit 1; }
[ -f "$CACHE/PIN.txt" ] || { echo "快取缺 $CACHE(來源 = HF Arcadia-2026/analog-design-bench;見 docs/todo.md §G)" >&2; exit 1; }
for f in check_circuit.py sky130_pdk_subcircuits.txt SKY130_NETLIST_GUIDE.md; do
    [ -f "$ADB_DIR/$f" ] || { echo "官方 checker 檔缺:$ADB_DIR/$f" >&2; exit 1; }
done

args=(--cache "$CACHE" --out "$OUT" --guide "$ADB_DIR/SKY130_NETLIST_GUIDE.md")
[ "$CHECK" = 1 ] && args+=(--check)
[ ${#ONLY[@]} -gt 0 ] && args+=(--only "${ONLY[@]}")
"$PY" "$REPO/tools/agentbench/adb_transcribe.py" "${args[@]}"
[ "$SELFTEST" = 1 ] || exit 0

# ── 雙向自檢:真 verifier 管線(鐵則 5:輸出寫檔再讀,不對管線取值)────────────────
export PATH="$REPO/output/stage/bin:$PATH"
RES="$REPO/_builds/adb-gen-selftest"
mkdir -p "$RES"
W="$(mktemp -d "${TMPDIR:-/tmp}/adb-gen.XXXXXX")"
trap 'rm -rf "$W"' EXIT
cd "$REPO/tools/agentbench"
good_bad=(); neg_bad=(); harn=(); plat_bad=(); lim_stale=(); n=0; npass=0; nlim=0
for p in "$OUT"/*/; do
    t="$(basename "$p")"
    if [ ${#ONLY[@]} -gt 0 ]; then
        hit=0; for o in "${ONLY[@]}"; do [ "$o" = "$t" ] && hit=1; done
        [ "$hit" = 1 ] || continue
    fi
    n=$((n + 1))
    # 平台限定題(task.yaml platforms: 不含本機):另一套斷言 — 預設 = SKIP(rc 3、不計分);
    # --allow-platform 強制評分時正控必須仍 FAIL(限定仍成立;PASS = 限定過期,須從
    # PLATFORM_ONLY 除名)、負控必 FAIL。本機在 platforms: 內的題走下面的一般雙向自檢。
    lim="$("$PY" -c '
import sys, yaml
w = yaml.safe_load(open(sys.argv[1])).get("platforms")
here = "linux" if sys.platform.startswith("linux") else sys.platform
print("1" if w and here not in w else "0")
' "$p/task.yaml")"
    if [ "$lim" = 1 ]; then
        rc=0
        "$PY" ab.py verify "$p" "$p/selftest/good" --agent gen-good --results "$RES" \
            > "$RES/$t.good.log" 2>&1 || rc=$?
        gf=FAIL
        "$PY" ab.py verify "$p" "$p/selftest/good" --agent gen-good-forced --results "$RES" \
            --allow-platform > "$RES/$t.goodf.log" 2>&1 && gf=PASS
        "$PY" ab.py verify "$p" "$p/public/starter" --agent gen-starter-forced --results "$RES" \
            --allow-platform > "$RES/$t.negf.log" 2>&1 && nvf=PASS || nvf=FAIL
        [ "$rc" = 3 ] || plat_bad+=("$t(預設未 SKIP,rc=$rc)")
        [ "$gf" = FAIL ] || lim_stale+=("$t")
        [ "$nvf" = FAIL ] || neg_bad+=("$t")
        nlim=$((nlim + 1))
        # shellcheck disable=SC2086
        printf '%-58s 平台限定:預設 %s / 強制評分 正控=%s 負控=%s\n' "$t" \
            "$([ "$rc" = 3 ] && echo SKIP || echo "rc=$rc")" "$gf" "$nvf"
        continue
    fi
    "$PY" ab.py verify "$p" "$p/selftest/good" --agent gen-good --results "$RES" \
        > "$RES/$t.good.log" 2>&1 && g=PASS || g=FAIL
    "$PY" ab.py verify "$p" "$p/public/starter" --agent gen-starter --results "$RES" \
        > "$RES/$t.neg.log" 2>&1 && nv=PASS || nv=FAIL
    gcls="$(sed -n '1s/.*wall \([0-9.]*\)s.*/\1/p' "$RES/$t.good.log")"
    ncls="$("$PY" -c "
import json,sys
for l in open(sys.argv[1]):
    if l.startswith('run dir:'):                     # 單行輸出(不接 head:鐵則 5)
        r=json.load(open(l.split(': ',1)[1].strip()+'/result.json'))
        print(r['class'], r['metrics'][0].get('value') if r['metrics'] else '')
        break
" "$RES/$t.neg.log" 2>/dev/null)"
    # shellcheck disable=SC2086
    printf '%-58s good=%-4s(%ss)  starter=%-4s[%s]\n' "$t" "$g" "$gcls" "$nv" "$ncls"
    if [ "$g" = PASS ]; then npass=$((npass + 1)); else good_bad+=("$t"); fi
    [ "$nv" = FAIL ] || neg_bad+=("$t")
    case "$ncls" in harness-error*) harn+=("$t") ;; esac
done

# ── 動態拒收表新鮮度(fail-closed 的另一半):表內題在本平台必須仍不過 ───────────────
# 表內題平時不產出;這裡用 --emit-rejected 產到暫存目錄、跑正控。PASS = 表過期
# (工具鏈 / 平台換了)→ 必須從 DYNAMIC_REJECT 除名,該題才會重新產出。
REJ="$W/rejpack"; mkdir -p "$REJ"
stale=(); fresh=()
while IFS= read -r t; do
    [ -n "$t" ] || continue
    if [ ${#ONLY[@]} -gt 0 ]; then
        hit=0; for o in "${ONLY[@]}"; do [ "$o" = "$t" ] && hit=1; done
        [ "$hit" = 1 ] || continue
    fi
    "$PY" "$REPO/tools/agentbench/adb_transcribe.py" --cache "$CACHE" --out "$REJ" \
        --guide "$ADB_DIR/SKY130_NETLIST_GUIDE.md" --emit-rejected --only "$t" \
        > "$RES/$t.rejgen.log" 2>&1
    if "$PY" ab.py verify "$REJ/$t" "$REJ/$t/selftest/good" --agent gen-rej --results "$RES" \
        > "$RES/$t.rej.log" 2>&1; then
        stale+=("$t"); v="正控竟 PASS"
    else
        fresh+=("$t"); v="正控仍 FAIL(表新鮮)"
    fi
    printf '%-58s 拒收表:%s\n' "$t" "$v"
done < <("$PY" "$REPO/tools/agentbench/adb_transcribe.py" --list-rejected)
[ ${#stale[@]} -eq 0 ] || { echo "  拒收表過期(正控已 PASS → 從 DYNAMIC_REJECT 除名):${stale[*]}"; exit 1; }
[ ${#fresh[@]} -eq 0 ] || echo "拒收表:${#fresh[@]} 題在本平台新鮮(正控仍 FAIL)"
[ ${#lim_stale[@]} -eq 0 ] || { echo "  平台限定過期(強制評分正控竟 PASS → 從 PLATFORM_ONLY 除名):${lim_stale[*]}"; exit 1; }
echo "----------------------------------------"
echo "selftest:${n} 題 — 一般題正控(官方解)PASS ${npass}/$((n - nlim));負控(starter)FAIL $((n - nlim - ${#neg_bad[@]}))/$((n - nlim));平台限定題 ${nlim}(本機非支援:預設 SKIP、強制評分正控仍 FAIL)"
[ ${#good_bad[@]} -eq 0 ] || echo "  正控未過:${good_bad[*]}"
[ ${#neg_bad[@]} -eq 0 ] || echo "  負控竟通過:${neg_bad[*]}"
[ ${#harn[@]} -eq 0 ] || echo "  負控 harness-error(verifier 在 starter 上炸):${harn[*]}"
[ ${#plat_bad[@]} -eq 0 ] || echo "  平台限定題在非支援平台預設未 SKIP:${plat_bad[*]}"
[ ${#good_bad[@]} -eq 0 ] && [ ${#neg_bad[@]} -eq 0 ] && [ ${#harn[@]} -eq 0 ] && [ ${#plat_bad[@]} -eq 0 ]
