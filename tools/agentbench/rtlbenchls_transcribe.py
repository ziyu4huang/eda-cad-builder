#!/usr/bin/env python3
"""rtlbenchls_transcribe.py — RTL-BenchLS(hkust-zhiyao)Direct 1.1 / 2.1 / 3.1 → taskpack。

決定性轉錄:同一份 fixture(vendor/src/rtlbenchls-fixture/)+ 同一份選題清單
(tools/agentbench/rtlbenchls_select.json)重跑 = byte-identical。

每題目錄 tools/agentbench/taskpack/rtlbenchls/<case_id>[.easy|.hard]/:
  public/        官方 `materialize.py --view public` 的 agent 視野原文 + DELIVERY.md(交付契約)
  private/case.json   評分所需的中繼資料(task / case_id / top / 套件形態 / 來源與授權)
  selftest/good/design.v   官方參考設計(正控)
  task.yaml / NOTICE.md

驗證深度:上游對這三個任務**有**參考解(golden),所以做雙向自檢 —
  正控  selftest/good/design.v 必 PASS
  負控  ① 官方校準的負控(--control negative)必 FAIL
        ② 起始檔(2.1 的 design.v / 3.1 的 buggy.v;1.1 = 空殼模組)必 FAIL
正控不過的題進動態拒收表(tools/agentbench/rtlbenchls_rejects.json),不產出、留痕。
**verifier / 判定層一改,先前的自檢結果作廢,要重跑 --selftest。**

用法:
  rtlbenchls_transcribe.py transcribe            # 產出(跳過動態拒收表內的題)
  rtlbenchls_transcribe.py check                 # 重算到暫存目錄,逐位元組對照
  rtlbenchls_transcribe.py selftest [--jobs N] [--only PREFIX] [--emit-budget]
      自檢全數題;--emit-budget 把實測 wall 寫成 rtlbenchls_budget.json(重跑 transcribe 前必須)
"""
import argparse
import concurrent.futures
import hashlib
import json
import os
import shutil
import sys
import tempfile
import time

HERE = os.path.dirname(os.path.abspath(__file__))
REPO = os.path.abspath(os.path.join(HERE, '..', '..'))
sys.path.insert(0, HERE)
import rtlbenchls_fixture as FX  # noqa: E402
import rtlbenchls_verifier as V  # noqa: E402

SELECT = os.path.join(HERE, 'rtlbenchls_select.json')
BUDGET = os.path.join(HERE, 'rtlbenchls_budget.json')
REJECTS = os.path.join(HERE, 'rtlbenchls_rejects.json')
PACK = os.path.join(REPO, 'tools', 'agentbench', 'taskpack', 'rtlbenchls')
BENCH = 'rtlbenchls'
GOLDEN_NAMES = ('private/golden_design.v', 'private/golden.v')
# 不收的題(授權查證 2026-12-20;完整報告見 docs/todo.md §G 與 benchmark-candidates.md)
REJECTED = [
    ('授權鏈不清', 1782, '四個 LLM 訓練資料集來源(MG-Verilog / RTLPP / AutoVCoder 抓取面 / 來源未解析)— '
                         '發佈者自陳無法驗證個別樣本授權;analog-hdl / async_fifo 反查不到原 repo;'
                         '8 個 OpenCores 專案頁抓不到'),
    ('copyleft(本輪不收)', 1078, '`pConst/basic_verilog`(無 LICENSE 檔,README 寫 CC BY-SA 4.0;709 題)與 '
                                 'GPL / LGPL / MPL / CC-BY-SA 來源;另含無 LICENSE 的 4 個 repo 與 '
                                 '非商用(deepfloat CC BY-NC)'),
    ('來源無法解析', 12, 'source_label 空、母題不在 1.1 索引(fail-closed)'),
    ('Icarus 路線', 1, '上游把該評分路線硬釘在 Icarus 12.0;本 repo 是 13.0'),
]


def sha(path):
    return hashlib.sha256(open(path, 'rb').read()).hexdigest()


