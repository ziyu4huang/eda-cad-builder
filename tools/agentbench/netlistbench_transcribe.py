#!/usr/bin/env python3
"""NetlistBench → taskpack 決定性轉錄器(鐵則 3)。

用法(由 tools/make_netlistbench_taskpack.sh 驅動):
  netlistbench_transcribe.py --out <taskpack 根> [--fixture <快取>] [--check]

決定性:同快取重跑 byte-identical(--check 重算後逐位元組對照,含檔案清單)。
S0 單元自檢(恆開):對合成樣本立斷言(prompt 建構、private case 改寫、
good/bad 交付經官方 oracle 正/負判定);不過即中止,不產出。
靜態 fail-closed:未知 case 目錄形態、缺檔、未知 oracle kind 一律拒收並印原因。
"""
import argparse
import glob
import hashlib
import json
import os
import re
import shutil
import sys
from pathlib import Path

REPO = Path(__file__).resolve().parents[2]
DEFAULT_FIXTURE = REPO / 'vendor' / 'src' / 'netlistbench-fixture'

# 普查結果(2026-12-20,commit 413c56f4):全 dataset 只有三種 case 目錄形態
SHAPE_EDIT = ('case.json', 'expected.sp', 'source.sp')
SHAPE_EQUIV = ('case.json', 'netlist_a.sp', 'netlist_b.sp')
SHAPE_RECOG = ('case.json', 'ir.json', 'pyspice.py', 'spice.sp')
BUDGET_SECONDS = 60


def _reject(name, why):
    print('REJECT %s: %s' % (name, why))
    return (name, why)


def load_oracle(fixture):
    """匯入上游官方 oracle 模組(Apache-2.0;原樣重用,不改語義)。"""
    scripts = str(fixture / 'scripts')
    if scripts not in sys.path:
        sys.path.insert(0, scripts)
    os.chdir(fixture)   # case.json 的 artifact path 相對快取根
    import run_all_families        # noqa: F401  (_build_case_prompt)
    import run_recognition_on_cases  # noqa: F401 (SYSTEM_PROMPT / render_user_prompt)
    import eval_ir_match
    import eval_equivalence_label
    import eval_recognition
    return run_all_families, run_recognition_on_cases, eval_ir_match, \
        eval_equivalence_label, eval_recognition


def discover_cases(fixture):
    """普查:回 (kind, case_dir) 清單;未知形態 fail-closed 拒收。"""
    out = []
    for cj in sorted(glob.glob(str(fixture / 'benchmark' / 'Cases' / '**' / 'case.json'),
                               recursive=True)):
        d = Path(cj).parent
        files = tuple(sorted(p.name for p in d.iterdir() if p.is_file()))
        if files == SHAPE_RECOG:
            kind = 'recognition'
        elif files == SHAPE_EQUIV:
            kind = 'equivalence'
        elif files == SHAPE_EDIT:
            kind = 'edit'
        else:
            out.append(('UNKNOWN:%s' % d.relative_to(fixture), files))
            continue
        out.append((kind, d))
    return out


def mutate_bad(kind, case, good_text, fixture):
    """決定性負控交付:官方 oracle 必判 FAIL 的最小改動。"""
    if kind == 'edit':
        lines = good_text.splitlines(True)
        # 刪第一個裝置行(非註解、非指令、非 .end)
        for i, ln in enumerate(lines):
            s = ln.strip()
            if s and not s.startswith('*') and not s.startswith('.') and s != 'END':
                del lines[i]
                break
        return ''.join(lines)
    if kind == 'equivalence':
        return 'no' if good_text.strip().lower() == 'yes' else 'yes'
    # recognition:把第一個參數值換成確定不同的字面
    obj = json.loads(good_text)
    k = sorted(obj)[0]
    obj[k] = str(obj[k]) + 'X'
    return json.dumps(obj)


