#!/usr/bin/env bash
# make_rtllm_taskpack.sh —(鐵則 3)RTLLM dataset 快取 → 轉錄 committed taskpack。
# 來源快取 vendor/src/rtllm-fixture/(github hkust-zhiyao/RTLLM @ PIN.txt;MIT;audit 對
# *-fixture 免 MANIFEST);成品 commit 進 repo,離線端零觸網。
# 來源:RTLLM(ASP-DAC 2024;50 個 Verilog 生成題,四類 Arithmetic / Control / Memory /
# Miscellaneous),每題 = design_description.txt(題目)+ testbench.v(self-checking,
# 成功印 "Your Design Passed")+ verified_*.v(公開參考解)。官方 runner 用 vcs
# (`-timescale=1ns/1ns`,輸出含 Pass/pass 即過)— 本轉錄 = sim-iverilog verifier 機判,
# 前導檔 private/ts.v 等義官方的 -timescale。
# 用法:tools/make_rtllm_taskpack.sh [--check] [--selftest]
#   --check    = 只對照不寫(既有 pack 須 byte-identical)
#   --selftest = 真 verifier 管線雙向自檢:官方參考解必 PASS、stub 必不 PASS(結果 →
#                _builds/rtllm-gen-selftest/)
# 決定性:題目依路徑排序;同快取重跑必 byte-identical。
# 產生時自檢(不過 = 該題拒收並計入統計,不中止):
#   V1 模組名一致:描述的 Module name 必須是 TB 實際例化的設計模組(官方 makefile 的
#      TEST_DESIGN 僅供參照 — 有 3 題打錯字,但描述與 TB 一致 = 題目可解 → 收,記差異)
#   V2 參考解可作正控:參考解定義的頂層模組名須為描述名或 verified_<描述名>(後者僅把
#      頂層模組名正規化為描述名);其他 = ref_module_mismatch
#   V3 正控:TB + 前導檔 + 參考解以 iverilog 編譯、vvp 執行,輸出須含成功字面
#   V4 TB 含成功字面 "Your Design Passed"(expect 行依據)
#   V5 TB 修正面(通則 + 逐題表,見 TB_FIXES / REF_TOP_RENAME):
#      - 通則:TB 的 $readmemh("<資料檔>", <mem>) — 官方 runner 在題目目錄內跑、相對路徑
#        讀得到的資料檔,本 verifier 沙箱沒有 → 由轉錄器把資料逐項內聯成 mem[i]='h… 賦值
#        (語義等價;資料檔缺檔 / 非純 hex token / 有未覆蓋形態 = fail-closed 拒收)。
#      - 逐題:模擬器語義差(同時間步 race、SV 保留字)記在 TB_FIXES;參考解頂層模組名
#        打錯字(≠ verified_<描述名>)記在 REF_TOP_RENAME。每項帶理由、可重放。
#   2026-12-20 拒收復原診斷結論(B 類維持拒收、不改行為,證據 = 拒收時的 V3 輸出):
#     radix2_div — 官方參考解真的算錯(TB 判定正確):帶符號向量 quotient 給 -15/-6
#       (expected -10)、123/123 給 {rem=100, quo=0}(expected 1)→ 上游設計缺陷。
#     ring_counter — TB 於 i==9 無條件印 "Your Design Passed"(mismatch 只 $display 不
#       gate)→ 任合編譯的 DUT 都過,verifier 無鑑別力;另 iverilog 對 TB 陣列初始化
#       `{…}` 為內部錯誤(internal error)→ 不修 TB(修了也收不得)。
set -e
REPO="$(cd "$(dirname "$0")/.." && pwd)"
CACHE="$REPO/vendor/src/rtllm-fixture"
OUT="$REPO/tools/agentbench/taskpack/rtllm"
CHECK=0; SELFTEST=0
for a in "$@"; do
    case "$a" in
        --check) CHECK=1 ;;
        --selftest) SELFTEST=1 ;;
        *) echo "未知參數:$a" >&2; exit 2 ;;
    esac