def load_rejects():
    if os.path.isfile(REJECTS):
        with open(REJECTS, encoding='utf-8') as f:
            return json.load(f)['cases']
    return {}


def golden_asset(root, payload_manifest):
    with open(os.path.join(root, payload_manifest), encoding='utf-8') as f:
        files = json.load(f)['files']
    for name in GOLDEN_NAMES:
        for e in files:
            if e.get('name') == name and e.get('asset'):
                return e['asset']
    return None


def case_top(root, evaluation_manifest):
    with open(os.path.join(root, evaluation_manifest), encoding='utf-8') as f:
        man = json.load(f)
    if not man.get('package'):
        return None
    with open(os.path.join(root, man['package']), encoding='utf-8') as f:
        return json.load(f).get('top'), man['open_source'].get('tool')


def materialize_public(root, task, case, mode, dst):
    cmd = [sys.executable, '-B', 'benchmark/materialize.py', '--task', task, '--case', case,
           '--view', 'public', '--output', dst] + (['--mode', mode] if mode else [])
    env = dict(os.environ, PYTHONDONTWRITEBYTECODE='1')
    r = subprocess_run(cmd, cwd=root, env=env)
    if r.returncode != 0:
        raise RuntimeError('materialize 失敗:%s' % (r.stderr or r.stdout).strip()[-200:])


def subprocess_run(cmd, cwd, env):
    import subprocess
    return subprocess.run(cmd, cwd=cwd, env=env, capture_output=True, text=True)


def write(path, data):
    os.makedirs(os.path.dirname(path), exist_ok=True)
    with open(path, 'wb') as f:
        f.write(data if isinstance(data, bytes) else data.encode('utf-8'))


def build_one(root, c, mode, out_root, budget, dyn_rejects):
    """產出一題;回傳 (task 名, 狀態)。狀態:'ok' / ('reject', 原因)。"""
    task, case = c['task'], c['case_id']
    name = case + ('.' + mode if mode else '')
    key = (task, case, mode or '')
    if any(k in str(key) or k == case for k in dyn_rejects):
        return name, ('skip', '動態拒收表')
    top, tool = case_top(root, c['evaluation_manifest'])
    gold = golden_asset(root, c['payload_manifest'])
    if not top or not gold:
        return name, ('reject', '缺 top 或缺官方參考解(無正控)')
    out = os.path.join(out_root, name)
    pub_src = os.path.join(out, '.pub')
    try:
        materialize_public(root, task, case, mode, pub_src)
    except RuntimeError as e:
        return name, ('reject', str(e))
    os.makedirs(os.path.join(out, 'public'), exist_ok=True)
    for dp, dn, fn in os.walk(pub_src):
        rel = os.path.relpath(dp, pub_src)
        for x in fn:
            dst = os.path.join(out, 'public', x if rel == '.' else os.path.join(rel, x))
            os.makedirs(os.path.dirname(dst), exist_ok=True)
            shutil.copy2(os.path.join(dp, x), dst)
    shutil.rmtree(pub_src)
    entry = sorted(x for x in os.listdir(os.path.join(out, 'public')) if x != 'DELIVERY.md')
    write(os.path.join(out, 'public', 'DELIVERY.md'), DELIVERY_FMT.format(top=top, files=', '.join(entry)))
    write(os.path.join(out, 'private', 'case.json'),
          json.dumps({'task': task, 'case_id': case, 'mode': mode or None, 'top': top, 'tool': tool,
                      'label': c['label'], 'spdx': c['spdx'], 'repo': c['repo']}, ensure_ascii=False, indent=1, sort_keys=True) + '\n')
    write(os.path.join(out, 'selftest', 'good', 'design.v'), open(os.path.join(root, gold), 'rb').read())
    write(os.path.join(out, 'task.yaml'), TASK_FMT.format(name=name, budget=budget, top=top, task=task))
    write(os.path.join(out, 'NOTICE.md'), NOTICE_FMT.format(
        case=case, task=task, mode=(' / mode=' + mode if mode else ''), tool=tool, spdx=c['spdx'], repo=c['repo']))
    return name, 'ok'


