#!/usr/bin/env bash
# make_veriscope_taskpack.sh —(鐵則 3)VeriScope dataset → 轉錄 committed taskpack。
# 來源快取 vendor/src/veriscope-fixture/(audit 對 *-fixture 免 MANIFEST),
# 離線端零觸網;成品(轉錄 taskpack)commit 進 repo。
# 來源:VeriScope(NeurIPS 2026;Dataverse doi:10.7910/DVN/IZOTLO,
# repo github.com/zwpride/VeriScope)— 568 bundle(L1 170 / L2 148 / L3 130 /
# L4 117 / L5 3),每 bundle 恰三檔:problem.md + config.yaml + testbench.v
# (reference.v 官方抽空;第三方來源原文不在 dataset 裡)。
# 授權:bundle 三檔 = CC BY 4.0(dataset LICENSE.md)。
# 轉錄面 = 官方 weight_functional 的功能面:self-checking TB(568/568 印
# "TEST PASSED")→ sim-iverilog verifier 機判。waveform / synthesis / resource
# 等權重面(LLM 評審、綜合資源統計)不在本轉錄評分 — weight_functional < 1.0
# 的題在 task.yaml 記 comparable note(可對照官方 = partial)。
# 用法:tools/make_veriscope_taskpack.sh [--check]
#       --check = 只跑 V1–V4 自檢與統計,不寫 taskpack(已生成樹的冪等對照用)
# 決定性:bundle 依 tier/dir 名排序逐題轉錄 — 同 cache 重跑必產同 pack。
# 自檢(失敗 = 該題拒收並計入統計,不中止;產生器自身壞才中止):
#   V1 TB top module 萃取:排除 config.module_name 後的候選;恰一個 = 收;
#      多候選時取「例化了 module_name」者,仍不唯一 = tb_top_ambiguous
#   V2 介面自檢 stub 編譯:由 config.yaml ports 產 stub(module_name + 方向 +
#      寬度),iverilog -g2012 -s <top> TB stub 必須過 — 不過 = iface_compile_fail
#      (dataset bug 會在此現形,不進 pack)
#   V3 TB 含 "TEST PASSED" 字面(expect 行依據)= expect_missing
#   V4 config 欄位可解析(module_name / ports / timeouts 整數)= config_parse
set -e
REPO="$(cd "$(dirname "$0")/.." && pwd)"
CACHE="$REPO/vendor/src/veriscope-fixture"
OUT="$REPO/tools/agentbench/taskpack/veriscope"
CHECK_ONLY=0
[ "${1:-}" = "--check" ] && CHECK_ONLY=1

PY="$REPO/output/stage/bin/python3"
IV="$REPO/output/stage/bin/iverilog"
[ -x "$PY" ] || { echo "stage python3 缺(先 tools/build.sh)" >&2; exit 1; }
[ -x "$IV" ] || { echo "stage iverilog 缺(先 tools/build.sh)" >&2; exit 1; }
TARBALL="$CACHE/VeriScope-bundles-v1.0.tar.gz"
[ -f "$TARBALL" ] || { echo "快取缺 $TARBALL(來源 = Dataverse doi:10.7910/DVN/IZOTLO)" >&2; exit 1; }

W="$(mktemp -d "${TMPDIR:-/tmp}/veriscope-gen.XXXXXX")"
trap 'rm -rf "$W"' EXIT
tar xzf "$TARBALL" -C "$W"
BUNDLES="$W/bundles"
[ -d "$BUNDLES" ] || { echo "tarball 無 bundles/" >&2; exit 1; }

# ── 解析面(V3/V4 + top 萃取 V1)→ rows.json + iface.list(7 行/題)──────────
"$PY" - "$BUNDLES" "$W" <<'PYEOF'
import os, re, sys, yaml, json

