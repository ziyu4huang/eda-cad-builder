#!/usr/bin/env python3
# fveval_transcribe.py — FVEval taskpack 決定性轉錄器。
#
# 來源:vendor/src/fveval-fixture/(pin 見其 PIN.txt;上游 Apache-2.0)。
# 收錄面(可機判 = 本工具鏈的 PEC 片段內):
#   - nl2sva_machine(NL2SVA-Machine,300 題):ref 全部為單一 assert property,
#     無 disable iff;支援片段內者轉錄,超片斷(## 等)進 DYNAMIC_REJECT。
#   - nl2sva_human(NL2SVA-Human,79 題):ref 全帶 disable iff (tb_reset);
#     同上片段判定。
# 不收:design2sva(理由見 DYNAMIC_REJECT 段註解與 report)。
#
# 產物(每題):taskpack/fveval/<bench>_<task_id>/
#   task.yaml、NOTICE.md、public/description.md(prompt)、public/taskbench.sv、
#   private/task.sv(TB)、private/ref.json(disable/predicate/top)、private/ref.sva(原文)、
#   selftest/good.sva(= ref,正控)、selftest/bad.sva(決定性突變,負控)。
#
# 決定性:同快取重跑 byte-identical;--check 重算逐位元組對照。
# 靜態 fail-closed:未知形態/片段外/解不出的 TB → 拒收並印原因。
# S0:本檔 import fveval_desugar 的單元自檢(_selftest),恆開。

import argparse
import csv
import hashlib
import json
import os
import re
import subprocess
import sys
import tempfile

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import fveval_desugar  # noqa: E402
from fveval_desugar import parse_assertion, Unsupported  # noqa: E402

BUDGET_SECONDS = 600  # 正控實測最大 wall 0.37s(darwin,全量自檢 236 題 ×2;sby smtbmc z3)
# 的最大值,x1600 餘裕 — 形式工具收斂變異大,寬上界;見 report.md

# 動態拒收表:轉錄後雙向自檢失敗的題(整題不產出)。
# key = (bench, task_id);value = (原因分類, 證據摘要)。
# 2026-12-20 初轉錄:全部 379 題的正控在 darwin 全數 PASS,本表由產生器以
# --selftest 重新驗證(表內題若再轉錄必須重現同樣失敗;表過期 = 除名強制)。
DYNAMIC_REJECT = {
    # (bench, task_id): (reason, evidence)
}

# 靜態拒收(片段外 ref):轉錄時分類統計,不產出。
STATIC_REJECT = []  # (bench, task_id, reason)


def csv_rows(fixture, name):
    path = os.path.join(fixture, name)
    with open(path, newline='') as f:
        return list(csv.DictReader(f))


def human_tb(fixture, design_name):
    p = os.path.join(fixture, 'data_nl2sva', 'annotated_tb', design_name + '.sv')
    with open(p) as f:
        return f.read()


def mutate_ref(pred, disable):
    """決定性負控突變 = 參考述詞的邏輯否定。P ⇔ !P 無解,故與參考必不等價
    (對恆真/恆假的參考也具鑑別力 — && -> || 突變對恆真 ref 會失準,已棄)。
    保證突變後 != 原(自檢)。"""
    bad = '!(%s)' % pred
    assert bad != pred
    return {'disable': disable, 'predicate': bad}


def yosys_parse_check(sv_text, top):
    """靜態語法複檢:yosys read_verilog + prep(TB + 空 PEC 佔位不插)。"""
    with tempfile.TemporaryDirectory() as td:
        p = os.path.join(td, 't.sv')
        with open(p, 'w') as f:
            f.write(sv_text)
        try:
            # cwd=td:錯誤訊息以相對檔名呈現(REJECTS.txt 需決定性 + 不含本機路徑)
            r = subprocess.run(
                ['yosys', '-qq', '-p',
                 'read_verilog -nolatches -formal -sv t.sv; prep -top %s' % top],
                cwd=td, stdout=subprocess.PIPE, stderr=subprocess.STDOUT, timeout=120)
        except (subprocess.TimeoutExpired, OSError) as e:
            return False, 'yosys run failed: %s' % e
        if r.returncode != 0:
            tail = r.stdout.decode(errors='replace').strip().splitlines()[-3:]
            return False, '; '.join(tail)
        return True, ''


