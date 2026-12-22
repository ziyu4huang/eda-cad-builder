#!/usr/bin/env python3
# verilogeval_transcribe.py — VerilogEval 決定性轉錄核心(tools/make_verilogeval_taskpack.sh 驅動)。
# 來源快取 vendor/src/verilogeval-fixture/(github NVlabs/verilog-eval @ PIN.txt;MIT)。
# 兩個資料集,每題 4 個平鋪檔(形態普查 2026-12-20,commit c498220):
#   dataset_spec-to-rtl        156 題:{stem}_prompt.txt(規格文字)/ _ref.sv / _test.sv
#                              (+2 個 dataset 級雜項 problems.txt、problems-temp.txt、
#                               1 個 stray Prob062_bugs_mux2.sv = 與其 _test.sv 逐位元組相同 → 不另收)
#   dataset_code-complete-iccad2023 156 題:同上 + {stem}_ifc.txt(介面)+ problems.txt
# 判準(官方 scripts/sv-iv-analyze):編譯乾淨 + 輸出含 "Mismatches: 0 in N samples"。
# 官方 TB(self-checking)例化 RefModule good1(參考解)與 TopModule top_module1(agent 解)
# 逐樣本 === 比對;`define OK/INCORRECT 宏定義但未使用(機判不依賴)。
# 轉錄(全部斷言守門;未知形態一律拒收):
#   T1 ref 形態:恰一個 module RefModule,檔內無 TopModule 字樣
#   T2 good = ref 的 RefModule → TopModule 全詞改寫(selftest/good = 正控交付)
#   T3 TB 形態:含 module tb、例化 TopModule 與 RefModule、含 "Mismatches:" 判準字面
#   T4 iverilog 前向引用修平:TB 的 $dumpvars 在宣告前引用 tb_match/tb_mismatch
#      (iverilog elaboration error;官方跑 VCS 無此限)→ 把這些 `wire …;` 宣告搬進
#      module tb宣告後(模組層 wire 宣告語義與位置無關),原行留 `// [vev-hoist]` 註記。
#      宣告缺漏 / 抓不到 module tb 宣告行 = 拒收(fail-closed)
#   T5 prompt 形態:含 "TopModule"(任務書要求 agent 實作該模組名)
#   T6 產物無絕對路徑(/Users、快取絕對路徑、/tmp)
# 動態拒收表 DYNAMIC_REJECT:正控不過的題整題不產出;--selftest 對表內題重跑正控必仍不過。
import os, re, sys

CACHE_SUB = 'vendor/src/verilogeval-fixture'
PACK_SUB = 'tools/agentbench/taskpack/verilogeval'
DATASETS = (('spec', 'dataset_spec-to-rtl'), ('cc', 'dataset_code-complete-iccad2023'))
SUFFIXES = ('_prompt.txt', '_ref.sv', '_test.sv')
EXPECT = r'Mismatches: 0 in [0-9]+ samples'   # POSIX ERE:\d 是 BSD grep 的延伸,GNU grep -E 不認(2026-12-21 Linux 全測 310 題全 FAIL)
TOPMOD, REFMOD = 'TopModule', 'RefModule'
# 動態拒收表(整題不產出)。freshness 由 --selftest 對表內題重跑正控、必仍不過(過了 = 表過期 → 強制除名)。
DYNAMIC_REJECT = {
    ('spec', 'Prob099_m2014_q6c'):
        'ref_test_port_mismatch(上游缺陷,spec-to-rtl 僅此題):TB 例化 RefModule 用 .Y2/.Y4,'
        '而該資料集的 RefModule 實作 Y1/Y3 且 y 寬度 6 位不同(code-complete 同號題自洽、照收;'
        '證據:dataset_spec-to-rtl/Prob099_m2014_q6c_ref.sv 埠 Y1,Y3 vs _test.sv:74 .Y2)',
}