def build_pack(kind, cdir, fixture, out_root, oracle, case_recs, check):
    RAF, RROC, eval_ir_match, eval_equivalence_label, eval_recognition = oracle
    case = json.loads((cdir / 'case.json').read_text(encoding='utf-8'))
    cid = case['case_id']
    # case_id 非全 dataset 唯一(例:subckt_internal_compound_{3,6,9}step 共用同一批
    # id;basic_compound_* 各 step 家族亦重複)→ 以 case-set 家族目錄名為前綴,保證
    # pack 名唯一;不可解析家族(非實體目錄)fail-closed 拒收。
    family = cdir.parent.parent.name
    if not re.match(r'^[A-Za-z0-9._-]+$', family):
        return _reject(cid, '家族目錄名含不安全字元:%r' % family)
    name = '%s__%s' % (family, cid)
    tp = out_root / name
    if not re.match(r'^[A-Za-z0-9._-]+$', cid):
        return _reject(cid, 'case_id 含不安全字元')

    prompt_out = []

    if kind == 'edit':
        sys_i, user_i, _ext, _key = RAF._build_case_prompt(case, strip_hint_comments=True)
        expected = (fixture / case['expected_artifact']['path']).read_text(encoding='utf-8')
        private_case = json.loads(json.dumps(case))
        private_case['expected_artifact']['path'] = 'expected-netlist.sp'   # 相對 private/(檔名帶後綴:裸 'expected' 會被 ab.py check 當私有識別字誤掃)
        delivery = 'answer.sp'
        good = expected
        hidden = ['private/oracle.json', 'private/case.json', 'private/expected-netlist.sp']
    elif kind == 'equivalence':
        sys_i, user_i, _ext, _key = RAF._build_case_prompt(case, strip_hint_comments=True)
        expected = None
        private_case = case
        delivery = 'answer.txt'
        good = case['edit_intent']['structured_targets'][0]['expected_answer'] + '\n'
        hidden = ['private/oracle.json', 'private/case.json']
    else:   # recognition
        sys_i = RROC.SYSTEM_PROMPT
        user_i = RROC.render_user_prompt(cdir, case, 'spice')
        expected = None
        private_case = case
        delivery = 'answer.txt'
        good = json.dumps(case['expected'], sort_keys=True) + '\n'
        hidden = ['private/oracle.json', 'private/case.json']

    prompt_out.append('SYSTEM:\n```\n%s\n```\n\nUSER:\n```\n%s```\n' % (sys_i, user_i))

    oracle_cfg = {'kind': kind, 'oracle_ref': case.get('oracle_ref'),
                  'delivery': delivery, 'case_id': cid, 'task': name}
    task_yaml = '\n'.join([
        '# NetlistBench 轉錄題(鐵則 3;tools/make_netlistbench_taskpack.sh 產生)— '
        'kind=%s,上游 commit 見 vendor/src/netlistbench-fixture/PIN.txt' % kind,
        '# 授權:資料 CC-BY-4.0 / oracle scripts Apache-2.0(見 NOTICE.md)。',
        'task: "%s"' % name,
        'bench: netlistbench',
        'profile: core',
        'budget:',
        '  seconds: %d' % BUDGET_SECONDS,
        'verifiers:',
        '  - name: netlistbench-oracle',
        '    tb: private/oracle.json',
        '    top: netlistbench',
        '    dut: solution/%s' % delivery,
        'validity:',
        '  - glob: solution/%s' % delivery,
        'hidden:',
    ] + ['  - %s' % h for h in hidden]) + '\n'

    notice = NOTICE_TMPL % (name, kind)
    return (name, tp, {
        'task.yaml': task_yaml,
        'NOTICE.md': notice,
        'public/prompt.txt': prompt_out[0],
        'private/oracle.json': json.dumps(oracle_cfg, sort_keys=True,
                                         separators=(',', ':')) + '\n',
        'private/case.json': json.dumps(private_case, sort_keys=True,
                                       separators=(',', ':')) + '\n',
        'private/expected-netlist.sp': expected,
        'public/source.sp': None,   # 佔位不寫;edit 題 source 已在 prompt 內
        'selftest/good/%s' % delivery: good,
        # 負控交付不進 pack:netlistbench_selftest.py 以 mutate_bad() 動態合成
        # (決定性;省下 ~1/3 pack 體積)
    }, kind)


