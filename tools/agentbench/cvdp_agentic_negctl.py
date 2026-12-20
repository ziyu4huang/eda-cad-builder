#!/usr/bin/env python3
"""cvdp_agentic_negctl — CVDP agentic / heavy pack 的初步驗證驅動(負控)。

上游未釋出參考解 → 沒有「官方解必 PASS」正控;本工具做的是初步驗證的三件事:
    (a) 官方 harness 在我們的離線工具鏈上跑得起來(每個 service 至少被執行一次)
    (b) 起始狀態 / 空交付必 FAIL(負控;負控 PASS = 題目無鑑別力,必須現形)
    (c) 交付形態符合契約時管線走到 verifier(不是停在 validity)
每題每種交付走 ab.py verify 的**正式路徑**(tools/agentbench/agentbench.sh → ab.py →
verifiers/cvdp-agentic.sh → cvdp_agentic_verifier.py),不另開旁路。

交付形態:
    starter  public/ 起始檔原樣複製到 solution/(描述檔 TASK.md 除外)= 「什麼都沒改」
    empty    空目錄 = 沒有交付
    svcN     多 service 題的第 N 個 service 單獨跑(ab.py 首個 FAIL 即停,不這樣做後面的
             service 在負控裡永遠輪不到):以暫存 task.yaml(只留第 N 條 verifier)的影子
             taskpack 目錄跑,public/ private/ 以 symlink 指回正式 pack
用法:
    tools/agentbench/cvdp_agentic_negctl.py --pack <pack> [--results DIR] [--modes starter,empty]
        [--only PREFIX] [--jobs N] [--emit-budget FILE]
    (--agentbench 預設 = <repo>/tools/agentbench/agentbench.sh;需要 verifier shim 已安裝)
輸出:results DIR 內 summary.md / summary.json(計數表 + 逐題明細)、_stdout/ 逐次 ab.py 輸出;
    --emit-budget 把實測 wall 寫成 tools/agentbench/cvdp_agentic_budget.json(轉錄器讀它定
    budget.seconds;寫入後必須重跑轉錄器)。
"""
import argparse
import collections
import concurrent.futures
import json
import os
import platform
import re
import shutil
import subprocess
import sys
import tempfile

HERE = os.path.dirname(os.path.realpath(__file__))
REPO = os.path.dirname(os.path.dirname(HERE))
BUDGET_MULT = 5                 # 預算 = 負控實測 wall × 5(正控不可得;起步值)
BUDGET_FLOOR = {'agentic': 300, 'heavy': 600}
BUDGET_CAP = 1800
WORK_DEFAULT = os.path.join(REPO, '_builds', 'cvdp-agentic-negctl')


def load_task(tp):
    import yaml
    with open(os.path.join(tp, 'task.yaml')) as f:
        return yaml.safe_load(f)


def run_one(ab, tp, sol, agent, results, out_txt):
    with open(out_txt, 'w') as f:
        pr = subprocess.run(['bash', ab, 'verify', tp, sol, '--agent', agent, '--results', results],
                            stdout=f, stderr=subprocess.STDOUT, cwd=REPO)
    rd = None
    with open(out_txt, errors='replace') as f:
        for ln in f:
            m = re.match(r'^run dir: (.*)$', ln.rstrip('\n'))
            if m:
                rd = m.group(1)
                break
    res = None
    if rd and os.path.isfile(os.path.join(rd, 'result.json')):
        with open(os.path.join(rd, 'result.json')) as f:
            res = json.load(f)
    return pr.returncode, rd, res


def verdict_lines(rd):
    """verifier 自印的判定行與歸因行(逐 verifier log)。"""
    out = []
    if not rd:
        return out
    for n in sorted(os.listdir(rd)):
        if re.fullmatch(r'log-cvdp-agentic(\.raw-\S+)?\.txt', n):
            with open(os.path.join(rd, n), errors='replace') as f:
                for ln in f:
                    ln = ln.rstrip('\n')
                    if ln.startswith(('PASS ', 'FAIL:', 'HARNESS ')) or ln.startswith('cvdp-agentic:'):
                        out.append(n + ' :: ' + ln[:500])
    return out


def shadow_tp(pack, task, n, work):
    """只留第 N 條 verifier 的影子 taskpack(public/ private/ symlink 回正式 pack)。"""
    d = os.path.join(work, 'tp', '%s-svc%d' % (task, n))
    if os.path.isdir(d):
        shutil.rmtree(d)
    os.makedirs(d)
    for k in ('public', 'private'):
        os.symlink(os.path.join(pack, task, k), os.path.join(d, k))
    src = os.path.join(pack, task, 'task.yaml')
    with open(src) as f:
        lines = f.read().split('\n')
    out, i, cur = [], 0, None
    while i < len(lines):
        ln = lines[i]
        if ln.startswith('  - name: '):
            cur = cur + 1 if cur is not None else 1
        if ln == 'validity:':
            cur = 0
        if cur is None or cur in (0, n):
            out.append(ln)
        i += 1
    with open(os.path.join(d, 'task.yaml'), 'w') as f:
        f.write('\n'.join(out))
    return d