done
PY="$REPO/output/stage/bin/python3"
IV="$REPO/output/stage/bin/iverilog"
VVP="$REPO/output/stage/bin/vvp"
[ -x "$PY" ] && [ -x "$IV" ] && [ -x "$VVP" ] || { echo "stage 工具缺(先 tools/build.sh)" >&2; exit 1; }
[ -f "$CACHE/PIN.txt" ] || { echo "快取缺 $CACHE(來源 = github hkust-zhiyao/RTLLM)" >&2; exit 1; }

W="$(mktemp -d "${TMPDIR:-/tmp}/rtllm-gen.XXXXXX")"
trap 'rm -rf "$W"' EXIT
"$PY" - "$CACHE" "$OUT" "$W" "$CHECK" "$IV" "$VVP" <<'PYEOF'
import os, re, subprocess, sys

cache, out, work, check, iv, vvp = sys.argv[1], sys.argv[2], sys.argv[3], sys.argv[4] == '1', sys.argv[5], sys.argv[6]
# NOTICE 只寫 repo 相對路徑:絕對路徑含本機帳號,且換機器 --check 會全數 mismatch
CACHE_REL = os.path.relpath(cache, os.path.join(out, '..', '..', '..', '..')).replace(os.sep, '/')   # out 上四層 = repo 根
SUCCESS = 'Your Design Passed'
TS = '`timescale 1ns/1ns\n'
KEYWORDS = set('''module if for while always initial case function task else begin end assign wire reg
integer parameter localparam input output inout genvar generate repeat forever wait disable signed
logic bit int return or and not nand nor xor xnor buf'''.split())

# ── V5 逐題修正表(有記錄、可重放;--selftest 對修正後的 TB 跑真 verifier 雙向自檢)──
# 每項 = 題名 → (修正說明 + 理由, 套用函式;套用不中(原文變了)= fail-closed 丟例外拒收)
TB_FIXES = {
    'clkgenerator': (
        'TB 在 #5(= DUT 半週期 PERIOD/2=5 的切換時刻)取樣 clk — 同一時間步的排程 race,'
        'vcs 的排序恰好過、iverilog 恆 DUT 的 blocking toggle 先行 → 20 比全錯。改成先 '
        '#2.5 偏移、之後在每個半週期中點取樣(仍 20 次、每 5ns 一比,語義不變),取樣時刻'
        '不再與 DUT 事件重疊 = 確定性。',
        lambda tb: _replace_once(tb,
            '        repeat (20) begin // Simulate 20 clock cycles\n'
            '            #5; // Time delay between clock cycles\n'
            '            error = (res == clk_tb) ? error :error+1;\n'
            '            res = res + 1;',
            '        #2.5; // sample mid half-period (avoid same-timestep race with DUT toggle)\n'
            '        repeat (20) begin // Simulate 20 clock cycles\n'
            '            error = (res == clk_tb) ? error :error+1;\n'
            '            res = res + 1;\n'
            '            #5; // Time delay between clock cycles')),
    'freq_divbyeven': (
        'TB 把例化名取成 `checker` — SystemVerilog 保留字,iverilog -g2012 直接 syntax '
        'error(vcs 不視為保留字)。改名為 checker_i(僅實例名,語義不變)。',
        lambda tb: _replace_once(tb, ') checker (', ') checker_i (')),
}

# ── V5 參考解頂層模組名打錯字(≠ verified_<描述名>)的例外正規化表 ────────────────
# 收錄判準:TB 實際例化的模組名 = 描述名(✓ V1),參考解僅「頂層模組名拼錯」,
# 電路原文不動、只改頂層模組名;改完走 V3 正控 + stub 負控驗證功能等價。
REF_TOP_RENAME = {
    'adder_pipe_64bit': ('verified_adder_64bit',
        '官方參考解頂層拼成 verified_adder_64bit(TB 例化名 = 描述名 adder_pipe_64bit);'
        '僅把頂層模組名改為描述名。'),
    'multi_pipe_4bit': ('verified_multi_pipe',
        '官方參考解頂層拼成 verified_multi_pipe(少 _4bit);同上,僅改頂層模組名。'),
}

def _replace_once(text, old, new):
    """單次精確替換;找不到 / 多處命中 = 呼叫端 TB 原文與記錄不符 → 例外(fail-closed)。"""
    n = text.count(old)
    if n != 1:
        raise ValueError('TB 修正錨點命中 %d 次(預期 1):%r' % (n, old[:60]))
    return text.replace(old, new)