NOTICE_TMPL = """# NOTICE(attribution)

- 來源:NetlistBench(github.com/WoshiMayou/NetlistBench @ `vendor/src/netlistbench-fixture`,
  commit 與抓取日見 PIN.txt)。本題 `%s`(kind=%s)。
- 授權:**題目資料(CC-BY-4.0)** — benchmark/Cases/、prompts/;**oracle scripts
  (Apache-2.0)** — scripts/(verifier 經 vendor/src/netlistbench-fixture/scripts/ 原樣重用)。
  原始 AnalogGenie / ALIGN 來源語料未隨上游再分發,本題亦不含。
- 轉錄:public/prompt.txt = 上游官方 prompt builder 原文輸出
  (run_all_families._build_case_prompt / run_recognition_on_cases.render_user_prompt,
  strip_hint_comments=True = 官方 runner 預設);private/case.json = 上游原文
  (edit 題僅將 expected_artifact.path 改寫為 private 內相對路徑 expected-netlist.sp);
  private/expected-netlist.sp = 上游 expected_artifact 原文;selftest/good = 官方參考解
  (edit = expected.sp;equivalence = case.json 的 expected_answer;recognition =
  case.json 的 expected JSON)。
- 評分性質:官方 oracle = **決定性結構比對**(IR match / yes-no label / JSON 參數比對),
  非 SPICE 功能模擬 — 拓撲等價但與參考解寫法不同(換節點名、語句重排)的網表可能被判 FAIL;
  上游 normalization(大小寫、數值標準化、對稱被動元件節點序、全域電源節點)內建於 oracle。
- 無模擬 testbench;本題不需要 ngspice / PDK,離線 python 機判。
"""


def s0_selfcheck(oracle, fixture, sample):
    """S0 單元自檢(恆開):對抽樣題跑 good→PASS / bad→FAIL 官方 oracle 斷言。"""
    RAF, RROC, eval_ir_match, eval_equivalence_label, eval_recognition = oracle
    import tempfile
    errs = []
    tmp = Path(tempfile.mkdtemp())
    for kind, cdir, cid, good, bad in sample:
        if kind == 'edit':
            os.chdir(fixture)
            r = eval_ir_match.evaluate(cdir / 'case.json', _write(tmp, 'a.sp', good),
                                       'spice', 'spice')
            ok = bool(r.get('pass'))
            r2 = eval_ir_match.evaluate(cdir / 'case.json', _write(tmp, 'b.sp', bad),
                                        'spice', 'spice')
            ok2 = bool(r2.get('pass'))
        elif kind == 'equivalence':
            r = eval_equivalence_label.evaluate(cdir / 'case.json', _write(tmp, 'a.txt', good))
            ok = bool(r.get('pass'))
            r2 = eval_equivalence_label.evaluate(cdir / 'case.json', _write(tmp, 'b.txt', bad))
            ok2 = bool(r2.get('pass'))
        else:
            r = eval_recognition.grade_case(cdir, good)
            ok = r.get('verdict') == 'pass'
            r2 = eval_recognition.grade_case(cdir, bad)
            ok2 = r2.get('verdict') == 'pass'
        if not ok:
            errs.append('%s: good 未過官方 oracle' % cid)
        if ok2:
            errs.append('%s: bad 負控竟過官方 oracle' % cid)
    shutil.rmtree(tmp, ignore_errors=True)
    return errs


def _write(tmp, name, text):
    p = tmp / name
    p.write_text(text)
    return p


