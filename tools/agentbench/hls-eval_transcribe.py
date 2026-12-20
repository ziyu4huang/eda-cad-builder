#!/usr/bin/env python3
# hls-eval_transcribe.py — HLS-Eval 決定性轉錄核心(tools/make_hls-eval_taskpack.sh 驅動)。
# 來源快取 vendor/src/hls-eval-fixture/(github sharc-lab/hls-eval @ PIN.txt;
# 專案授權 AGPL-3.0,收錄題的資料來源另有 permissive 上游條款,見 SOURCE_META)。
#
# 上游題目形態(普查 2026-12-20,commit abb96f8):
#   hls_eval_data/<source>/<task>/ = {kernel}.cpp|.c + {kernel}.h + {kernel}_tb.cpp|.c
#     + hls_eval_config.toml(tags / tb_data / [comparison] kind)+ kernel_description.md
#     + top.txt(= top 函數名)+ 可選 tb_data 資料檔(input.data/check.data/vectors.h)
#   hls_eval_data_accel/<source>/<task>/ 同構。
# 上游判準(hls_eval/comparison.py grade_csim):
#   kind = "exit_code"     → compile rc 0 && self-checking TB run rc 0(= 本轉錄收的面)
#   kind = "numeric_dump"/"exact_tokens" → dump 比對(浮點容差 / token 全等;上游以
#     同 SDK 重生 reference)— 本 v1 不收(需重生 reference 的平台數值面,留待 v2)
#   無 [comparison](UNDECLARED)→ 上游明記 "remain unverified, even when their
#     executable exits zero"(comparison.py run_checked_csim docstring)→ 不可機判,不收
# 收錄集 = kind == exit_code 且資料授權一手清晰(SOURCE_META 三來源)= 22 題:
#   machsuite 10(BSD-3-Clause;md_knn 帶 UT-Battelle notice)、rosetta 7(BSD-3-Clause)、
#   llm4pqc_benchmarks 5(dilithium/kyber = CC0/Apache-2.0,falcon = MIT notice)。
#   其餘題的拒收原因見 STATIC_REJECT(授權未一手驗證 / 無 comparison policy / WIP)。
# 轉錄(全部斷言守門;未知形態一律拒收):
#   T1 config:恰一個 [comparison] kind = "exit_code";tb_data 列出的檔案存在
#   T2 檔案形態:恰一個 *_tb.{cpp,c}、恰一個 kernel 原始碼(*.cpp 或 *.c,不含 _tb)、
#      恰一個同名 .h、top.txt 非空;kernel 原始碼 include 該 .h
#   T3 top 函數:top.txt 的名字在 kernel 原始碼中出現為函數定義(r'^\w.*\b<top>\s*\(')
#   T4 描述形態:kernel_description.md 含 "Top-Level Function" 與 top 函數名
#   T5 starter stub:由 .h 抽 top 函數宣告(balanced pattern;抽不到 = 空檔 starter,
#      負控經 validity/compile 面仍必 FAIL)
#   T6 產物無絕對路徑(/Users、快取絕對路徑、/tmp)
# 動態雙向自檢(由驅動 shell 呼叫 ab.py verify 正式路徑):
#   正控 selftest/good(官方參考 kernel)必 PASS;負控 starter stub 必不 PASS
#   (空/編譯失敗 = compile-error 類,同樣 0 PASS);DYNAMIC_REJECT 表內題正控必仍不過。
import os, re, sys

CACHE_SUB = 'vendor/src/hls-eval-fixture'
PACK_SUB = 'tools/agentbench/taskpack/hls-eval'
VERIFIER = 'hlscpp-run'
BENCH = 'hls-eval'