def _inline_readmemh(tb, dp):
    """通則:$readmemh("<資料檔>", <mem>) → 內聯 mem[i]='h<值> 賦值。
    官方 runner 在題目目錄內跑,相對路徑讀得到資料檔;本 verifier 沙箱沒有 → 轉錄時內聯
    (語義等價:陣列同樣在 initial 流程該點被初始化)。資料檔缺檔 / 有非純 hex token
    (@ 位址、註解等)/ 空檔 = fail-closed 丟 ValueError;未覆蓋的 readmemh 形態同樣拒收。"""
    def sub(m):
        fn, mem = m.group(1), m.group(2)
        p = os.path.join(dp, fn)
        if not os.path.isfile(p):
            raise ValueError('readmemh 資料檔缺:%s' % fn)
        vals = []
        for line in open(p, encoding='utf-8', errors='replace'):
            s = line.strip()
            if not s:
                continue
            if not re.fullmatch(r'[0-9A-Fa-f]+', s):
                raise ValueError('readmemh 資料非純 hex token(%r 於 %s)' % (s[:40], fn))
            vals.append(s)
        if not vals:
            raise ValueError('readmemh 資料檔空:%s' % fn)
        return ' '.join("%s[%d]='h%s;" % (mem, i, v) for i, v in enumerate(vals))
    tb2 = re.sub(r'\$readmemh\(\s*"([^"]+)"\s*,\s*(\w+)\s*\)\s*;', sub, tb)
    if '$readmemh' in tb2:
        raise ValueError('TB 含未覆蓋的 $readmemh 形態(僅支援 ("檔名", 記憶體) 兩參數)')
    return tb2

designs = []
for cat in ('Arithmetic', 'Control', 'Memory', 'Miscellaneous'):
    for dp, dn, fn in sorted(os.walk(os.path.join(cache, cat))):
        if 'design_description.txt' in fn:
            designs.append(dp)