def fail_category(line):
    """verifier 判定行 `FAIL: <verifier> svc=N name=<service> <原因>` → 原因類別(原因的第一個片語)。"""
    body = line.split(' :: ', 1)[1]
    parts = body.split(' ', 4)
    if len(parts) < 5 or parts[0] != 'FAIL:':
        return None
    m = re.match(r'([^(;]+)', parts[4])
    return one_space(m.group(1))[:60] if m else parts[4][:60]


def one_space(s):
    return re.sub(r'\s+', ' ', s).strip()


def summarize(recs, results, tasks):
    md = []
    cnt = collections.OrderedDict()
    for r in recs:
        subset = 'heavy' if '_heavy_' in r['task'] else 'agentic'
        grp = 'svcN' if r['mode'].startswith('svc') else r['mode']
        key = (subset, grp)
        c = cnt.setdefault(key, collections.Counter())
        c['n'] += 1
        c['overall=' + str(r['overall'])] += 1
        c['class=' + str(r['class'])] += 1
        vs = [ln.split(' :: ', 1)[1].split(' ')[0].rstrip(':') for ln in r['lines']
              if ' :: ' in ln and ln.split(' :: ', 1)[1].startswith(('PASS ', 'FAIL:', 'HARNESS '))]
        r['verdicts'] = vs
        if vs:
            c['reached_verifier'] += 1
            for v in vs:
                c['verdict=' + v] += 1
        else:
            c['stopped_before_verifier'] += 1
    md += ['# CVDP agentic / heavy 初步驗證(負控)摘要', '', '## 計數表', '',
           '| 分集 | 交付 | 題次 | overall PASS | overall FAIL | 走到 verifier | 停在 validity 前 | verifier PASS | verifier FAIL | verifier HARNESS | ab.py class 分布 |', '|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---|']
    for (subset, grp), c in sorted(cnt.items()):
        cls = ' '.join('%s=%d' % (k[6:], v) for k, v in sorted(c.items()) if k.startswith('class=') and k != 'class=None')
        md.append('| %s | %s | %d | %d | %d | %d | %d | %d | %d | %d | %s |' % (
            subset, grp, c['n'], c['overall=PASS'], c['overall=FAIL'], c['reached_verifier'],
            c['stopped_before_verifier'], c['verdict=PASS'], c['verdict=FAIL'], c['verdict=HARNESS'], cls))
    md += ['', '## 負控 PASS(無鑑別力嫌疑;必須逐題解釋)', '']
    bad = [r for r in recs if r['overall'] == 'PASS']
    md += ['- `%s` [%s]' % (r['task'], r['mode']) for r in bad] or ['(無)']
    md += ['', '## HARNESS(逐題;歸因行)', '']
    har = [r for r in recs if 'HARNESS' in r['verdicts']]
    for r in har:
        why = [ln.split(' :: ', 1)[1] for ln in r['lines'] if 'HARNESS ' in ln]
        md.append('- `%s` [%s]:%s' % (r['task'], r['mode'], ' | '.join(why) or '?'))
    if not har:
        md.append('(無)')
    md += ['', '## FAIL 歸因分布(verifier 判定行的原因類別;starter / svcN 交付)', '',
           '| 分集 | 原因類別 | 題次 | 題號 |', '|---|---|---:|---|']
    kinds = collections.OrderedDict()
    for r in recs:
        if r['mode'] == 'empty':
            continue
        subset = 'heavy' if '_heavy_' in r['task'] else 'agentic'
        for ln in r['lines']:
            if ' :: FAIL: ' in ln:
                kinds.setdefault((subset, fail_category(ln)), []).append(r['task'])
    for (subset, k), ts in sorted(kinds.items(), key=lambda kv: (kv[0][0], -len(kv[1]), kv[0][1])):
        uniq = sorted(set(ts))
        md.append('| %s | %s | %d | %s |' % (subset, k, len(ts), ', '.join('`%s`' % t for t in uniq[:6])
                                             + (' … +%d' % (len(uniq) - 6) if len(uniq) > 6 else '')))
    md += ['', '## 停在 validity(交付形態不符契約)', '']
    for r in recs:
        if not r['verdicts']:
            md.append('- `%s` [%s] class=%s' % (r['task'], r['mode'], r['class']))
    with open(os.path.join(results, 'summary.md'), 'w') as f:
        f.write('\n'.join(md) + '\n')
    print('\n'.join(md))