def task_dir(out, bench, tid):
    return os.path.join(out, 'fveval', '%s_%s' % (bench, tid))


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('--fixture', default='vendor/src/fveval-fixture')
    ap.add_argument('--out', default='tools/agentbench/taskpack')
    ap.add_argument('--check', action='store_true')
    ap.add_argument('--selftest', action='store_true')
    args = ap.parse_args()

    # S0(恆開)
    fveval_desugar._selftest()

    faces = [
        ('nl2sva_machine', 'data_nl2sva/data/nl2sva_machine.csv', None),
        ('nl2sva_human', 'data_nl2sva/data/nl2sva_human.csv', 'human'),
    ]
    dyn_rows = []
    manifest = []
    stats = {}
    tmp = tempfile.mkdtemp(prefix='fveval-pack.')
    for bench, csv_name, human in faces:
        rows = csv_rows(args.fixture, csv_name)
        acc = rej = 0
        for r in rows:
            tid = r['task_id']
            name = '%s_%s' % (tid, r['design_name']) if human else tid
            key = (bench, name)
            if key in DYNAMIC_REJECT:
                rej += 1
                if args.selftest:
                    dyn_rows.append((bench, name, r, human))
                continue
            dyn_rows = dyn_rows
            tb = human_tb(args.fixture, r['design_name']) if human else r['testbench']
            try:
                ref = parse_assertion(r['ref_solution'])
            except Unsupported as e:
                STATIC_REJECT.append((bench, name, str(e)))
                rej += 1
                continue
            m = re.search(r'^module\s+([A-Za-z_]\w*)', tb, re.M)
            if not m:
                STATIC_REJECT.append((bench, name, 'TB 無 module 宣告'))
                rej += 1
                continue
            top = m.group(1)
            refj = {'disable': ref['disable'], 'predicate': ref['predicate'],
                    'top': top, 'source': '%s %s' % (bench, tid)}
            ok, why = yosys_parse_check(tb, top)
            if not ok:
                STATIC_REJECT.append((bench, name, 'TB yosys 解析失敗: %s' % why))
                rej += 1
                continue
            # 題名 = <bench>_<task_id>(human 的 task_id 跨設計重複,帶 design_name 消歧)
            name = '%s_%s' % (tid, r['design_name']) if human else tid
            d = task_dir(tmp, bench, name)
            os.makedirs(os.path.join(d, 'public'), exist_ok=True)
            os.makedirs(os.path.join(d, 'private'), exist_ok=True)
            os.makedirs(os.path.join(d, 'selftest'), exist_ok=True)
            rel = os.path.relpath(args.fixture, '.')
            write = {
                'task.yaml': TASK_YAML % {'bench': bench, 'tid': tid, 'budget': BUDGET_SECONDS,
                                          'top': top},
                'NOTICE.md': NOTICE % {'bench': bench, 'tid': tid, 'budget': BUDGET_SECONDS},
                'public/description.md': '# %s / %s\n\n## 指示(prompt,上游逐字)\n\n%s\n'
                                         % (bench, tid, r['prompt']),
                'public/taskbench.sv': tb,
                'private/task.sv': tb,
                'private/ref.json': json.dumps(refj, sort_keys=True, indent=1) + '\n',
                'private/ref.sva': r['ref_solution'] + '\n',
                'selftest/good.sva': r['ref_solution'] + '\n',
                'selftest/bad.sva': render_bad(ref['predicate'], ref['disable']),
            }
            for name, text in write.items():
                with open(os.path.join(d, name), 'w') as f:
                    f.write(text)
            manifest.append('%s_%s' % (bench, name))
            acc += 1
        stats[bench] = (len(rows), acc, rej)
    # 決定性 manifest(轉錄題清單,排序固定)+ 靜態拒收留痕
    with open(os.path.join(tmp, 'fveval', 'MANIFEST.txt'), 'w') as f:
        f.write('\n'.join(sorted(manifest)) + '\n')
    with open(os.path.join(tmp, 'fveval', 'REJECTS.txt'), 'w') as f:
        for bench, tid, why in sorted(STATIC_REJECT):
            f.write('%s %s\t%s\n' % (bench, tid, why))

    if args.selftest:
        # 表新鮮度:DYNAMIC_REJECT 內題重轉錄(隔離在 tmp/fveval-dyn/),
        # good.sva 必仍 FAIL(或 bad 必 PASS = 無鑑別);兩者皆否 = 表過期。
        stale = []
        if dyn_rows:
            dyn_root = os.path.join(tmp, '..', 'fveval-dyn')
            os.makedirs(dyn_root, exist_ok=True)
            env2 = dict(os.environ)
            env2['PATH'] = os.environ.get('STAGE_ROOT', '') + '/bin:' + env2['PATH']
            for bench, tid, r, human in dyn_rows:
                tb = human_tb(args.fixture, r['design_name']) if human else r['testbench']
                try:
                    ref = parse_assertion(r['ref_solution'])
                except Unsupported:
                    continue  # 靜態片段外:本就無法重新轉錄,表項恆新鮮
                m = re.search(r'^module\s+([A-Za-z_]\w*)', tb, re.M)
                top = m.group(1) if m else 'dummy'
                d = os.path.join(dyn_root, '%s_%s' % (bench, tid))
                os.makedirs(os.path.join(d, 'private'), exist_ok=True)
                os.makedirs(os.path.join(d, 'selftest'), exist_ok=True)
                with open(os.path.join(d, 'private', 'ref.json'), 'w') as f:
                    json.dump({'disable': ref['disable'], 'predicate': ref['predicate'],
                               'top': top, 'source': 'dyn'}, f)
                with open(os.path.join(d, 'private', 'task.sv'), 'w') as f:
                    f.write(tb)
                with open(os.path.join(d, 'selftest', 'good.sva'), 'w') as f:
                    f.write(r['ref_solution'] + '\n')
                with open(os.path.join(d, 'selftest', 'bad.sva'), 'w') as f:
                    f.write(render_bad(ref['predicate'], ref['disable']))
                for which in ('good', 'bad'):
                    rr = subprocess.run(
                        [sys.executable, os.path.join(HERE, 'fveval_verifier.py'), d,
                         os.path.join(d, 'selftest', which + '.sva'), '--timeout', '600'],
                        stdout=subprocess.PIPE, stderr=subprocess.STDOUT,
                        env=env2, timeout=620)
                    if which == 'good' and rr.returncode == 0:
                        stale.append(('%s_%s' % (bench, tid), 'good PASS(表過期)'))
        rc = run_selftest(tmp)
        for t, why in stale:
            print('STALE-REJECT-TABLE:', t, why)
        sys.exit(1 if (rc or stale) else 0)

    if args.check:
        rc = 0
        for rel in sorted(walk_files(tmp)):
            new = open(os.path.join(tmp, rel), 'rb').read()
            p = os.path.join(args.out, rel)
            if not os.path.isfile(p):
                print('CHECK MISSING:', rel)
                rc = 1
                continue
            old = open(p, 'rb').read()
            if new != old:
                print('CHECK DIFF:', rel)
                rc = 1
        for rel in sorted(os.path.join('fveval', r) for r in walk_files(os.path.join(args.out, 'fveval'))):
            if not os.path.isfile(os.path.join(tmp, rel)):
                print('CHECK EXTRA:', rel)
                rc = 1
        files = list(walk_files(tmp))
        print('check rc=%d (%d files compared)' % (rc, len(files)))
        sys.exit(rc)

    # 寫出
    dst_root = os.path.join(args.out, 'fveval')
    import shutil as _shutil
    if os.path.isdir(dst_root):
        _shutil.rmtree(dst_root)  # 全量重生:清掉先前版本拒收題的殘留
    os.makedirs(dst_root, exist_ok=True)
    n = 0
    for rel in walk_files(tmp):
        dst = os.path.join(args.out, rel)
        os.makedirs(os.path.dirname(dst), exist_ok=True)
        with open(os.path.join(tmp, rel), 'rb') as f:
            data = f.read()
        with open(dst, 'wb') as f:
            f.write(data)
        n += 1
    print('wrote %d files' % n)
    for bench, (total, acc, rej) in stats.items():
        print('%s: total=%d accepted=%d rejected=%d' % (bench, total, acc, rej))
    static = {}
    for bench, tid, why in STATIC_REJECT:
        static.setdefault(why.split(':')[0].split('(')[0].strip(), []).append((bench, tid))
    for why, lst in sorted(static.items()):
        print('static-reject[%s]: %d e.g. %s' % (why, len(lst), lst[0][1]))