ok, rej, mism = [], [], []
for dp in designs:
    rel = os.path.relpath(dp, cache)
    name = rel.split(os.sep)[-1]
    desc = open(os.path.join(dp, 'design_description.txt'), encoding='utf-8', errors='replace').read()
    m = re.search(r'Module name:\s*\n?\s*(\w+)', desc)
    dname = m.group(1) if m else None
    tb = open(os.path.join(dp, 'testbench.v'), encoding='utf-8', errors='replace').read()
    tbmods = re.findall(r'^\s*module\s+(\w+)', tb, re.M)
    insts = set()
    for im in re.finditer(r'^\s*([A-Za-z_]\w*)\s*(?:#\s*\([^;]*?\)\s*)?([A-Za-z_]\w*)\s*\(', tb, re.M):
        if im.group(1) not in KEYWORDS and im.group(1) not in tbmods:
            insts.add(im.group(1))
    mk = re.search(r'TEST_DESIGN\s*=\s*(\S+)', open(os.path.join(dp, 'makefile'), errors='replace').read())
    reason = None
    if not dname or dname not in insts:
        reason = 'V1 module_name_mismatch(desc=%s inst=%s)' % (dname, sorted(insts))
    elif SUCCESS not in tb:
        reason = 'V4 expect_missing'
    else:
        refs = sorted(f for f in os.listdir(dp) if f.startswith('verified') and f.endswith('.v'))
        good = None
        fix_note = None   # REF_TOP_RENAME 的說明(進 NOTICE)
        for f in refs:
            src = open(os.path.join(dp, f), encoding='utf-8', errors='replace').read()
            mods = re.findall(r'^\s*module\s+(\w+)', src, re.M)
            if dname in mods:
                good = src
            elif 'verified_' + dname in mods:
                good = re.sub(r'\bverified_%s\b' % re.escape(dname), dname, src)   # 頂層模組名正規化
            elif name in REF_TOP_RENAME and REF_TOP_RENAME[name][0] in mods:
                old, fix_note = REF_TOP_RENAME[name]
                good = re.sub(r'\b%s\b' % re.escape(old), dname, src)   # 逐題表:頂層模組名正規化
            if good is not None:
                break
        if good is None:
            reason = 'V2 ref_module_mismatch(%s)' % refs
        else:
            # V5:TB 修正(通則 readmemh 內聯 + 逐題表)→ private/testbench.v 與 V3 共用同一份
            try:
                tb_use = _inline_readmemh(tb, dp)
                if name in TB_FIXES:
                    tb_use = TB_FIXES[name][1](tb_use)
            except ValueError as e:
                reason = 'V5 tb_fix: %s' % e
                tb_use = None
            # V3 正控:iverilog + vvp(修正後 TB + 前導檔 + 正規化參考解);V5 已拒收則跳過
            if tb_use is not None:
                gdir = os.path.join(work, 'good'); os.makedirs(gdir, exist_ok=True)
                for f in os.listdir(gdir):
                    os.unlink(os.path.join(gdir, f))
                open(os.path.join(gdir, 'ts.v'), 'w').write(TS)
                open(os.path.join(gdir, 'tb.v'), 'w').write(tb_use)
                open(os.path.join(gdir, 'dut.v'), 'w').write(good)
                try:
                    r = subprocess.run([iv, '-g2012', '-s', tbmods[0], '-o', os.path.join(gdir, 's.vvp'),
                                        os.path.join(gdir, 'ts.v'), os.path.join(gdir, 'tb.v'),
                                        os.path.join(gdir, 'dut.v')], capture_output=True, text=True, timeout=120)
                    if r.returncode != 0:
                        reason = 'V3 good_compile: ' + (r.stderr.strip().splitlines() or ['?'])[0][:120]
                    else:
                        r = subprocess.run([vvp, os.path.join(gdir, 's.vvp')], capture_output=True,
                                           text=True, timeout=120)
                        if SUCCESS not in r.stdout:
                            reason = 'V3 good_fail: ' + (r.stdout.strip().splitlines() or ['?'])[-1][:120]
                except subprocess.TimeoutExpired:
                    reason = 'V3 good_timeout'
    if reason:
        rej.append((name, reason)); continue
    rm_files = sorted(set(re.findall(r'\$readmemh\(\s*"([^"]+)"', tb)) -
                      set(re.findall(r'\$readmemh\(\s*"([^"]+)"', tb_use)))
    fix_lines = [
        '- 轉錄修正(逐題表見 tools/make_rtllm_taskpack.sh 的 TB_FIXES / REF_TOP_RENAME,'
        '均有理由記錄、可重放):',
    ] if (rm_files or name in TB_FIXES or fix_note) else []
    if rm_files:
        fix_lines.append(
            '  - TB 的 $readmemh 資料檔(%s)已內聯:官方 runner 在題目目錄內跑、相對路徑讀得到;'
            '本 verifier 沙箱無資料檔 → 轉錄時逐項寫成 mem[i] 賦值(語義等價)。' % ', '.join(rm_files))
    if name in TB_FIXES:
        fix_lines.append('  - %s' % TB_FIXES[name][0])
    if fix_note:
        fix_lines.append('  - %s' % fix_note)
    files = {
        'public/design_description.txt': desc,
        'private/testbench.v': tb_use,
        'private/ts.v': TS,
        'selftest/good/%s.v' % name: good,
        'task.yaml': '\n'.join([
            '# RTLLM 轉錄題(鐵則 3;tools/make_rtllm_taskpack.sh 產生)— 來源 %s' % rel.replace(os.sep, '/'),
            '# 授權:MIT(見 NOTICE.md)。評分 = self-checking TB 的 "Your Design Passed"(iverilog 機判;',
            '# 官方 = vcs + 輸出含 Pass/pass)。private/ts.v = 官方 -timescale=1ns/1ns 的等義前導檔。',
            'task: %s' % name,
            'bench: rtllm',
            'profile: core',
            'budget:',
            '  seconds: 120',
            'verifiers:',
            '  - name: sim-iverilog',
            '    tb: private/testbench.v',
            '    srcs: private/ts.v',
            '    top: %s' % tbmods[0],
            '    dut: solution/*.v',
            '    expect: "%s"' % SUCCESS,
            'validity:',
            '  - glob: solution/*.v',
            'hidden:',
            '  - private/testbench.v',
        ]) + '\n',
        'NOTICE.md': '\n'.join([
            '# NOTICE(attribution)', '',
            '- 來源:RTLLM(github.com/hkust-zhiyao/RTLLM @ `%s`,commit 見 PIN.txt;ASP-DAC 2024'
            ' "RTLLM: An Open-Source Benchmark for Design RTL Generation with Large Language Model"),' % CACHE_REL,
            '  題目 `%s`。' % rel.replace(os.sep, '/'),
            '- 授權:**MIT**(LICENSE 隨快取於 vendor/src/rtllm-fixture/)。',
            '- 轉錄:public/design_description.txt = 官方原文;private/testbench.v = 官方原文'
            '(僅含文末逐題修正,若有);selftest/good = 官方'
            ' `verified_*.v` 參考解(公開),僅把頂層模組名正規化為描述的 Module name `%s`。' % dname,
            '- 已記差異:官方 runner = vcs `-timescale=1ns/1ns` + 輸出含 Pass/pass;本轉錄 = iverilog'
            ' + 成功字面 "Your Design Passed",private/ts.v 等義 -timescale(DUT 自帶 timescale 者照舊;'
            ' DUT 無 timescale 時繼承前檔 = 官方預設 1ns/1ns)。%s' % (
                '官方 makefile 的 TEST_DESIGN 拼成 `%s`(與描述 / TB 不符)— 以描述為準。' % mk.group(1).strip()
                if mk and mk.group(1).strip() != dname else ''),
            '- 官方 Pass@k 以多次取樣計;本 harness 一次一筆(逐題 PASS/FAIL)。',
        ] + fix_lines + [
        ]) + '\n',
    }
    ok.append(name)
    base = os.path.join(out, name)
    if check:
        for f, txt in sorted(files.items()):
            p = os.path.join(base, f)
            if not os.path.isfile(p) or open(p, encoding='utf-8').read() != txt:
                print('  MISMATCH %s/%s' % (name, f)); mism.append(name)
    else:
        for f, txt in sorted(files.items()):
            p = os.path.join(base, f)
            os.makedirs(os.path.dirname(p), exist_ok=True)
            with open(p, 'w', encoding='utf-8') as fh:
                fh.write(txt)