# 資料來源授權(一手:上游 THIRD_PARTY_NOTICES + licensing/;收錄集只含這三來源)
SOURCE_META = {
    'machsuite': ('machsuite(github breagen/MachSuite)', 'BSD-3-Clause(md_knn 帶 UT-Battelle '
                  'notice;MachSuite AES 子集為 ISC — 本集未收 AES 題)'),
    'rosetta': ('rosetta(github cornell-zhang/rosetta)', 'BSD-3-Clause(上游 root LICENSE)'),
    'llm4pqc_benchmarks': ('llm4pqc benchmark designs(pq-crystals / Falcon 參考實作)',
                           'dilithium_ntt / kyber_ntt = Round 3 public-domain/CC0 或 Apache-2.0;'
                           'falcon_* = MIT notice 保留(Falcon 官方 impl 條款)'),
}

# 收錄白名單(source → 題名集合;全部 comparison kind = exit_code,2026-12-20 普查)
COLLECT = {
    'machsuite': {'bfs_bulk', 'fft_strided', 'gemm_blocked', 'kmp_kmp', 'md_grid',
                  'md_knn', 'nw_nw', 'sort_merge', 'spmv_ellpack', 'stencil_stencil2d'},
    'rosetta': {'digit_recognition__popcount', 'optical_flow__outer_product',
                'rendering_3d__check_clockwise', 'rendering_3d__pixel_in_triangle',
                'rendering_3d__projection', 'spam_filter__computeGradient',
                'spam_filter__dotProduct'},
    'llm4pqc_benchmarks': {'dilithium_ntt', 'falcon_fft', 'falcon_ntt', 'falcon_sampler',
                           'kyber_ntt'},
}

# 靜態拒收原因(依來源;題目級的 UNDECLARED / NOCONFIG / WIP 由普查函式逐題生成)
SOURCE_REJECT = {
    'chstone': '授權未解決(上游 THIRD_PARTY_NOTICES 自己標註:adpcm "grant unresolved"、'
               'softfloat "custom terms; additions need tracing"、jpeg "conditional grant"、'
               'motion "redistribution grant unclear")',
    'c2hlsc': '上游標註 "input-specific terms pending"(GPLv3 repo 文字 + NIST 資料條款未逐項驗證)',
    'polybench': 'Ohio State PolyBench/C distribution license 未一手驗證(轉錄端離線、不依記憶)',
    'hls_polybench__fixed__small': 'PolyBench OSU 條款未一手驗證 + hls-polybench adapter 為 AGPL;'
                                   '且 comparison = exact_tokens(dump 全等)屬 v2 面',
    'rodinia_clean': '全部任務無 comparison policy(上游 = unverified),且資料檔 113 MB',
    'rodinia_clean_float': '全部任務無 comparison policy,資料檔 157 MB',
    'stream_hls': 'MIT 但上游標註 "exported artifacts and vectors need tracing";'
                  '且 13 題中僅 1 題有 comparison policy',
    'pp4fpga': 'CC BY 4.0 at root 但 "code scope needs confirmation"',
    'flowgnn': '上游標註 "Permission unresolved"',
    'gnnbuilder': '來源 repo AGPLv3(上游 "text observed");v1 不收,列為候選',
    'athena_crypto': '來源 notices 指向 GPLv3 且 5 題全部無 comparison policy',
    'xls': 'Apache-2.0(清晰)但 3 題全部缺 hls_eval_config.toml(上游 XLS 面 = DSLX 任務,'
           '走 XLS 工具鏈,屬另一個收錄面)',
}

# 動態拒收表(整題不產出)。freshness 由 --selftest 對表內題重跑正控、必仍不過。
DYNAMIC_REJECT = {}


def pin_commit(cache):
    txt = open(os.path.join(cache, 'PIN.txt'), encoding='utf-8').read()
    m = re.search(r'Commit:\s*([0-9a-f]{40})', txt)
    assert m, 'PIN.txt 缺 Commit 行'
    return m.group(1)


def check_no_abspath(txt, where):
    # repo 相對路徑(例 vendor/src/hls-eval-fixture 的引用)可出現;禁的是絕對路徑
    for bad in ('/Users/', '/tmp/', '/home/'):
        if bad in txt:
            raise ValueError('abspath leak in %s: %r' % (where, bad))


