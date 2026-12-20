#!/usr/bin/env bash
# make_hls-eval_taskpack.sh —(鐵則 3)HLS-Eval 快取 → 轉錄 committed taskpack。
# 來源快取 vendor/src/hls-eval-fixture/(github sharc-lab/hls-eval @ PIN.txt;專案授權
# AGPL-3.0,收錄題的設計資料另有 permissive 上游條款 — 見各題 NOTICE.md;audit 對
# *-fixture 免 MANIFEST);成品 commit 進 repo,離線端零觸網。
# 收錄面:comparison kind = "exit_code" 的 22 題(machsuite 10 / rosetta 7 / llm4pqc 5)。
# 上游判準 = compile rc 0 且 self-checking C/C++ TB run rc 0(上游用 Vitis HLS c-sim 執行
# 同一組檔;c-sim = 純 C/C++ → 本轉錄以 C/C++ 編譯器執行,離線機判,verifier = hlscpp-run,
# 實作 = tools/agentbench/hls-eval_verify_hlscpp.sh;主 session 建
# tools/agentbench/verifiers/hlscpp-run.sh shim 後,ab.py verify 才走正式路徑)。
# 不收面(留痕見 tools/agentbench/hls-eval_transcribe.py 的 SOURCE_REJECT / 普查函式):
#   - 商用 HLS 判準面(latency / 資源 / pragma QoR)= 工具鏈缺口:Vitis HLS
#   - comparison = numeric_dump / exact_tokens(reference-dump 面,v2 候選)
#   - comparison 未宣告(上游明記 unverified)、授權未一手驗證的來源、WIP 題
# 用法:tools/make_hls-eval_taskpack.sh [--check] [--selftest] [--unit]
#   --check     = 只對照不寫(既有 pack 須 byte-identical)
#   --unit      = 只跑 S0 單元自檢(恆開斷言)
#   --selftest  = 真 verifier 管線雙向自檢:官方參考 kernel 必 PASS、starter stub 必不 PASS
#                 (空 stub 全量掃描 0 PASS)、DYNAMIC_REJECT 表內題正控必仍不過
#                 (結果 → _builds/hls-eval-gen-selftest/)
# 決定性:題目依路徑排序;同快取重跑必 byte-identical。
set -e
REPO="$(cd "$(dirname "$0")/.." && pwd)"
CACHE="$REPO/vendor/src/hls-eval-fixture"
OUT="$REPO/tools/agentbench/taskpack/hls-eval"
CORE="$REPO/tools/agentbench/hls-eval_transcribe.py"
SHIM="$REPO/tools/agentbench/verifiers/hlscpp-run.sh"
CHECK=0; SELFTEST=0; UNIT=0
for a in "$@"; do
    case "$a" in
        --check) CHECK=1 ;;
        --selftest) SELFTEST=1 ;;
        --unit) UNIT=1 ;;
        *) echo "未知參數:$a" >&2; exit 2 ;;
    esac
done
PY="$REPO/output/stage/bin/python3"
[ -x "$PY" ] || { echo "stage python 缺(先 tools/build.sh)" >&2; exit 1; }
[ -f "$CACHE/PIN.txt" ] || { echo "快取缺 $CACHE(來源 = github sharc-lab/hls-eval)" >&2; exit 1; }
[ -f "$CORE" ] || { echo "缺轉錄核心 $CORE" >&2; exit 1; }

# S0 單元自檢(恆開):不過 = 轉錄器自身壞 → 中止
"$PY" "$CORE" s0
[ "$UNIT" = 1 ] && exit 0

mode=gen; [ "$CHECK" = 1 ] && mode=check
"$PY" "$CORE" "$mode" "$REPO"
[ "$SELFTEST" = 1 ] || exit 0

# ── 真 verifier 管線雙向自檢(ab.py verify 正式路徑;鐵則 5:輸出寫檔再讀)─────────────
# shim:ab.py 以 tools/agentbench/verifiers/<name>.sh 找 verifier。該 shim 由主 session
# commit(內容見報告/實作檔表頭);自檢期間現場建、結束後刪 — 本腳本不改 verifiers/ 既有檔。
if [ ! -f "$SHIM" ]; then
    mkdir -p "$(dirname "$SHIM")"
    cat > "$SHIM" <<'EOF'
#!/usr/bin/env bash
# hlscpp-run shim(臨時,自檢用;正式版由主 session commit 同內容)— 實作見
# ../hls-eval_verify_hlscpp.sh 表頭。
exec bash "$(dirname "$0")/../hls-eval_verify_hlscpp.sh"
EOF
    SHIM_TMP=1
else
    SHIM_TMP=0
fi
cleanup() { [ "$SHIM_TMP" = 1 ] && rm -f "$SHIM"; return 0; }
trap cleanup EXIT

command -v c++ >/dev/null || { echo "缺 C++ 編譯器(c++)" >&2; exit 1; }
RES="$REPO/_builds/hls-eval-gen-selftest"
rm -rf "$RES"; mkdir -p "$RES"

# 對每題:selftest/good(官方參考 kernel 放 solution/)必 PASS;starter stub 必不 PASS
"$PY" - "$REPO" "$CORE" "$RES" "$PY" > "$RES/plan.log" 2>&1 <<'PYEOF' || { cat "$RES/plan.log"; exit 1; }
import importlib.util, os, subprocess, sys
repo, core, res, py = sys.argv[1:5]
spec = importlib.util.spec_from_file_location('tr', core)
tr = importlib.util.module_from_spec(spec)
spec.loader.exec_module(tr)
cache = os.path.join(repo, tr.CACHE_SUB)
out, rej = tr.census(cache)
for source, name in out:
    tname = '%s-%s' % (source, name)
    files, stub, dstub = tr.transcribe_task(cache, source, name, tr.pin_commit(cache))
    # starter stub 的解目錄(現場生成,不進 pack)
    stub_dir = os.path.join(res, 'stub', tname, 'solution')
    os.makedirs(stub_dir, exist_ok=True)
    open(os.path.join(stub_dir, dstub), 'w').write(stub)
    print(tname)
PYEOF

n=0; gb=0; sb=0
while IFS= read -r t; do
    n=$((n+1))
    p="$OUT/$t"
    if "$PY" "$REPO/tools/agentbench/ab.py" verify "$p" "$p/selftest/good" \
        --agent gen-good --results "$RES" > "$RES/$t.good.log" 2>&1; then
        gb=$((gb+1))
    else
        echo "GOOD-FAIL $t(見 $RES/$t.good.log)"
    fi
    if "$PY" "$REPO/tools/agentbench/ab.py" verify "$p" "$RES/stub/$t/solution" \
        --agent gen-stub --results "$RES" > "$RES/$t.stub.log" 2>&1; then
        echo "STUB-PASS $t(verifier 無鑑別力 → 拒收候選,見 $RES/$t.stub.log)"
    else
        sb=$((sb+1))
    fi
done < "$RES/plan.log"

# 動態拒收表 freshness(表內題正控必仍不過;目前表為空)
"$PY" "$CORE" reject-replay "$REPO" || exit 1

echo "selftest:${n} 題 — 正控(官方參考 kernel)PASS ${gb}/${n};負控(starter stub)FAIL ${sb}/${n}"
[ "$gb" -eq "$n" ] && [ "$sb" -eq "$n" ] || { echo "selftest 未全綠" >&2; exit 1; }