bundles, w = sys.argv[1], sys.argv[2]
tiers = sorted(d for d in os.listdir(bundles) if os.path.isdir(os.path.join(bundles, d)))
rows = []
for tier in tiers:
    tdir = os.path.join(bundles, tier)
    for d in sorted(os.listdir(tdir)):
        bdir = os.path.join(tdir, d)
        if not os.path.isdir(bdir):
            continue
        row = {'tier': tier, 'dir': d, 'id': tier + d, 'bdir': bdir}
        try:
            cfg = yaml.safe_load(open(os.path.join(bdir, 'config.yaml'), encoding='utf-8'))
            row['module_name'] = str(cfg['module_name'])
            row['ports'] = cfg.get('ports') or {}
            row['tc'] = int(cfg.get('timeout_compile', 10))
            row['ts'] = int(cfg.get('timeout_simulate', 30))
            row['wf'] = float(cfg.get('weight_functional', 1.0))
            row['title'] = str(cfg.get('title', d)).replace('\n', ' ')
        except Exception as e:
            row['reject'] = 'config_parse:' + type(e).__name__
            rows.append(row); continue
        tb = open(os.path.join(bdir, 'testbench.v'), encoding='utf-8', errors='replace').read()
        if 'TEST PASSED' not in tb:
            row['reject'] = 'expect_missing'
            rows.append(row); continue
        mods = re.findall(r'^\s*module\s+([A-Za-z_]\w*)\s*[#(;]', tb, re.M)
        cands = [m for m in mods if m != row['module_name']]
        # body = module 宣告到下一個 module 宣告或檔尾(本 dataset TB 常見緊湊
        # 單行寫法「…end endmodule」— ^endmodule 錨點會抓空,body 邊界不可用)
        # 例化樣式:name inst( … ) 與參數化 name #(.P(V), …) inst( … )(一層巢狀)
        inst_re = re.compile(
            re.escape(row['module_name']) + r'\s*(#\s*\((?:[^()]|\([^()]*\))*\))?'
            r'\s*[A-Za-z_]\w*\s*\(')
        tops = []
        for m in cands:
            body = re.search(r'^\s*module\s+' + re.escape(m) + r'\b.*?(?=^\s*module\s|\Z)',
                             tb, re.M | re.S)
            if body and inst_re.search(body.group(0)):
                tops.append(m)
        if len(tops) == 1:
            row['top'] = tops[0]
        else:
            # 無例化 module_name 的候選 = 退化 TB(不測 DUT,交什麼都過;
            # 2026-12-16 實測 60 題此類 — 例:TB 只等 100ns 就印 TEST PASSED)
            # → 拒收,不靜默;多候選無法定位 = 歧義
            row['reject'] = 'tb_no_dut_inst' if (len(cands) >= 1 and not tops) \
                else 'tb_top_ambiguous:' + ','.join(cands[:4])
            rows.append(row); continue
        rows.append(row)

json.dump(rows, open(os.path.join(w, 'rows.json'), 'w'), ensure_ascii=False)
with open(os.path.join(w, 'iface.list'), 'w') as f:
    for r in rows:
        if r.get('reject') is None:
            f.write('\n'.join([r['bdir'], r['top'], r['module_name'], str(r['tc']),
                               str(r['ts']), repr(r['wf']), r['title']]) + '\n')
ok = [r for r in rows if r.get('reject') is None]
bad = [r for r in rows if r.get('reject')]
print('parse: %d ok / %d reject' % (len(ok), len(bad)))
for r in bad:
    print('  REJECT %s/%s %s' % (r['tier'], r['dir'], r['reject']))
PYEOF

# ── V2 介面 stub 編譯自檢 + 轉錄(bash 面;統計寫檔不對管線 grep)────────────
STATS="$W/stats.txt"; : > "$STATS"
n_ok=0; n_rej=0
while IFS= read -r bdir && IFS= read -r top && IFS= read -r modname \
      && IFS= read -r tc && IFS= read -r ts && IFS= read -r wf && IFS= read -r title; do
    # 由 rows.json 反查 ports 產 stub(python 單題呼叫太慢;ports 由 iface.list
    # 帶不出來 → 這裡讓 python 依 bdir 產 stub)
    "$PY" - "$bdir" "$W/stub.v" > "$W/stubgen.log" 2>&1 <<'PYEOF2' || { echo "stub-gen fail $bdir" >> "$STATS"; sed -n '1,5p' "$W/stubgen.log" >> "$STATS"; continue; }
import os, sys, yaml
bdir, out = sys.argv[1], sys.argv[2]
cfg = yaml.safe_load(open(os.path.join(bdir, 'config.yaml'), encoding='utf-8'))
decls = []
for name, p in (cfg.get('ports') or {}).items():
    if isinstance(p, dict):                 # {direction: input, width: 8}
        d, wd = p['direction'], int(p.get('width', 1))
    else:                                   # "input/8"(dataset 第二種 config 形態)
        d, _, wd_s = str(p).partition('/')
        wd = int(wd_s) if wd_s else 1
    rng = '[%d:0] ' % (wd - 1) if wd > 1 else ''
    decls.append('%s %s%s' % (d, rng, name))