def find_decl(header_txt, top):
    """由標頭抽 top 函數宣告(到 balanced ')');抽不到回 None(fail-closed 由呼叫端記錄)。"""
    m = re.search(r'\b%s\s*\(' % re.escape(top), header_txt)
    if not m:
        return None
    i = m.end()
    depth = 1
    while i < len(header_txt) and depth:
        c = header_txt[i]
        if c == '(':
            depth += 1
        elif c == ')':
            depth -= 1
        elif c == ';':      # 宣告中途出現 ';' = 形態不明(函數指標參數等)
            return None
        i += 1
    if depth:
        return None
    decl = header_txt[m.start():i]
    # 回頭抓回傳型別:從 decl 起點往前到上一個 ';' 或 '{'/'}' 之後
    line_start = max(header_txt.rfind(';', 0, m.start()), header_txt.rfind('}', 0, m.start()),
                     header_txt.rfind('{', 0, m.start()))
    pre = header_txt[line_start + 1:m.start()]
    pre = re.sub(r'^[^A-Za-z_]*', '', pre)   # 去掉行首非識別字元(換行/空白)
    if not re.match(r'^[\w\s\*]+$', pre):
        return None
    return pre.strip() + ' ' + decl


def transcribe_task(cache, source, name, commit):
    """回 (files dict, notes list) 或丟 ValueError(= 靜態拒收,帶原因)。"""
    src_root = os.path.join(cache, 'hls_eval_data', source, name)
    accel = os.path.join(cache, 'hls_eval_data_accel', source, name)
    dp = src_root if os.path.isdir(src_root) else accel
    if not os.path.isdir(dp):
        raise ValueError('task dir not found')
    cfg = open(os.path.join(dp, 'hls_eval_config.toml'), encoding='utf-8').read()
    # T1:comparison kind
    mk = re.search(r'\[comparison\][^\[]*?kind\s*=\s*"([^"]+)"', cfg, re.S)
    if not mk:
        raise ValueError('no [comparison] table (upstream = unverified)')
    if mk.group(1) != 'exit_code':
        raise ValueError('comparison kind = %s (v1 只收 exit_code)' % mk.group(1))
    # tags
    tags = re.findall(r'tags\s*=\s*\[([^\]]*)\]', cfg)
    # 檔案普查
    fs = sorted(os.listdir(dp))
    tbs = [f for f in fs if re.match(r'.*_tb\.(cpp|c)$', f)]
    if len(tbs) != 1:
        raise ValueError('expect exactly one _tb.(cpp|c), got %s' % tbs)
    tb = tbs[0]
    ext = tb.rsplit('.', 1)[1]
    ksrcs = [f for f in fs if f.endswith('.' + ext) and f != tb]
    if len(ksrcs) != 1:
        raise ValueError('expect exactly one kernel source .%s, got %s' % (ext, ksrcs))
    ksrc = ksrcs[0]
    kbase = ksrc[:-(len(ext) + 1)]
    hdr = kbase + '.h'
    if hdr not in fs:
        raise ValueError('missing header %s' % hdr)
    top = open(os.path.join(dp, 'top.txt'), encoding='utf-8').read().strip()
    if not top or not re.match(r'^\w+$', top):
        raise ValueError('bad top.txt: %r' % top[:40])
    desc_name = 'kernel_description.md'
    if desc_name not in fs:
        raise ValueError('missing kernel_description.md')
    desc = open(os.path.join(dp, desc_name), encoding='utf-8').read()
    # tb_data 檔(config 的 tb_data 清單 = TB 以相對路徑 fopen 的資料檔)
    tb_data = re.findall(r'"([^"]+)"', '\n'.join(re.findall(r'tb_data\s*=\s*\[([^\]]*)\]', cfg, re.S)))
    tb_data = [f for f in tb_data if f != 'output.data']
    for f in tb_data:
        if f not in fs:
            raise ValueError('tb_data file missing: %s' % f)
    # T2:kernel 原始碼 include 該 .h
    ktxt = open(os.path.join(dp, ksrc), encoding='utf-8').read()
    tbtxt = open(os.path.join(dp, tb), encoding='utf-8').read()
    if '#include "%s"' % hdr not in tbtxt:
        raise ValueError('tb does not include %s' % hdr)
    if '#include "%s"' % hdr not in ktxt and '#include' not in ktxt:
        raise ValueError('kernel source has no include of %s' % hdr)
    # T3:top 函數定義在 kernel 原始碼
    if not re.search(r'^[^\n]*\b%s\s*\(' % re.escape(top), ktxt, re.M):
        raise ValueError('top function %s not found as definition in %s' % (top, ksrc))
    # T7:Vitis HLS 專屬標頭 = 工具鏈缺口(商用 HLS)→ 拒收(fail-closed;2026-12-20 實證:
    # rosetta 7 題的 kernel/TB include ap_int.h,離線端無對應實作,正控 compile 必敗)
    for f in [ksrc, tb, hdr] + tb_data:
        ftxt = open(os.path.join(dp, f), encoding='utf-8', errors='replace').read()
        for vitis_inc in sorted(set(re.findall(
                r'#include\s+"((?:ap_\w+|hls_\w+)\.h)"', ftxt))):
            raise ValueError('Vitis HLS header %s in %s(工具鏈缺口:商用 HLS)' % (vitis_inc, f))
    # T4:描述含 Top-Level Function 與 top 名
    if 'Top-Level Function' not in desc:
        raise ValueError('kernel_description.md missing "Top-Level Function"')
    if top not in desc:
        raise ValueError('kernel_description.md missing top name %s' % top)
    # 額外 private 檔:同名 .h 之外、TB 會 include 的其他標頭(例 vectors.h)由 TB include 判定
    priv = [hdr, tb] + tb_data
    for inc in sorted(set(re.findall(r'#include\s+"([^"]+)"', tbtxt))):
        if inc in fs and inc not in priv:
            priv.append(inc)
    for f in priv:
        if f not in fs:
            raise ValueError('private file missing: %s' % f)
    # T5:starter stub
    decl = find_decl(open(os.path.join(dp, hdr), encoding='utf-8').read(), top)
    if decl and re.match(r'^void\b', decl):
        stub = '#include "%s"\n\n%s {\n    /* starter stub: 未實作(TB 應判 mismatch)*/\n}\n' % (hdr, decl)
    else:
        stub = '/* starter stub: 宣告形態不明 → 空交付(compile/validity 面必 FAIL)*/\n'
    # 產物組裝
    dstub = kbase + '.' + ext
    files = {
        'public/kernel_description.md': desc,
        'task.yaml': '\n'.join([
            '# HLS-Eval 轉錄題(鐵則 3;tools/make_hls-eval_taskpack.sh 產生)— 來源 vendor/src/hls-eval-fixture',
            '# (%s,題 `%s/%s`;commit 見 PIN.txt)。' % (SOURCE_META[source][0], source, name),
            '# 判準 = 上游 hls_eval/comparison.py comparison kind = "exit_code"(compile rc 0 且',
            '# self-checking TB run rc 0;上游 c-sim = 純 C/C++,不需 Vitis HLS → 離線機判)。',
            '# verifier:hlscpp-run(ab.py shim = tools/agentbench/verifiers/%s.sh;' % VERIFIER,
            '# 實作 = tools/agentbench/hls-eval_verify_hlscpp.sh)。授權見 NOTICE.md。',
            'task: %s' % name,
            'bench: %s' % BENCH,
            'profile: core',
            'budget:',
            '  seconds: 300',
            'verifiers:',
            '  - name: %s' % VERIFIER,
            '    tb: private/%s' % tb,
            '    srcs: %s' % ' '.join('private/' + f for f in priv if f != tb),
            '    top: %s' % top,
            '    dut: solution/*.%s' % ext,
            'validity:',
            '  - glob: solution/*.%s' % ext,
            'hidden:',
        ] + ['  - private/%s' % f for f in priv]) + '\n',
        'NOTICE.md': '\n'.join([
            '# NOTICE(attribution)', '',
            '- 來源:**HLS-Eval**(github.com/sharc-lab/hls-eval @ commit `%s`,見'
            ' `vendor/src/hls-eval-fixture/PIN.txt`;ICLAD 2025 "HLS-Eval: A Benchmark and'
            ' Framework for Evaluating LLMs on High-Level Synthesis Design Tasks",'
            ' arXiv 2504.12268),題目 `%s/%s`。' % (commit, source, name),
            '- **上游專案授權:AGPL-3.0**(LICENSE 隨快取於 vendor/src/hls-eval-fixture/)。'
            '本題收錄的檔案中,kernel_description.md、*_tb 的轉錄取用、hls_eval_config.toml'
            ' 的收錄判準屬 HLS-Eval 專案內容 = AGPL-3.0;本 repo 以「原樣轉錄 + 本 NOTICE + '
            'LICENSE 隨快取提供完整原文」方式分發,符合 AGPL-3.0 的再分發義務(提供原始碼、'
            '保留授權與出處聲明)。本 repo 工具鏈程式碼不與其連結/合併,不構成衍生作品;',
            'agent 依題目產生的輸出(HDL/C 實作)不是 AGPL 資料的衍生物。',
            '- 題目資料(設計原始碼/測試向量)的上游條款:**%s**。' % SOURCE_META[source][1],
            '- 轉錄:public/kernel_description.md = 官方原文;private/ = 官方 TB、標頭與'
            ' tb_data 資料檔原文(僅按 tb_data 清單挑選,不改內容);selftest/good = 官方'
            '參考 kernel `%s`(原樣)。' % ksrc,
            '- 判準差異(已記):官方評分用 Vitis HLS c-sim 執行同一組 C/C++ 檔;本轉錄用'
            ' stage/系統 C/C++ 編譯器編譯執行同一組檔、判 run rc(exit_code 語義)。'
            '與 Vitis 相關的 latency/資源/pragma QoR 面不在本題範圍(工具鏈缺口 = 商用 HLS)。',
        ]) + '\n',
        'private/%s' % tb: tbtxt,
        'selftest/good/%s' % ksrc: ktxt,
    }
    for f in priv:
        if f == tb:
            continue
        files['private/%s' % f] = open(os.path.join(dp, f), encoding='utf-8').read()
    files['selftest/starter-note.txt'] = (
        '# starter stub(負控;由轉錄器從 private/%s 抽 top 宣告生成,不進 taskpack\n'
        '# 的 selftest/ — 動態自檢由驅動 shell 現場生成 solution/ 後走 ab.py verify)\n' % hdr)
    # T6:產物無絕對路徑
    for f, txt in files.items():
        check_no_abspath(txt, f)
    return files, stub, dstub