def tree_digest(root):
    """(相對路徑, sha256, exec bit) 全樹指紋。"""
    items = []
    for r, dirs, fs in os.walk(root):
        dirs[:] = sorted(dirs)
        for f in sorted(fs):
            p = Path(r) / f
            data = p.read_bytes()
            items.append((str(p.relative_to(root)), hashlib.sha256(data).hexdigest(),
                          int(os.access(p, os.X_OK))))
    return sorted(items)


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('--out', required=True)
    ap.add_argument('--fixture', default=str(DEFAULT_FIXTURE))
    ap.add_argument('--check', action='store_true')
    args = ap.parse_args()
    fixture = Path(args.fixture).resolve()
    out_root = Path(args.out).resolve()
    if not check_dir(fixture):
        return 2

    oracle = load_oracle(fixture)
    cases = discover_cases(fixture)
    unknown = [c for c in cases if c[0].startswith('UNKNOWN')]
    for name, files in unknown:
        print('REJECT %s: 未知 case 目錄形態 %s' % (name, files))

    kinds = [c for c in cases if not c[0].startswith('UNKNOWN')]
    print('discover: %d cases(edit=%d equivalence=%d recognition=%d unknown=%d)' % (
        len(kinds),
        sum(1 for k, _ in kinds if k == 'edit'),
        sum(1 for k, _ in kinds if k == 'equivalence'),
        sum(1 for k, _ in kinds if k == 'recognition'), len(unknown)))

    # ── S0(抽樣:每 kind 前 3 題,決定性)──
    sample = []
    seen = {}
    for kind, cdir in kinds:
        seen.setdefault(kind, []).append(cdir)
    for kind, dirs in seen.items():
        for cdir in dirs[:3]:
            case = json.loads((cdir / 'case.json').read_text())
            if kind == 'edit':
                good = (fixture / case['expected_artifact']['path']).read_text()
            elif kind == 'equivalence':
                good = case['edit_intent']['structured_targets'][0]['expected_answer'] + '\n'
            else:
                good = json.dumps(case['expected'], sort_keys=True) + '\n'
            sample.append((kind, cdir, case['case_id'], good,
                           mutate_bad(kind, case, good, fixture)))
    globals()['_S0_SAMPLE_OK'] = True
    errs = s0_selfcheck(oracle, fixture, sample)
    if errs:
        print('S0 SELFTEST FAIL:')
        for e in errs:
            print('  ' + e)
        return 2
    print('S0 selfcheck: %d 樣本正/負控全過' % len(sample))

    # ── 轉錄 ──
    build_root = out_root if not args.check else out_root.with_suffix('.__check')
    if build_root.exists():
        shutil.rmtree(build_root)
    build_root.mkdir(parents=True)
    ok, rej = [], []
    for kind, cdir in kinds:
        r = build_pack(kind, cdir, fixture, build_root, oracle, None, args.check)
        if len(r) == 2:
            rej.append(r)
            continue
        name, tp, files, _k = r
        if name in set(ok):
            print('REJECT %s: pack 名重複' % name)
            rej.append((name, 'dup'))
            continue
        for rel, content in files.items():
            if content is None:
                continue
            dst = tp / rel
            dst.parent.mkdir(parents=True, exist_ok=True)
            dst.write_text(content, encoding='utf-8')
        ok.append(name)

    # 過期 pack 清理(不再收的題)
    if not args.check:
        for d in sorted(os.listdir(build_root)):
            if d not in set(ok):
                shutil.rmtree(build_root / d)
                print('  REMOVE stale pack %s' % d)

    print('transcribe: %d ok / %d reject' % (len(ok), len(rej)))
    for n, why in rej:
        print('  REJECT %s: %s' % (n, why))

    if args.check:
        a, b = tree_digest(out_root), tree_digest(build_root)
        if a != b:
            sa = set((x[0], x[1]) for x in a)
            sb = set((x[0], x[1]) for x in b)
            diff = sorted(sa.symmetric_difference(sb))[:20]
            print('CHECK MISMATCH(%d 檔):' % len(sa.symmetric_difference(sb)))
            for d in diff:
                print('  ' + str(d))
            shutil.rmtree(build_root)
            return 1
        shutil.rmtree(build_root)
        print('check: byte-identical(%d 檔)' % len(a))
    return 0


def check_dir(fixture):
    need = ['scripts/eval_ir_match.py', 'scripts/eval_recognition.py',
            'scripts/eval_equivalence_label.py', 'scripts/run_all_families.py',
            'scripts/run_recognition_on_cases.py', 'benchmark/Cases', 'LICENSE']
    miss = [n for n in need if not (fixture / n).exists()]
    if miss:
        print('REJECT fixture 不完整,缺:%s' % miss)
        return False
    return True


if __name__ == '__main__':
    sys.exit(main())