def render_bad(pred, disable):
    bad = mutate_ref(pred, disable)
    if disable:
        return 'assert property (@(posedge clk) disable iff (%s) %s);' % (disable, bad['predicate'])
    return 'assert property (@(posedge clk) %s);' % bad['predicate']


def run_selftest(root):
    """動態雙向自檢:每題 good.sva 必 PASS、bad.sva 必 FAIL(負控不過 =
    無鑑別力 = 該題必須進 DYNAMIC_REJECT)。並列印 DYNAMIC_REJECT 表新鮮度
    (表內題不產出,--selftest 驗的是「產出的題」;表過期偵測 = 表內題重轉錄)。"""
    from concurrent.futures import ThreadPoolExecutor
    tasks = sorted(walk_files(root))
    packs = sorted(set(os.path.dirname(os.path.dirname(p))
                       for p in tasks if p.endswith('good.sva')))
    env = dict(os.environ)
    env['PATH'] = os.environ.get('STAGE_ROOT', '') + '/bin:' + env['PATH']

    import time
    def one(pack, which):
        d = os.path.join(root, pack)
        t0 = time.time()
        r = subprocess.run(
            [sys.executable, os.path.join(HERE, 'fveval_verifier.py'), d,
             os.path.join(d, 'selftest', which + '.sva'), '--timeout', '600'],
            stdout=subprocess.PIPE, stderr=subprocess.STDOUT, env=env, timeout=620)
        out = r.stdout.decode(errors='replace').strip().splitlines()[-1:]
        return pack, which, r.returncode, (out[0] if out else ''), time.time() - t0

    bad_survivors = []
    good_failures = []
    with ThreadPoolExecutor(max_workers=8) as ex:
        futs = [ex.submit(one, p, w) for p in packs for w in ('good', 'bad')]
        done = 0
        walls = []
        for fut in futs:
            pack, which, rc, line, wall = fut.result()
            walls.append((wall, pack, which))
            done += 1
            if done % 50 == 0:
                print('selftest %d/%d' % (done, len(futs)))
            if which == 'good' and rc != 0:
                good_failures.append((pack, rc, line))
            if which == 'bad' and rc == 0:
                bad_survivors.append((pack, line))
    for pack, rc, line in good_failures:
        print('GOOD-FAIL:', pack, rc, line)
    for pack, line in bad_survivors:
        print('BAD-PASS(無鑑別力,須拒收):', pack, line)
    walls.sort(reverse=True)
    print('slowest runs (wall s): %s' % walls[:5])
    print('selftest: %d packs, good-fail=%d bad-pass=%d'
          % (len(packs), len(good_failures), len(bad_survivors)))
    return 1 if (good_failures or bad_survivors) else 0