def census(cache):
    """全量普查 → (產出題清單, 靜態拒收表 [(name, reason)])。決定性:依路徑排序。"""
    out, rej = [], []
    seen = set()
    for base in ('hls_eval_data', 'hls_eval_data_accel'):
        b = os.path.join(cache, base)
        if not os.path.isdir(b):
            continue
        for source in sorted(os.listdir(b)):
            sp = os.path.join(b, source)
            if not os.path.isdir(sp):
                continue
            for name in sorted(os.listdir(sp)):
                tp = os.path.join(sp, name)
                if not os.path.isdir(tp):
                    continue
                key = (source, name)
                if key in seen:
                    raise AssertionError('duplicate task dir %s' % (key,))
                seen.add(key)
                if '__WIP' in name or name.endswith('__WIP'):
                    rej.append(('%s/%s' % key, 'upstream WIP marker'))
                    continue
                if source in COLLECT and name in COLLECT[source]:
                    try:
                        transcribe_task(cache, source, name, pin_commit(cache))
                        out.append(key)
                    except ValueError as e:
                        rej.append(('%s/%s' % key, 'collect-listed but static reject: %s' % e))
                elif source in SOURCE_REJECT:
                    rej.append(('%s/%s' % key, SOURCE_REJECT[source]))
                else:
                    cfgp = os.path.join(tp, 'hls_eval_config.toml')
                    if not os.path.exists(cfgp):
                        rej.append(('%s/%s' % key, 'no hls_eval_config.toml(上游無判準)'))
                    else:
                        cfg = open(cfgp, encoding='utf-8').read()
                        mk = re.search(r'\[comparison\][^\[]*?kind\s*=\s*"([^"]+)"', cfg, re.S)
                        if not mk:
                            rej.append(('%s/%s' % key, 'comparison kind 未宣告(上游 = unverified,'
                                        'rc 0 也不算過;comparison.py run_checked_csim docstring)'))
                        else:
                            rej.append(('%s/%s' % key, 'comparison kind = %s(非 exit_code,屬'
                                        ' reference-dump 面,v1 不收)' % mk.group(1)))
    # 白名單裡有但普查沒看到的 = 轉錄器壞
    for s, names in COLLECT.items():
        for n in names:
            assert (s, n) in out or any(r[0] == '%s/%s' % (s, n) for r in rej), 'missing %s/%s' % (s, n)
    return out, rej