DELIVERY_FMT = '''# 交付契約(本 repo 的 taskpack 包裝;題目內容見同目錄的原始任務檔)

- 把**完整的模組**寫到 `solution/design.v`,頂層模組名稱必須是 `{top}`(連同它需要的所有子模組 / 套件)。
- 原始任務檔({files})裡若寫到別的輸出路徑或檔名,**以本檔為準**:評分只讀 `solution/design.v`。
- 評分 = 與隱藏參考設計做 formal 等價檢查(上游官方評分器,Yosys);等價才通過。
- 編譯 / 模擬工具在 PATH(yosys、iverilog、verilator);可以先自測再交付。
'''

TASK_FMT = '''# RTL-BenchLS Direct {task}(hkust-zhiyao;官方評分器原文,verifier rtlbenchls)
task: "{name}"
bench: rtlbenchls
profile: core
budget:
  seconds: {budget}
verifiers:
  - name: rtlbenchls
    top: {top}
    dut: solution/design.v
    tb: private/case.json   # 評分器專用(ab.py 以 AB_TB 唯讀絕對路徑傳入;不進 agent 的 deps)
validity:
  - glob: solution/design.v
hidden: []
'''

NOTICE_FMT = '''# NOTICE — RTL-BenchLS `{case}`{mode}

- 題目來源:RTL-BenchLS(Direct 任務 {task};https://github.com/hkust-zhiyao/RTL-BenchLS,commit f502753;
  資料彙編 CC BY 4.0、評分程式 MIT)。本 taskpack 的 public/ 是官方 `materialize.py --view public`
  的輸出原文;private/ 與 selftest/good/ 來自同一份發行。
- 設計的原始來源 repo:`{repo}`
- 原始授權:`{spdx}`(上游 RTL 保留各自原授權;本題所屬來源經授權查證為可再散布,見
  docs/benchmark-candidates.md 與 tools/agentbench/rtlbenchls_select.json)。
- 官方開源評分路線:`{tool}`(Yosys + 內建 read_slang;經 tools/agentbench/rtlbenchls-shim/)。
'''


def transcribe(check=False):
    root = FX.FIXTURE
    with open(SELECT, encoding='utf-8') as f:
        sel = json.load(f)['cases']
    budget = 900
    if os.path.isfile(BUDGET):
        with open(BUDGET, encoding='utf-8') as f:
            budget = json.load(f)['seconds']
    dyn = load_rejects()
    out = tempfile.mkdtemp(prefix='rtlbenchls-pack-') if check else PACK
    if not check:
        shutil.rmtree(out, ignore_errors=True)
    os.makedirs(out, exist_ok=True)
    made, skipped, rejected = [], [], []
    for c in sel:
        # 有 easy / hard 兩種難度的題,預設模式物化會失敗(上游設計)= 不算缺陷;三種模式都產不出來才拒收
        sts = []
        for mode in ('', 'easy', 'hard'):
            key = c['case_id'] + ('.' + mode if mode else '')
            if key in dyn:
                skipped.append((key, dyn[key]))
                continue
            name, st = build_one(root, c, mode, out, budget, {})
            if st == 'ok':
                made.append(name)
            else:
                sts.append((mode, st))
        if sts and len(sts) == 3 - sum(1 for m in ('', 'easy', 'hard')
                                      if c['case_id'] + ('.' + m if m else '') in dyn):
            rejected.append((c['case_id'], sts[0][1]))
    # 各難度模式:有 easy / hard 的題,預設模式會失敗(reject),easy / hard 成功 → 只留成功的
    write(os.path.join(out, 'MANIFEST.txt'),
          'RTL-BenchLS Direct taskpack — %d 題(由 tools/agentbench/rtlbenchls_select.json 決定性轉錄)\n' % len(made)
          + ''.join('%s\n' % m for m in sorted(made)))
    rej = load_rejects()
    lines = ['# 不收 / 拒收(留痕)', '',
             '## 來源層(授權查證 2026-12-20;Direct 3,565 題的其餘部分)', '',
             '| 原因 | 題數 | 說明 |', '|---|---:|---|']
    lines += ['| %s | %d | %s |' % r for r in REJECTED]
    lines += ['', '## 動態拒收(雙向自檢不成立:正控不過,或官方負控 / 起始檔未被判定 FAIL;tools/agentbench/rtlbenchls_rejects.json)', '']
    lines += ['- `%s`:%s' % (k, v) for k, v in sorted(rej.items())] or ['(無)']

    write(os.path.join(out, 'REJECTS.md'), '\n'.join(lines) + '\n')
    if check:
        bad = FX._diff(PACK, out)
        shutil.rmtree(out, ignore_errors=True)
        if bad:
            print('FAIL: taskpack 與重轉錄結果不符(%d 處)' % len(bad))
            for b in bad[:20]:
                print('   ' + b)
            return 1
        print('PASS: check %d 題逐位元組相同' % len(made))
        return 0
    print('轉錄完成:%d 題(動態拒收表略過 %d)' % (len(made), len(skipped)))
    return 0