if not check and os.path.isdir(out):                    # 不再收的題:過期 pack 一併清掉
    for d in sorted(os.listdir(out)):
        if os.path.isdir(os.path.join(out, d)) and d not in set(ok):
            import shutil
            shutil.rmtree(os.path.join(out, d))
            print('  REMOVE stale pack %s' % d)
print('transcribe: %d ok / %d reject%s' % (len(ok), len(rej), ' / %d mismatch' % len(set(mism)) if check else ''))
for n, r in rej:
    print('  REJECT %s: %s' % (n, r))
sys.exit(1 if mism else 0)
PYEOF
[ "$SELFTEST" = 1 ] || exit 0

# ── 真 verifier 管線雙向自檢(鐵則 5:輸出寫檔再讀)──────────────────────────────
export PATH="$REPO/output/stage/bin:$PATH"
RES="$REPO/_builds/rtllm-gen-selftest"
rm -rf "$RES"; mkdir -p "$RES"
STUB="$RES/stub"; mkdir -p "$STUB"; echo '// stub:非 Verilog 模組,必 compile-error' > "$STUB/stub.v"
cd "$REPO/tools/agentbench"
gb=(); nb=(); n=0
for p in "$OUT"/*/; do
    t="$(basename "$p")"; n=$((n + 1))
    "$PY" ab.py verify "$p" "$p/selftest/good" --agent gen-good --results "$RES" > "$RES/$t.good.log" 2>&1 && g=PASS || g=FAIL
    "$PY" ab.py verify "$p" "$STUB" --agent gen-stub --results "$RES" > "$RES/$t.stub.log" 2>&1 && s=PASS || s=FAIL
    [ "$g" = PASS ] || gb+=("$t"); [ "$s" = FAIL ] || nb+=("$t")
done
echo "selftest:${n} 題 — 正控(官方參考解)PASS $((n - ${#gb[@]}))/${n};負控(stub)FAIL $((n - ${#nb[@]}))/${n}"
[ ${#gb[@]} -eq 0 ] || echo "  正控未過:${gb[*]}"
[ ${#nb[@]} -eq 0 ] || echo "  負控竟通過:${nb[*]}"
[ ${#gb[@]} -eq 0 ] && [ ${#nb[@]} -eq 0 ]