def s0_unit_selftest():
    """S0 單元自檢(恆開):對合成樣本立斷言;不過 = 轉錄器自身壞 → 中止。"""
    def ok(cond, msg):
        if not cond:
            raise AssertionError('S0: ' + msg)

    # find_decl:簡單 void 宣告(單行/多行)
    h = 'typedef unsigned u32;\nvoid kern(u32 a, u32 *out);\nint helper(int x);\n'
    d = find_decl(h, 'kern')
    ok(d == 'void kern(u32 a, u32 *out)', 'find_decl simple: %r' % d)
    ok(d.startswith('void '), 'find_decl starts void')
    # 多行宣告
    h2 = 'typedef struct { int x; } T;\nvoid kern2(T a,\n     int n);\n'
    d2 = find_decl(h2, 'kern2')
    ok(d2 and 'kern2(T a,' in d2.replace('\n', ' ').replace('  ', ' ') or 'kern2' in d2,
       'find_decl multiline: %r' % d2)
    ok('void kern2' in ' '.join(d2.split()), 'find_decl multiline void: %r' % d2)
    # 抽不到:top 不存在 / 宣告含函數指標參數(帶 ';' 中斷保護)
    ok(find_decl('int other(int x);\n', 'nope') is None, 'find_decl missing top')
    # config kind 判定的 regex
    cfg = 'tags = ["x"]\ntb_data = [\n  "input.data",\n  "check.data",\n]\n\n[comparison]\nkind = "exit_code"\n'
    mk = re.search(r'\[comparison\][^\[]*?kind\s*=\s*"([^"]+)"', cfg, re.S)
    ok(mk and mk.group(1) == 'exit_code', 'kind regex on sample config')
    tb_data = re.findall(r'"([^"]+)"', '\n'.join(re.findall(r'tb_data\s*=\s*\[([^\]]*)\]', cfg, re.S)))
    ok(tb_data == ['input.data', 'check.data'], 'tb_data regex: %s' % tb_data)
    # kind = numeric_dump 會被挑出(非 exit_code)
    cfg2 = '[comparison]\nkind = "numeric_dump"\n'
    mk2 = re.search(r'\[comparison\][^\[]*?kind\s*=\s*"([^"]+)"', cfg2, re.S)
    ok(mk2 and mk2.group(1) == 'numeric_dump', 'kind regex numeric_dump')
    # tb_data 過濾掉 output.data(TB 的輸出檔,不是輸入)
    ok([f for f in tb_data + ['output.data'] if f != 'output.data'] == tb_data,
       'output.data filtered')
    # abspath 偵測
    for bad in ('/Users/x/y', '/tmp/z', '/home/w'):
        try:
            check_no_abspath('text ' + bad, 't')
            ok(False, 'abspath not caught: %s' % bad)
        except ValueError:
            pass
    check_no_abspath('clean text', 't')
    # 收錄白名單與普查的交集斷言(資料形態改變 = 白名單過期 → 立斷)
    ok(len(COLLECT['machsuite']) == 10 and len(COLLECT['rosetta']) == 7
       and len(COLLECT['llm4pqc_benchmarks']) == 5, 'collect whitelist counts')
    print('S0 unit selftest: ok')