def main(argv=None):
    ap = argparse.ArgumentParser()
    ap.add_argument('--pack', required=True)
    ap.add_argument('--results', default=os.path.join(WORK_DEFAULT, 'results'))
    ap.add_argument('--work', default=WORK_DEFAULT)
    ap.add_argument('--agentbench', default=os.path.join(REPO, 'tools', 'agentbench', 'agentbench.sh'))
    ap.add_argument('--modes', default='starter,empty')
    ap.add_argument('--only')
    ap.add_argument('--jobs', type=int, default=6)
    ap.add_argument('--emit-budget')
    ap.add_argument('--resummarize', action='store_true', help='不重跑;讀 <results>/summary.json 重算 summary.md')
    a = ap.parse_args(argv)
    pack = os.path.abspath(a.pack)
    results, work = os.path.abspath(a.results), os.path.abspath(a.work)
    os.makedirs(results, exist_ok=True)
    os.makedirs(os.path.join(results, '_stdout'), exist_ok=True)
    os.makedirs(os.path.join(work, 'sol'), exist_ok=True)
    modes = [m.strip() for m in a.modes.split(',') if m.strip()]
    jobs = []
    tasks = sorted(t for t in os.listdir(pack) if os.path.isfile(os.path.join(pack, t, 'task.yaml')))
    if a.only:
        tasks = [t for t in tasks if a.only in t]
    for t in tasks:
        tp = os.path.join(pack, t)
        nsvc = len(load_task(tp).get('verifiers') or [])
        for m in modes:
            if m in ('starter', 'empty'):
                jobs.append((t, m, tp))
            elif m == 'svcN':
                for n in range(2, nsvc + 1):
                    jobs.append((t, 'svc%d' % n, shadow_tp(pack, t, n, work)))
            else:
                raise SystemExit('未知交付形態:%s(可用 starter / empty / svcN)' % m)
    # 交付目錄
    for t in tasks:
        pub = os.path.join(pack, t, 'public')
        sd = os.path.join(work, 'sol', t + '.starter')
        if not os.path.isdir(sd):
            shutil.copytree(pub, sd, ignore=shutil.ignore_patterns('TASK.md'))
        ed = os.path.join(work, 'sol', t + '.empty')
        os.makedirs(ed, exist_ok=True)

    def do(job):
        t, m, tp = job
        base = 'starter' if m.startswith('svc') else m     # svcN 以起始檔交付跑第 N 個 service
        sol = os.path.join(work, 'sol', t + '.' + base)
        out_txt = os.path.join(results, '_stdout', '%s.%s.txt' % (t, m))
        rc, rd, res = run_one(a.agentbench, tp, sol, m, results, out_txt)
        rec = {'task': t, 'mode': m, 'rc': rc, 'run_dir': rd,
               'overall': res.get('overall') if res else None,
               'class': res.get('class') if res else None,
               'validity': [v['verdict'] for v in (res or {}).get('validity', [])],
               'metrics': [{'name': x['name'], 'verdict': x['verdict'], 'class': x.get('class'),
                            'seconds': x.get('seconds'), 'detail': x.get('detail')} for x in (res or {}).get('metrics', [])],
               'lines': verdict_lines(rd)}
        if not res:
            try:
                with open(out_txt, errors='replace') as f:
                    rec['stdout_tail'] = f.read()[-600:]
            except OSError:
                pass
        return rec

    recs = []
    if a.resummarize:                                  # 只重算摘要(讀既有 summary.json)
        with open(os.path.join(results, 'summary.json')) as f:
            recs = json.load(f)
        tasks = sorted(set(r['task'] for r in recs))
        summarize(recs, results, tasks)
        return 0
    with concurrent.futures.ThreadPoolExecutor(max_workers=max(1, a.jobs)) as ex:
        for rec in ex.map(do, jobs):
            recs.append(rec)
            print('%-52s %-8s %-5s %-14s %s' % (rec['task'], rec['mode'], rec['overall'], rec['class'],
                                                ' '.join('%s=%s' % (m['name'], m['verdict']) for m in rec['metrics']) or '-'), flush=True)
    with open(os.path.join(results, 'summary.json'), 'w') as f:
        json.dump(recs, f, ensure_ascii=False, indent=1)
    summarize(recs, results, tasks)
    # ---- 預算 ----
    if a.emit_budget:
        walls = collections.defaultdict(dict)
        for r in recs:
            base = r['task']
            n = int(r['mode'][3:]) if r['mode'].startswith('svc') else 1
            for m in r['metrics']:
                if m['seconds'] is not None:
                    walls[base][n] = max(walls[base].get(n, 0.0), m['seconds'])
        out = {}
        for t in tasks:
            subset = 'heavy' if '_heavy_' in t else 'agentic'
            nsvc = len(load_task(os.path.join(pack, t)).get('verifiers') or [])
            ws = [round(walls[t].get(n, 0.0), 2) for n in range(1, nsvc + 1)]
            raw = BUDGET_MULT * sum(ws)
            sec = int(min(BUDGET_CAP, max(BUDGET_FLOOR[subset], 30 * (int(raw // 30) + (1 if raw % 30 else 0)))))
            out[t] = {'seconds': sec, 'svc_walls': ws,
                      'basis': '%dx of negctl wall (starter/empty; %s-%s); floor %d' % (
                          BUDGET_MULT, platform.system().lower(), platform.machine(), BUDGET_FLOOR[subset])}
        with open(a.emit_budget, 'w') as f:
            json.dump(out, f, indent=1, sort_keys=True)
            f.write('\n')
        print('budget → %s(%d 題)' % (a.emit_budget, len(out)))
    return 0 if recs else 1


if __name__ == '__main__':
    sys.exit(main())