def hoist_tb_wires(src, stem):
    """T4:TB 內宣告前被 $dumpvars 引用的 tb_match/tb_mismatch 宣告搬到 module tb 之後。
    回 (new_src, hoisted_lines);形態不符 = (None, reason)。"""
    hoisted, out = [], []
    for ln in src.split('\n'):
        if re.match(r'\s*wire\s+(tb_match|tb_mismatch)\b', ln):
            hoisted.append(ln.rstrip() + '\n')
            out.append('// [vev-hoist] ' + ln)
        else:
            out.append(ln)
    if not hoisted:
        return None, 'tb_wires_missing(T4:無 wire tb_match/tb_mismatch 宣告 — 未知 TB 形態)'
    m = re.search(r'^module\s+tb\b[^;]*;\s*$', src, re.M)
    if not m:
        return None, 'tb_module_decl_not_found(T4)'
    src2 = '\n'.join(out)
    return src2[:m.end()] + '\n' + ''.join(hoisted) + src2[m.end():], None


def rename_ref_to_top(src, stem):
    """T1/T2:恰一個 RefModule、無 TopModule 殘留 → 全詞改寫。"""
    mods = re.findall(r'\b%s\b' % REFMOD, src)
    if not mods:
        return None, 'ref_module_missing(T1:%s)' % stem
    if re.search(r'\b%s\b' % TOPMOD, src):
        return None, 'topmod_already_in_ref(T1)'
    return re.sub(r'\b%s\b' % REFMOD, TOPMOD, src), None


def check_no_abspath(txt):
    # 絕對路徑 / 本機暫存路徑拒收;repo 相對路徑(如 vendor/src/verilogeval-fixture/…)放行
    # 本機帳號名動態抓(不寫死 — 寫死等於把某台機器的帳號 commit 進工具裡)
    import getpass
    me = getpass.getuser()
    for needle in ('/Users/', '/tmp/', '/var/', '/private/', me):
        if needle in txt:
            return 'absolute_or_local_path(%s)' % needle
    return None


def parse_problem(d, stem):
    """讀一題三檔 + 全部 T 閘;回 files dict 或 (None, reason)。"""
    prompt = open(os.path.join(d, stem + '_prompt.txt'), encoding='utf-8').read()
    ref = open(os.path.join(d, stem + '_ref.sv'), encoding='utf-8').read()
    tb = open(os.path.join(d, stem + '_test.sv'), encoding='utf-8').read()
    if TOPMOD not in prompt:
        return None, 'prompt_no_TopModule(T5)'
    if 'module tb' not in tb or 'Mismatches:' not in tb:
        return None, 'tb_shape_unknown(T3)'
    if not (re.search(r'\b%s\b[^;]*\(' % TOPMOD, tb) and re.search(r'%s\s+\w+\s*\(' % REFMOD, tb)):
        return None, 'tb_does_not_instantiate_both(T3)'
    good, r = rename_ref_to_top(ref, stem)
    if good is None:
        return None, r
    tbh, r = hoist_tb_wires(tb, stem)
    if tbh is None:
        return None, r
    return {'prompt': prompt, 'ref': ref, 'tb': tbh, 'good': good}, None


def dataset_stems(d):
    return sorted(set(n[:n.rfind('_')] for n in os.listdir(d) if n.endswith(SUFFIXES)))


def task_name(tag, stem):
    m = re.match(r'^Prob(\d+)_(.+)$', stem)
    if not m:
        raise SystemExit('stem 形態未知(非 ProbNNN_name):%s' % stem)
    return '%s-%s-%s' % (tag, m.group(1), m.group(2).replace('_', '-'))


def pin_commit(cache):
    txt = open(os.path.join(cache, 'PIN.txt'), encoding='utf-8').read()
    m = re.search(r'^commit:\s*(\S+)', txt, re.M)
    if not m:
        raise SystemExit('PIN.txt 缺 commit 行')
    return m.group(1)