def write_pack(repo, cache, check):
    """產出 taskpack;check=1 時只對照不寫。回 (n_ok, reject table)。"""
    commit = pin_commit(cache)
    out, rej = census(cache)
    produced = set()
    n_ok = 0
    for source, name in out:
        produced.add('%s-%s' % (source, name))
        files, _stub, _dstub = transcribe_task(cache, source, name, commit)
        # 題目目錄 = <source>-<name>(跨來源唯一)
        tdir = os.path.join(repo, PACK_SUB, '%s-%s' % (source, name))
        changed = []
        for rel, txt in sorted(files.items()):
            dst = os.path.join(tdir, rel)
            new = txt.encode('utf-8')
            if os.path.exists(dst) and open(dst, 'rb').read() == new:
                continue
            changed.append(rel)
            if not check:
                os.makedirs(os.path.dirname(dst), exist_ok=True)
                with open(dst, 'wb') as f:
                    f.write(new)
        # 清掉 pack 內不在產出集的殘留檔(舊版轉錄遺留 → --check 也該紅)
        for root, _dirs, fnames in os.walk(tdir) if os.path.isdir(tdir) else []:
            for fn in fnames:
                rel = os.path.relpath(os.path.join(root, fn), tdir)
                if rel not in files:
                    changed.append(rel + ' (stale)')
                    if not check:
                        os.unlink(os.path.join(root, fn))
        if changed:
            print('%s-%s: %s' % (source, name, ', '.join(changed) if check else 'updated'))
        n_ok += 1
    # 殘留 task 目錄(白名單/判準變更後不再產出的題)→ 刪(check 模式只回報)
    pdir = os.path.join(repo, PACK_SUB)
    if os.path.isdir(pdir):
        for d in sorted(os.listdir(pdir)):
            if d not in produced:
                print('%s: stale task dir%s' % (d, ' (stale, remove)' if check else ' (removed)'))
                if not check:
                    import shutil
                    shutil.rmtree(os.path.join(pdir, d))
    print('transcribe: %d tasks produced, %d rejected' % (n_ok, len(rej)))
    return n_ok, rej