def selftest_one(root, c, mode):
    task, case = c['task'], c['case_id']
    tmp = tempfile.mkdtemp(prefix='rtlbenchls-st-')
    try:
        name, st = build_one(root, c, mode, tmp, 900, {})
        if st != 'ok':
            return {'case': case, 'mode': mode, 'task': task, 'status': 'reject', 'why': str(st)}
        tp = os.path.join(tmp, name)
        t0 = time.time()
        rc_g, line_g, _ = V.evaluate(tp, os.path.join(tp, 'selftest', 'good', 'design.v'))
        wall = time.time() - t0
        rc_n, line_n, _ = V.evaluate(tp, None, 'negative')
        starter = os.path.join(tmp, 'starter.v')
        pub = os.path.join(tp, 'public')
        src = None
        for cand in ('buggy.v', 'design.v'):
            if os.path.isfile(os.path.join(pub, cand)):
                src = os.path.join(pub, cand)
                break
        if src:
            shutil.copy2(src, starter)
        else:
            with open(starter, 'w', encoding='utf-8') as f:
                meta = json.load(open(os.path.join(tp, 'private', 'case.json'), encoding='utf-8'))
                f.write('module %s();\nendmodule\n' % meta['top'])
        rc_s, line_s, _ = V.evaluate(tp, starter)
        return {'case': case, 'mode': mode, 'task': task, 'name': name, 'status': 'ok',
                'good_rc': rc_g, 'good': line_g, 'neg_rc': rc_n, 'neg': line_n,
                'starter_rc': rc_s, 'starter': line_s, 'wall': round(wall, 2)}
    finally:
        shutil.rmtree(tmp, ignore_errors=True)