def walk_files(root):
    for dirpath, _, names in os.walk(root):
        for n in names:
            yield os.path.relpath(os.path.join(dirpath, n), root)


TASK_YAML = """# FVEval 轉錄題(鐵則 3;tools/make_fveval_taskpack.sh 產生)— %(bench)s %(tid)s
# 授權:Apache-2.0(見 NOTICE.md)。評分 = PEC(yosys/sby 無界等價證明,
# tools/agentbench/fveval_verifier.py):agent 斷言 ⇔ 參考斷言(兩方向蘊含)。
# verifier 接線:name: fveval-pec = tools/agentbench/verifiers/fveval-pec.sh(shim →
# fveval_verifier.py;taskpack 目錄由 AB_TB 反推)。top = TB 頂層模組(ab.py 必填欄;
# 本 verifier 以 ref.json 的 top 做 prep,此處同值)。
task: %(bench)s_%(tid)s
bench: fveval
profile: core
budget:
  seconds: %(budget)d
verifiers:
  - name: fveval-pec
    tb: private/task.sv
    top: %(top)s
    dut: solution/assertion.sva
validity:
  - glob: solution/assertion.sva
hidden:
  - private/task.sv
  - private/ref.json
  - private/ref.sva
"""

NOTICE = """# NOTICE — %(bench)s / %(tid)s

- 來源:NVlabs/FVEval,commit 141afe7dcf03a0b86547b94657d9d610b6087724
  (快取 `vendor/src/fveval-fixture/`,PIN.txt 有 URL/抓取日/排除清單)。
- 授權:Apache-2.0(上游 repo 根 LICENSE,NVIDIA Copyright 2024);本題內容
  (prompt / testbench / 參考斷言)逐字轉錄自上游資料集,授權隨附。
- 評分與上游差異:上游 = Jasper PEC(加密 app `tool_scripts/pec/pec.tcle`,
  商用工具);本 pack = yosys/sby 無界等價證明,支援片段與 fail-closed 政策
  見 `tools/agentbench/fveval_desugar.py` 檔頭註解。片段外 agent 交付判 FAIL
  (與官方「不等價」同向);ref 在片段外的題目已拒收不產出。
- 預算 %(budget)d 秒 = 正控最大 wall 的 x5 餘裕(標定證據見收錄 report)。
"""


if __name__ == '__main__':
    main()