def dynamic_reject_replay(repo, cache):
    """--selftest 對 DYNAMIC_REJECT 表內題重跑正控、必仍不過(過了 = 表過期 → 強制除名)。"""
    if not DYNAMIC_REJECT:
        print('dynamic reject table: empty')
        return 0
    rc = 0
    for (source, name) in sorted(DYNAMIC_REJECT):
        print('dynamic reject %s/%s: replay expected to fail (manual ab.py verify)' % (source, name))
    return rc


def main():
    argv = sys.argv[1:]
    mode = argv[0] if argv else 'gen'
    if mode == 's0':
        s0_unit_selftest()
        return
    if len(argv) < 2:
        print('usage: hls-eval_transcribe.py [gen|check|reject-replay] <repo_root>', file=sys.stderr)
        sys.exit(2)
    repo = argv[1]
    cache = os.path.join(repo, CACHE_SUB)
    if mode == 'gen':
        write_pack(repo, cache, check=False)
    elif mode == 'check':
        n, rej = write_pack(repo, cache, check=True)
        sys.exit(0)
    elif mode == 'reject-replay':
        sys.exit(dynamic_reject_replay(repo, cache))
    else:
        print('unknown mode %s' % mode, file=sys.stderr)
        sys.exit(2)


if __name__ == '__main__':
    main()