def selftest(jobs, only, emit_budget):
    root = FX.FIXTURE
    with open(SELECT, encoding='utf-8') as f:
        sel = [c for c in json.load(f)['cases'] if not only or only in c['case_id']]
    todo = [(c, m) for c in sel for m in ('', 'easy', 'hard')]
    res = []
    with concurrent.futures.ThreadPoolExecutor(max_workers=jobs) as ex:
        futs = {ex.submit(selftest_one, root, c, m): (c, m) for c, m in todo}
        for i, fu in enumerate(concurrent.futures.as_completed(futs), 1):
            r = fu.result()
            res.append(r)
            if i % 50 == 0:
                print('  … %d/%d' % (i, len(todo)), flush=True)
    res.sort(key=lambda r: (r['task'], r['case'], r['mode']))
    out_dir = os.path.join(REPO, '_builds', 'rtlbenchls-selftest')
    os.makedirs(out_dir, exist_ok=True)
    with open(os.path.join(out_dir, 'summary.json'), 'w', encoding='utf-8') as f:
        json.dump(res, f, ensure_ascii=False, indent=1)
    # 預設模式失敗但 easy / hard 成功的題,不算缺陷;兩種模式都沒有可產出 = 拒收
    by_case = {}
    for r in res:
        by_case.setdefault(r['case'], {})[r['mode']] = r
    good_ok = neg_ok = start_ok = 0
    dyn = {}
    rejects = []
    walls = []
    for case, modes in by_case.items():
        live = {m: r for m, r in modes.items() if r['status'] != 'reject'}
        if not live:
            rejects.append((case, next(iter(modes.values()))['why']))
            continue
        for m, r in live.items():
            name = '%s%s' % (case, '.' + m if m else '')
            if r['good_rc'] != 0:
                dyn[name] = '正控不過(rc=%d):%s' % (r['good_rc'], r['good'])
                continue
            if r['neg_rc'] != 1:
                # 官方校準的負控必須被判 FAIL:被判 PASS = 無鑑別力;評分器 hold(證明未完成)= 不可靠
                dyn[name] = '官方負控未被判 FAIL(rc=%d):%s' % (r['neg_rc'], r['neg'])
                continue
            if r['starter_rc'] != 1:
                dyn[name] = '起始檔未被判 FAIL(rc=%d):%s' % (r['starter_rc'], r['starter'])
                continue
            good_ok += 1
            neg_ok += 1
            start_ok += 1
            walls.append(r['wall'])
    with open(REJECTS, 'w', encoding='utf-8') as f:
        json.dump({'_about': '動態拒收表:雙向自檢不成立的題(正控不過 / 官方負控或起始檔未被判定 FAIL,含評分器 hold)。'
                             'tools/agentbench/rtlbenchls_transcribe.py selftest 維護;transcribe 跳過表內題。',
                   'cases': dyn}, f, ensure_ascii=False, indent=1, sort_keys=True)
        f.write('\n')
    n_live = sum(1 for r in res if r['status'] != 'reject')
    held = sum(1 for v in dyn.values() if 'hold' in v)
    print('selftest:可產出 %d 題 / 選題 %d;正控 PASS %d;官方負控 FAIL %d;起始檔 FAIL %d' % (
        n_live, len(sel), good_ok, neg_ok, start_ok))
    print('  進動態拒收表:%d(評分器 hold:%d);無法產出(缺 top / 參考解 / 物化失敗):%d' % (len(dyn), held, len(rejects)))
    for x in rejects[:15]:
        print('   reject %s: %s' % x)
    for k, v in list(dyn.items())[:15]:
        print('   dyn %s: %s' % (k, v))
    held_cases = sorted({k for k, v in dyn.items() if 'hold' in v})
    if walls and emit_budget:
        b = max(60, int(max(walls) * 8))
        with open(BUDGET, 'w', encoding='utf-8') as f:
            json.dump({'seconds': b, 'note': 'selftest 實測正控 wall 最大 %.1fs × 8(下限 60)' % max(walls)},
                      f, ensure_ascii=False, indent=1)
            f.write('\n')
        print('  budget.seconds = %d(實測最大 %.1fs)' % (b, max(walls)))
    if walls:
        print('  正控 wall:最大 %.1fs / 中位 %.1fs' % (max(walls), sorted(walls)[len(walls) // 2]))
    return 0   # 拒收題一律不產出(fail-closed),其餘全數通過才會寫到這裡


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('mode', choices=('transcribe', 'check', 'selftest'))
    ap.add_argument('--jobs', type=int, default=max(2, (os.cpu_count() or 4) // 2))
    ap.add_argument('--only')
    ap.add_argument('--emit-budget', action='store_true')
    a = ap.parse_args()
    if a.mode == 'transcribe':
        return transcribe()
    if a.mode == 'check':
        return transcribe(check=True)
    return selftest(a.jobs, a.only, a.emit_budget)


if __name__ == '__main__':
    sys.exit(main())