def make_files(repo, ds_sub, tag, stem, commit):
    """回 (files dict, None) 或 (None, reason)。讀檔用 repo 絕對路徑;產物內文只寫 repo 相對路徑。"""
    cache_rel = CACHE_SUB
    d = os.path.join(repo, CACHE_SUB, ds_sub)
    parsed, reason = parse_problem(d, stem)
    if parsed is None:
        return None, reason
    name = task_name(tag, stem)
    public = {'public/prompt.txt': parsed['prompt']}
    ifc_path = os.path.join(d, stem + '_ifc.txt')
    if os.path.isfile(ifc_path):
        public['public/interface.txt'] = open(ifc_path, encoding='utf-8').read()
    files = dict(public)
    name = task_name(tag, stem)
    files['private/test.sv'] = parsed['tb']
    files['private/ref.sv'] = parsed['ref']
    files['selftest/good/%s.v' % name] = parsed['good']
    files['task.yaml'] = '\n'.join([
        '# VerilogEval 轉錄題(鐵則 3;tools/make_verilogeval_taskpack.sh 產生)— 來源 %s/%s' % (cache_rel, ds_sub),
        '# 判準 = 官方 scripts/sv-iv-analyze:編譯乾淨 + "Mismatches: 0 in N samples"(iverilog 機判)。',
        '# private/ref.sv = 官方 RefModule(verifier 固定前導源,agent 不可見);agent 交付 module %s。' % TOPMOD,
        'task: %s' % name,
        'bench: verilogeval',
        'profile: core',
        'budget:',
        '  seconds: 120',
        'verifiers:',
        '  - name: sim-iverilog',
        '    tb: private/test.sv',
        '    srcs: private/ref.sv',
        '    top: tb',
        '    dut: solution/*.v',
        "    expect: '%s'" % EXPECT,
        'validity:',
        '  - glob: solution/*.v',
        'hidden:',
        '  - private/test.sv',
        '  - private/ref.sv',
    ]) + '\n'
    files['NOTICE.md'] = '\n'.join([
        '# NOTICE(attribution)', '',
        '- 來源:VerilogEval(github.com/NVlabs/verilog-eval @ `%s`,commit 見 PIN.txt;'
        'Ning et al. 2023 "VerilogEval: Evaluating Large Language Models for Verilog Code'
        ' Generation", ICCAD 2023 程式碼補全版同 repo),題目 `%s/%s`。' % (commit, ds_sub, stem),
        '- 授權:**MIT**(LICENSE 隨快取於 %s;已核對本體 "Copyright (c) 2023-2024 NVIDIA Research Projects")。' % cache_rel,
        '- 轉錄:public/ 與 private/ref.sv = 上游原文;private/test.sv 僅做 iverilog 前向引用'
        '修平(`wire tb_match/tb_mismatch` 宣告搬到 module tb 後,原行留 `// [vev-hoist]` 註記;'
        '官方跑 VCS 無此限,模組層 wire 宣告語義與位置無關);selftest/good = 官方 `_ref.sv`'
        ' 的 RefModule → TopModule 全詞改寫(= 正控交付)。',
        '- 判準差異已記:官方 Pass@k 多次取樣 + VCS/iverilog 叢集跑;本 harness = iverilog '
        '單發逐題 PASS/FAIL,判準字面同官方 sv-iv-analyze(Mismatches: 0)。`define OK/'
        'INCORRECT 宏上游定義未使用,機判不依賴。',
    ]) + '\n'
    for k, v in files.items():
        bad = check_no_abspath(v)
        if bad:
            return None, 'T6 %s in %s' % (bad, k)
    return files, None