stub = '// veriscope 產生器自檢 stub(介面一致性檢查用;不入 taskpack)\n'
stub += 'module %s(%s);\nendmodule\n' % (cfg['module_name'], ', '.join(decls))
open(out, 'w').write(stub)
PYEOF2
    wb=0
    if "$IV" -g2012 -s "$top" -o "$W/iface.vvp" "$bdir/testbench.v" "$W/stub.v" \
            > "$W/iface.log" 2>&1; then
        n_ok=$((n_ok + 1))
    else
        # 白盒 TB:引用 DUT 內部訊號(uut.ram[i] / uut.CLOCKS_PER_BIT …)→
        # stub 編譯必敗,但對真實 agent 是忠實契約(官方 harness 同樣 TB+reference
        # 一起編)。判準 = 錯誤層級是 hierarchical binding(Unable to bind /
        # not found in);真語法錯 = 拒收。
        if grep -q -e 'Unable to bind' -e 'not found in' -e "Could not find variable" \
                "$W/iface.log"; then
            wb=1
            n_ok=$((n_ok + 1))
        else
            echo "iface_compile_fail $bdir" >> "$STATS"
            sed -n '1,5p' "$W/iface.log" >> "$STATS"
            n_rej=$((n_rej + 1))
            continue
        fi
    fi
    [ "$CHECK_ONLY" = 1 ] && continue
    tier="$(basename "$(dirname "$bdir")")"
    d="$(basename "$bdir")"
    id="${tier}_${d}"   # 例 L3_235_parity
    pdir="$OUT/$id"
    mkdir -p "$pdir/public" "$pdir/private"
    cp "$bdir/problem.md" "$pdir/public/problem.md"
    cp "$bdir/config.yaml" "$pdir/public/config.yaml"
    cp "$bdir/testbench.v" "$pdir/private/testbench.v"
    budget=$(( tc + ts ))
    [ "$budget" -lt 60 ] && budget=60
    budget=$(( budget * 3 ))
    wfnote=""
    [ "$wf" != "1.0" ] && wfnote="# comparable: partial  # 官方 weight_functional=$wf(waveform/綜合面不在本轉錄評分)"
    [ "$wb" = 1 ] && wfnote="$wfnote
# 白盒 TB(引用 DUT 內部訊號)— 介面自檢 stub 不適用(已記差異);agent DUT
# 需提供 TB 引用的內部訊號/參數,與官方 TB+reference 同編契約一致。"
    {
        echo "# VeriScope 轉錄題(鐵則 3;tools/make_veriscope_taskpack.sh 產生)— 來源 $tier/$d"
        echo "# 授權:bundle(problem/config/TB)= CC BY 4.0(見 NOTICE.md);reference.v 官方抽空。"
        echo "# 評分 = self-checking TB 的 \"TEST PASSED\"(iverilog 機判;官方 weight_functional=$wf)。"
        [ -n "$wfnote" ] && echo "$wfnote"
            echo "task: $id"
            echo "bench: veriscope"
            echo "profile: core"
            echo "budget:"
            echo "  seconds: $budget   # (timeout_compile=$tc + timeout_simulate=$ts)×3,下限 60"
            echo "verifiers:"
            echo "  - name: sim-iverilog"
            echo "    tb: private/testbench.v"
            echo "    top: $top"
            echo "    dut: solution/*.v"
            echo "    expect: \"^TEST PASSED\""
            echo "validity:"
            echo "  - glob: solution/*.v"
            echo "hidden:"
            echo "  - private/testbench.v"
        } > "$pdir/task.yaml"
        {
            echo "# NOTICE(attribution)"
            echo ""
            echo "- 來源:VeriScope 公開 dataset(Dataverse doi:10.7910/DVN/IZOTLO;"
            echo "  repo github.com/zwpride/VeriScope;NeurIPS 2026 D&B),bundle \`$tier/$d\`"
            echo "  (problem $title)"
            echo "- 授權:benchmark bundles(problem.md / config.yaml / testbench.v)="
            echo "  **CC BY 4.0**(dataset LICENSE.md;保留歸因即得轉散)。reference.v 官方"
            echo "  抽空(不入任何發布)→ 本 pack 無 held-out 內容;第三方來源原文亦不在"
            echo "  dataset 預設發布內。"
            echo "- 轉錄:鐵則 3,tools/make_veriscope_taskpack.sh 決定性產生。評分面 ="
            echo "  官方 **weight_functional=$wf** 的功能面(self-checking TB → \"TEST PASSED\","
            echo "  sim-iverilog verifier 機判);官方的 waveform 審查 / synthesis / resource"
            echo "  權重面(LLM 評審為主)不在本轉錄評分 — 功能權重 < 1.0 的題,分數可對照"
            echo "  官方 = comparable: partial(見 task.yaml)。"
            echo "- 來源快取:vendor/src/veriscope-fixture/(audit 對 *-fixture 免 MANIFEST)。"
        } > "$pdir/NOTICE.md"
done < "$W/iface.list"

echo "----------------------------------------"
echo "轉錄:OK=$n_ok iface_reject=$n_rej"
if [ -s "$STATS" ]; then
    echo "── 自檢拒收明細($STATS 內容):"
    cat "$STATS"
fi
[ "$CHECK_ONLY" = 1 ] && echo "(--check:未寫 taskpack)"
exit 0
