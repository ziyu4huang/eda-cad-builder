#!/usr/bin/env bash
# make_verilogeval_taskpack.sh —(鐵則 3)VerilogEval 快取 → 轉錄 committed taskpack。
# 來源快取 vendor/src/verilogeval-fixture/(github NVlabs/verilog-eval @ PIN.txt;MIT;
# audit 對 *-fixture 免 MANIFEST);成品 commit 進 repo,離線端零觸網。
# 兩個資料集:dataset_spec-to-rtl(spec-*;規格生 RTL)、dataset_code-complete-iccad2023
# (cc-*;含 ifc 介面的補全題)。每題判準 = 官方 scripts/sv-iv-analyze:編譯乾淨 +
# "Mismatches: 0 in N samples"(self-checking TB 例化 RefModule(參考解)與
# TopModule(agent 解)逐樣本比對;iverilog 機判)。轉錄細節與 S0 斷言見
# tools/agentbench/verilogeval_transcribe.py 表頭。
# 用法:tools/make_verilogeval_taskpack.sh [--check] [--selftest] [--unit]
#   --check     = 只對照不寫(既有 pack 須 byte-identical)
#   --unit      = 只跑 S0 單元自檢(恆開斷言)
#   --selftest  = 真 verifier 管線雙向自檢:官方參考解(RefModule→TopModule)必 PASS、
#                 undriven stub 必不 PASS 且全量掃描 0 PASS、DYNAMIC_REJECT 表內題正控
#                 必仍不過(結果 → _builds/verilogeval-gen-selftest/)
# 決定性:題目依路徑排序;同快取重跑必 byte-identical。
set -e
REPO="$(cd "$(dirname "$0")/.." && pwd)"
CACHE="$REPO/vendor/src/verilogeval-fixture"
OUT="$REPO/tools/agentbench/taskpack/verilogeval"
CORE="$REPO/tools/agentbench/verilogeval_transcribe.py"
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
IV="$REPO/output/stage/bin/iverilog"
VVP="$REPO/output/stage/bin/vvp"
[ -x "$PY" ] && [ -x "$IV" ] && [ -x "$VVP" ] || { echo "stage 工具缺(先 tools/build.sh)" >&2; exit 1; }
[ -f "$CACHE/PIN.txt" ] || { echo "快取缺 $CACHE(來源 = github NVlabs/verilog-eval)" >&2; exit 1; }
[ -f "$CORE" ] || { echo "缺轉錄核心 $CORE" >&2; exit 1; }

# S0 單元自檢(恆開):不過 = 轉錄器自身壞 → 中止
"$PY" "$CORE" s0
[ "$UNIT" = 1 ] && exit 0

mode=gen; [ "$CHECK" = 1 ] && mode=check
"$PY" "$CORE" "$mode" "$REPO"
[ "$SELFTEST" = 1 ] || exit 0

# ── 真 verifier 管線雙向自檢(鐵則 5:輸出寫檔再讀)──────────────────────────────
RES="$REPO/_builds/verilogeval-gen-selftest"
rm -rf "$RES"; mkdir -p "$RES"
mkdir -p "$RES/stub"
"$PY" - "$CORE" "$RES/stub" "$REPO" > "$RES/make-stubs.log" 2>&1 <<PYEOF || { cat "$RES/make-stubs.log"; exit 1; }
import importlib.util, os, re, sys
spec = importlib.util.spec_from_file_location('vt', sys.argv[1]); vt = importlib.util.module_from_spec(spec)
spec.loader.exec_module(vt)
out = sys.argv[2]
cache_rel = vt.CACHE_SUB
commit = vt.pin_commit(os.path.join(sys.argv[3], vt.CACHE_SUB))
for tag, ds in vt.DATASETS:
    d = os.path.join(sys.argv[3], cache_rel, ds)
    for stem in vt.dataset_stems(d):
        name = vt.task_name(tag, stem)
        files, reason = vt.make_files(sys.argv[3], ds, tag, stem, commit)
        if files is None:
            print('SKIP %s: %s' % (name, reason)); continue
        good = files['selftest/good/%s.v' % name]
        # undriven stub:去 module TopModule 的 body(埠宣告保留、陳述式全刪)→ 輸出浮接,
        # TB 的 === 比對必 mismatch(退化 TB 會 0 mismatch = 立即現形)
        m = re.search(r'(\bmodule\s+%s\b[^;]*;\s*\n)(.*?)^endmodule' % vt.TOPMOD, good, re.S | re.M)
        assert m, 'stub:抓不到 module TopModule body(%s)' % name
        stub = m.group(1) + 'endmodule\n'
        wd = os.path.join(out, name, 'solution'); os.makedirs(wd, exist_ok=True)
        open(os.path.join(wd, 'stub.v'), 'w').write(stub)