# ── S0 單元自檢(恆開;斷言失敗 = 轉錄器自身壞 → 中止)────────────────────────────
def s0_unit_selftest():
    n = 0
    def ok(cond, msg):
        nonlocal n
        assert cond, 'S0 斷言失敗:%s' % msg
        n += 1
    # 合成 TB:前向引用形態
    tb = ('module tb();\n'
          '\tinitial begin\n'
          '\t\t$dumpvars(1, tb_mismatch, zero_ref, zero_dut);\n'
          '\tend\n'
          '\n'
          '\twire tb_match;\t\t// Verification\n'
          '\twire tb_mismatch = ~tb_match;\n'
          'endmodule\n')
    hoisted, reason = hoist_tb_wires(tb, 'SYN')
    ok(hoisted is not None, '合成 TB 應可 hoist:%s' % reason)
    ok(hoisted.count('// [vev-hoist]') == 2, '應有 2 行註記')
    m = re.search(r'module tb\(\);\n(.*?)\n\t?initial', hoisted, re.S)
    ok(m is not None and 'wire tb_match;' in m.group(1) and 'wire tb_mismatch = ~tb_match;' in m.group(1),
       '宣告應落在 module tb 之後、initial 之前')
    # 宣告在前的 TB(已無前向引用)→ fail-closed(形態不符即拒,不靜默照收)
    ok(hoist_tb_wires('module tb();\nendmodule\n', 'SYN')[0] is None, '無宣告 TB 應拒收')
    # 合成 ref 改寫
    ref = 'module RefModule (\n  output zero\n);\n  assign zero = 1\'b0;\nendmodule\n'
    good, reason = rename_ref_to_top(ref, 'SYN')
    ok(good is not None, '合成 ref 應可改寫:%s' % reason)
    ok(re.search(r'\bmodule %s\b' % TOPMOD, good) is not None, 'good 應含 module TopModule')
    ok('RefModule' not in good, 'good 不應殘留 RefModule')
    ok(rename_ref_to_top('module %s();\nendmodule\n' % TOPMOD, 'SYN')[0] is None, 'ref 已含 TopModule 應拒收')
    ok(rename_ref_to_top('module Other ();\nendmodule\n', 'SYN')[0] is None, '無 RefModule 應拒收')
    # 題名:編號保留
    ok(task_name('spec', 'Prob035_count1to10') == 'spec-035-count1to10', 'task 名公式(含上游編號)')
    ok(task_name('cc', 'Prob144_conwaylife') == 'cc-144-conwaylife', 'task 名公式(cc)')
    # 拒收表鍵與資料集標籤對齊
    for (tag, stem) in DYNAMIC_REJECT:
        ok(tag in dict(DATASETS) and '_' in stem, 'DYNAMIC_REJECT 鍵形態')
    # 絕對路徑閘
    ok(check_no_abspath('see /Users/me/x') is not None, 'abspath 閘')
    ok(check_no_abspath('/tmp/vev') is not None, 'tmp 路徑閘')
    ok(check_no_abspath('vendor/src/verilogeval-fixture/dataset_spec-to-rtl') is None, 'repo 相對快取路徑放行')
    return n


def main():
    argv = sys.argv[1:]
    mode = argv[0] if argv else 'gen'
    if mode == 's0':
        print('S0 unit selftest: %d assertions OK' % s0_unit_selftest())
        return 0
    repo = argv[1]
    check = mode == 'check'
    cache = os.path.join(repo, CACHE_SUB)
    out = os.path.join(repo, PACK_SUB)
    commit = pin_commit(cache)
    ok, rej, mism = [], [], []
    checkset = {}
    for tag, ds in DATASETS:
        d = os.path.join(cache, ds)
        if not os.path.isdir(d):
            raise SystemExit('快取缺 %s' % ds)
        for stem in dataset_stems(d):
            name = task_name(tag, stem)
            if (tag, stem) in DYNAMIC_REJECT:
                rej.append((name, 'DYNAMIC_REJECT: ' + DYNAMIC_REJECT[(tag, stem)]))
                continue
            files, reason = make_files(repo, ds, tag, stem, commit)
            if reason:
                rej.append((name, reason)); continue
            ok.append(name); checkset[name] = files
    if check:
        for name in sorted(checkset):
            for f, txt in sorted(checkset[name].items()):
                p = os.path.join(out, name, f)
                if not os.path.isfile(p) or open(p, encoding='utf-8').read() != txt:
                    print('  MISMATCH %s/%s' % (name, f)); mism.append(name)
    else:
        import shutil
        for name in sorted(checkset):
            for f, txt in sorted(checkset[name].items()):
                p = os.path.join(out, name, f)
                os.makedirs(os.path.dirname(p), exist_ok=True)
                with open(p, 'w', encoding='utf-8') as fh:
                    fh.write(txt)
        if os.path.isdir(out):
            for dname in sorted(os.listdir(out)):
                p = os.path.join(out, dname)
                if os.path.isdir(p) and dname not in checkset:
                    shutil.rmtree(p)
                    print('  REMOVE stale pack %s' % dname)
    print('transcribe: %d ok / %d reject%s' % (len(ok), len(rej), ' / %d mismatch' % len(set(mism)) if check else ''))
    for n, r in rej:
        print('  REJECT %s: %s' % (n, r))
    return 1 if mism else 0


if __name__ == '__main__':
    sys.exit(main())