print('stubs done')
PYEOF
STUBROOT="$RES/stub"
cd "$REPO/tools/agentbench"
gb=(); nb=(); n=0
for p in "$OUT"/*/; do
    t="$(basename "$p")"; n=$((n + 1))
    "$PY" ab.py verify "$p" "$p/selftest/good" --agent gen-good --results "$RES" > "$RES/$t.good.log" 2>&1 && g=PASS || g=FAIL
    "$PY" ab.py verify "$p" "$STUBROOT/$t/solution" --agent gen-stub --results "$RES" > "$RES/$t.stub.log" 2>&1 && s=PASS || s=FAIL
    [ "$g" = PASS ] || gb+=("$t"); [ "$s" = FAIL ] || nb+=("$t")
done
# DYNAMIC_REJECT 表新鮮度:表內題重跑正控、必仍不過
"$PY" - "$CORE" "$REPO" "$OUT" > "$RES/reject-rerun.log" 2>&1 <<PYEOF || { cat "$RES/reject-rerun.log"; exit 1; }
import importlib.util, os, re, subprocess, sys, tempfile, shutil
spec = importlib.util.spec_from_file_location('vt', sys.argv[1]); vt = importlib.util.module_from_spec(spec)
spec.loader.exec_module(vt)
repo, out = sys.argv[2], sys.argv[3]
iv = os.path.join(repo, 'output/stage/bin/iverilog'); vvp = os.path.join(repo, 'output/stage/bin/vvp')
commit = vt.pin_commit(os.path.join(repo, vt.CACHE_SUB))
rc = 0
for (tag, stem), why in sorted(vt.DYNAMIC_REJECT.items()):
    d = os.path.join(repo, vt.CACHE_SUB, dict(vt.DATASETS)[tag])
    ref = open(os.path.join(d, stem + '_ref.sv')).read()
    tb = open(os.path.join(d, stem + '_test.sv')).read()
    w = tempfile.mkdtemp(prefix='vevrej')
    open(os.path.join(w, 'ref.sv'), 'w').write(ref)
    open(os.path.join(w, 't.sv'), 'w').write(tb)
    open(os.path.join(w, 'dut.sv'), 'w').write(re.sub(r'\b%s\b' % vt.REFMOD, vt.TOPMOD, ref))
    r = subprocess.run([iv, '-g2012', '-s', 'tb', '-o', os.path.join(w, 'tb.vvp'),
                        os.path.join(w, 'ref.sv'), os.path.join(w, 't.sv'), os.path.join(w, 'dut.sv')],
                       capture_output=True, text=True, cwd=w, timeout=300)
    verdict = 'still-fail' if r.returncode != 0 else 'PASS?!表過期 → 強制除名'
    if r.returncode == 0:
        rc = 1
    print('%s (%s): %s — %s' % (stem, tag, why, verdict))
    shutil.rmtree(w)
sys.exit(rc)
PYEOF
NJ="$(grep -c 'still-fail\|PASS?!' "$RES/reject-rerun.log" || true)"
# 負控必須真的跑進模擬:stub result 的 class 不得是 validity(空交付 = 負控沒驗到鑑別力)
NV="$(grep -l '"class": "validity"' "$RES"/res/verilogeval/*/gen-stub/*/result.json 2>/dev/null | wc -l | tr -d ' ')"
echo "selftest:${n} 題 — 正控(官方參考解)PASS $((n - ${#gb[@]}))/${n};負控(undriven stub)FAIL $((n - ${#nb[@]}))/${n}(class=validity 的負控 = ${NV},應為 0);DYNAMIC_REJECT 表:${NJ} 題重跑必不過(見 reject-rerun.log)"
[ "$NV" = 0 ]
[ ${#gb[@]} -eq 0 ] || echo "  正控未過:${gb[*]}"
[ ${#nb[@]} -eq 0 ] || echo "  負控竟通過:${nb[*]}"
[ ${#gb[@]} -eq 0 ] && [ ${#nb[@]} -eq 0 ]
