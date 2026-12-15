#!/usr/bin/env python3
# ab.py — agentbench 核心(E1/AB1 骨架;純 stdlib + stage python3 的 pyyaml)。
# 設計原則(docs/agent-benchmarks.md §4.1):
#   1. verifier 與 agent 隔離:TB/private 與 profile 以唯讀絕對路徑餵 verifier,
#      agent 只看得到 rundir/work(= public/ 副本 + 它自己的產物)。
#   2. 預算一級指標:budget.seconds 由 wrapper(這裡,不是 agent)強制 + 記錄;
#      工具呼叫計數 shim = AB1b(骨架先量 wall clock)。
#   3. 有效性先於分數:validity 閘不過 = overall FAIL,verifier 一個都不跑。
#   4. 重現性:每次 run 落 results/<bench>/<task>/<agent>/<ts>/(gitignore;
#      result.json 記 task/agent/profile/verdicts/wall/git)。
# 子命令:
#   verify <taskpack> <solution 檔或目錄> --agent <name> [--results DIR] [--notes S]
#   run    <taskpack> --cmd 'SHELL CMD'  --agent <name> [--results DIR]
#         (= 複製 public/ 到 work、限時執行 cmd、對 work/solution 走 verify)
#   report [--results DIR]              (彙總 result.json → markdown 表)
#   check  [--roots DIR...] [--targets DIR...] [--min-len N]
#         (= AB5 污染檢查:taskpack 私有題識別字(hidden 清單/private 樹的檔名
#            與 verilog module 名)不得出現在 skills 等掃描目標)
# 退出碼:verify/run = overall PASS 才 0;report 恆 0;check = 零外洩才 0
# (掃描面破損 — 無 pack / 無識別字 / 無掃描目標 — 一律視 FAIL,不靜默放行)。
import argparse
import glob
import json
import os
import re
import shutil
import signal
import subprocess
import sys
import time


def _kill_process_group(proc):
    """終止整個行程群組(start_new_session 開的 pgid)— 孫代(sim)一起收,
    防孤兒 vvp 燒 CPU(2026-12-13 實害:gcd_0023 超時判 FAIL 後孤兒模擬跑了
    3 小時;subprocess.run 的 timeout 只殺直屬 child,verifier bash 死了、
    vvp 孫代活著)。"""
    try:
        os.killpg(os.getpgid(proc.pid), signal.SIGKILL)
    except (ProcessLookupError, PermissionError):
        try:
            proc.kill()
        except ProcessLookupError:
            pass


def _safe_print(*args, **kwargs):
    """對 stdout 安全輸出並 flush;遇 BrokenPipeError(如呼叫端寫 `ab.py … | head -1`
    早退斷管)時將 fd 1 重導向 /dev/null 並吞掉異常,防止監管者在落盤 result.json /
    執行 verifier / 收屍前被 SIGPIPE 異常打斷或吐 Traceback 改變退出碼。"""
    try:
        print(*args, **kwargs)
        sys.stdout.flush()
    except BrokenPipeError:
        try:
            devnull = os.open(os.devnull, os.O_WRONLY)
            os.dup2(devnull, sys.stdout.fileno())
            os.close(devnull)
        except OSError:
            pass

REPO = os.path.abspath(os.path.join(os.path.dirname(__file__), '..', '..'))
DEFAULT_RESULTS = os.path.join(REPO, 'tools', 'agentbench', 'results')
AB_DIR = os.path.join(REPO, 'tools', 'agentbench')

FAIL_CLASSES = ('validity', 'compile-error', 'tb-fail', 'timeout', 'harness-error')

# 編譯期/網表解析期錯誤特徵(iverilog 編譯/elaboration 與 ngspice 網表/模型錯)
_COMPILE_ERR_RE = re.compile(
    r"(Command \['iverilog'"
    r"|error\(s\) during elaboration"
    r"|Unable to find the root module"
    r"|Unable to bind"
    r"|has already been declared"
    r"|parameter `[^`]+` not found"
    r"|^\S+:\d+:\s*(?:syntax )?error\b"
    r"|^error:"
    r"|Error on line \d+"
    r"|could not find a valid modelname"
    r"|unknown subckt"
    r"|\bngspice\b.*(?:syntax|parse|fatal|circuit).*error)",
    re.M,
)


def _classify_metric(m, rundir):
    """單一 verifier metric 的分類(pass / timeout / tb-fail / compile-error / validity / harness-error)。"""
    if m.get('verdict') == 'PASS':
        return 'pass'
    if '超時' in (m.get('error') or ''):
        return 'timeout'
    log_path = os.path.join(rundir, 'log-%s.txt' % m.get('name', '')) if rundir else ''
    if not log_path or not os.path.isfile(log_path):
        return 'harness-error'
    try:
        with open(log_path, errors='replace') as f:
            txt = f.read()
    except OSError:
        return 'harness-error'
    # cocotb2 契約:driver 跑完機判印 FAIL tests=T failures=F errors=E;
    # T>0 = sim 實際執行測例並失敗(tb-fail);T==0 = results.xml 未產/0 測例(如 TB import 炸 → harness-error)
    mt = re.search(r'^FAIL tests=(\d+)\b', txt, re.M)
    if mt:
        return 'tb-fail' if int(mt.group(1)) > 0 else 'harness-error'
    if _COMPILE_ERR_RE.search(txt):
        return 'compile-error'
    # 其他 verifier 完成機判的 FAIL 行(ngspice-sky130 / orfs-sky130 / sim-iverilog)
    if re.search(r'^(?:FAIL checks=|FAIL gates=|FAIL:|wns=\S+ drc_ok=)', txt, re.M):
        return 'tb-fail'
    # verifier 內置結構/白名單閘拒收(agent 交付不合契約)
    if re.search(r'^(?:INVALID_CONFIG:|INVALID_NETLIST:)', txt, re.M):
        return 'validity'
    return 'harness-error'


def classify_result(r, rundir=None):
    """依 docs/self-improve-plan-v1.md §2 推導 task 級失敗分類(五桶 + pass)。
    優先序:validity > timeout > pass > 首個 FAIL verifier 的 log 判讀 > harness-error。"""
    if any(v.get('verdict') != 'PASS' for v in r.get('validity', [])):
        return 'validity'
    metrics = r.get('metrics', [])
    if any('超時' in (m.get('error') or '') for m in metrics):
        return 'timeout'
    if r.get('overall') == 'PASS':
        return 'pass'
    for m in metrics:
        if m.get('verdict') != 'PASS':
            return _classify_metric(m, rundir)
    return 'harness-error'


def load_yaml(path):
    import yaml  # stage python3(pypkgs)自帶;系統 python 無 → 一律走 stage bin
    with open(path) as f:
        return yaml.safe_load(f)


def git_sha():
    try:
        return subprocess.run(['git', 'rev-parse', 'HEAD'], cwd=REPO,
                              capture_output=True, text=True, timeout=10).stdout.strip() or 'n/a'
    except Exception:
        return 'n/a'   # archive/容器樹無 git(b02054a6c 慣例)


def _copy_solution(solution, rundir):
    """solution:檔案 → rundir/solution/<basename>;目錄 → 整棵進 rundir/solution/。"""
    dst = os.path.join(rundir, 'solution')
    os.makedirs(dst, exist_ok=True)
    if os.path.isdir(solution):
        for p in glob.glob(os.path.join(solution, '**'), recursive=True):
            rel = os.path.relpath(p, solution)
            if rel == '.':
                continue
            tgt = os.path.join(dst, rel)
            if os.path.isdir(p):
                os.makedirs(tgt, exist_ok=True)
            else:
                shutil.copy2(p, tgt)
    else:
        shutil.copy2(solution, os.path.join(dst, os.path.basename(solution)))


def _run_verifiers(tp_dir, tp, rundir, budget_seconds):
    """逐 verifier 跑;回 (metrics, wall)。validity 已在上游過閘。"""
    metrics, wall0 = [], time.time()
    for v in tp.get('verifiers', []):
        script = os.path.join(AB_DIR, 'verifiers', v['name'] + '.sh')
        if not os.path.isfile(script):
            m = {'name': v['name'], 'verdict': 'FAIL',
                 'error': 'verifier 不存在:%s' % v['name'], 'seconds': 0}
            m['class'] = _classify_metric(m, rundir)
            metrics.append(m)
            break
        log = os.path.join(rundir, 'log-%s.txt' % v['name'])
        duts = sorted(glob.glob(os.path.join(rundir, v['dut'])))
        env = dict(os.environ)
        env.update({
            'AB_TB': os.path.abspath(os.path.join(tp_dir, v['tb']))   # 唯讀,verifier 專用
            if v.get('tb') else '',   # tb 欄 = cocotb2 專屬;其他 verifier 不吃
            'AB_TOP': v['top'],
            'AB_EXPECT': v.get('expect', '^PASS'),
            'AB_LOG': log,
            'AB_DUTS': ' '.join(duts),
            'AB_PARAMS': v.get('params', ''),        # "K=V …" build parameters(cocotb2)
            'AB_PARAMSWEEP': v.get('param_sweep', ''),  # "K v1 v2 …" 多組態(cocotb2)
            'AB_SRCS': ' '.join(os.path.join(tp_dir, s) for s in
                                v.get('srcs', '').split()),  # 固定依賴源(cocotb2)
            'AB_PLUSARGS': v.get('plusargs', ''),    # "NAME LO HI" 向量 sweep(cocotb2)
            'AB_PORTS': v.get('ports', ''),          # 埠面清單(ngspice-sky130 結構閘)
        })
        t0, verdict, err = time.time(), 'FAIL', None
        proc = subprocess.Popen(['bash', script], cwd=rundir, env=env,
                                stdout=subprocess.PIPE, stderr=subprocess.PIPE,
                                text=True, start_new_session=True)
        try:
            outs, errs = proc.communicate(timeout=budget_seconds - (time.time() - wall0))
            err = (errs or '').strip()[-400:] or None
            if proc.returncode == 0:
                verdict = 'PASS'
        except subprocess.TimeoutExpired:
            _kill_process_group(proc)
            try:
                proc.communicate(timeout=10)
            except subprocess.TimeoutExpired:
                proc.kill()
            err = 'verifier 超時(預算 %ds;行程群組已終止)' % budget_seconds
        except BaseException:
            _kill_process_group(proc)
            try:
                proc.communicate(timeout=5)
            except Exception:
                pass
            raise
        m = {'name': v['name'], 'verdict': verdict,
             'seconds': round(time.time() - t0, 2), 'error': err}
        m['class'] = _classify_metric(m, rundir)
        metrics.append(m)
        if verdict == 'FAIL':
            break   # 有效性先於分數:第一個 FAIL 即停(不浪費預算)
    return metrics, round(time.time() - wall0, 2)


def _verify_pipeline(tp_dir, tp, solution, agent, results_dir, notes=None):
    bench, task = tp['bench'], tp['task']
    # 秒級時間戳 + 亂數後綴:同秒連跑(selftest 的 good→bad)不撞目錄
    ts = time.strftime('%Y%m%d-%H%M%S') + '-' + os.urandom(2).hex()
    rundir = os.path.join(results_dir, bench, task, agent, ts)
    os.makedirs(rundir, exist_ok=True)
    budget = int(tp.get('budget', {}).get('seconds', 300))

    _copy_solution(solution, rundir)
    if notes:
        with open(os.path.join(rundir, 'notes.txt'), 'w') as f:
            f.write(notes + '\n')

    # validity 閘:不過 = FAIL 且不跑 verifier
    validity, fail_reason = [], None
    for g in tp.get('validity', []):
        hits = glob.glob(os.path.join(rundir, g['glob']))
        ok = bool(hits)
        validity.append({'glob': g['glob'], 'verdict': 'PASS' if ok else 'FAIL'})
        if not ok and not fail_reason:
            fail_reason = 'validity 未過:%s(0 個檔案)' % g['glob']

    if fail_reason:
        metrics, wall = [], 0.0
    else:
        metrics, wall = _run_verifiers(tp_dir, tp, rundir, budget)
        if not metrics:
            fail_reason = 'task.yaml 無 verifiers'
    overall = 'FAIL' if (fail_reason or any(m['verdict'] != 'PASS' for m in metrics)) else 'PASS'

    result = {
        'task': task, 'bench': bench, 'agent': agent, 'ts': ts,
        'profile': tp.get('profile', 'core'), 'overall': overall, 'class': None,
        'validity': validity, 'metrics': metrics,
        'budget': {'seconds_limit': budget, 'wall': wall},
        'solution': sorted(os.path.basename(p) for p in
                           glob.glob(os.path.join(rundir, 'solution', '*'))),
        'git': git_sha(),
        'notes': notes,
    }
    result['class'] = classify_result(result, rundir)
    with open(os.path.join(rundir, 'result.json'), 'w') as f:
        json.dump(result, f, ensure_ascii=False, indent=2)
    line = ' '.join('%s=%s' % (m['name'], m['verdict']) for m in metrics) or fail_reason
    _safe_print('%s/%s/%s: %s(%s| wall %ss)%s' % (
        bench, task, agent, overall, line, wall,
        '' if not fail_reason else ' ← %s' % fail_reason))
    _safe_print('run dir: %s' % rundir)
    return 0 if overall == 'PASS' else 1


def cmd_verify(a):
    tp_dir = os.path.abspath(a.taskpack)
    tp = load_yaml(os.path.join(tp_dir, 'task.yaml'))
    return _verify_pipeline(tp_dir, tp, os.path.abspath(a.solution), a.agent,
                            os.path.abspath(a.results), a.notes)


def cmd_run(a):
    tp_dir = os.path.abspath(a.taskpack)
    tp = load_yaml(os.path.join(tp_dir, 'task.yaml'))
    results_dir = os.path.abspath(a.results)
    ts = time.strftime('%Y%m%d-%H%M%S') + '-' + os.urandom(2).hex()
    rundir = os.path.join(results_dir, tp['bench'], tp['task'], a.agent, ts)
    work = os.path.join(rundir, 'work')
    os.makedirs(work, exist_ok=True)
    # agent 沙箱:只有 public/ 進 work(private/ 永不進 agent 視野)
    pub = os.path.join(tp_dir, 'public')
    if os.path.isdir(pub):
        shutil.copytree(pub, os.path.join(work, 'public'))
    budget = int(tp.get('budget', {}).get('seconds', 300))
    t0 = time.time()
    proc = subprocess.Popen(['bash', '-c', a.cmd], cwd=work,
                            stdout=subprocess.PIPE, stderr=subprocess.PIPE,
                            text=True, start_new_session=True)
    try:
        outs, errs = proc.communicate(timeout=budget)
        with open(os.path.join(rundir, 'agent.log'), 'w') as f:
            f.write((outs or '') + '\n--- stderr ---\n' + (errs or ''))
        rc_note = 'exit=%d' % proc.returncode
    except subprocess.TimeoutExpired:
        _kill_process_group(proc)
        try:
            proc.communicate(timeout=10)
        except subprocess.TimeoutExpired:
            proc.kill()
        rc_note = 'timeout(預算 %ds;行程群組已終止)' % budget
    except BaseException:
        _kill_process_group(proc)
        try:
            proc.communicate(timeout=5)
        except Exception:
            pass
        raise
    wall = round(time.time() - t0, 2)
    _safe_print('run: cmd %s| wall %ss' % (rc_note, wall))
    sol = os.path.join(work, 'solution')
    if not os.path.isdir(sol):
        _safe_print('run: work/solution 不存在 — verify 以 validity FAIL 收')
        os.makedirs(os.path.join(rundir, 'empty'), exist_ok=True)
        return _verify_pipeline(tp_dir, tp, os.path.join(rundir, 'empty'), a.agent,
                                results_dir, notes='cmd: %s(%s)' % (a.cmd, rc_note))
    return _verify_pipeline(tp_dir, tp, sol, a.agent, results_dir,
                            notes='cmd: %s(%s)' % (a.cmd, rc_note))


def cmd_report(a):
    rows = []
    for rj in sorted(glob.glob(os.path.join(os.path.abspath(a.results), '*', '*', '*', '*',
                                            'result.json'))):
        with open(rj) as f:
            r = json.load(f)
        cls = r.get('class') or classify_result(r, os.path.dirname(rj))
        rows.append((r['bench'], r['task'], r['agent'], r['ts'], r['overall'], cls,
                     r['budget']['wall'],
                     ','.join('%s=%s' % (m['name'], m['verdict']) for m in r['metrics'])))
    _safe_print('| bench | task | agent | ts | overall | class | wall(s) | metrics |')
    _safe_print('|---|---|---|---|---|---|---|---|')
    for row in rows:
        _safe_print('| %s | %s | %s | %s | **%s** | %s | %s | %s |' % row)
    npass = sum(1 for r in rows if r[4] == 'PASS')
    _safe_print('\n%d run:%d PASS / %d FAIL' % (len(rows), npass, len(rows) - npass))
    counts = {c: 0 for c in FAIL_CLASSES}
    for row in rows:
        if row[5] in counts:
            counts[row[5]] += 1
    _safe_print('\n### class 分布(五桶)')
    _safe_print('| class | count |')
    _safe_print('|---|---|')
    for c in FAIL_CLASSES:
        _safe_print('| %s | %d |' % (c, counts[c]))
    return 0


# == AB5 污染檢查(docs/agent-benchmarks.md §4.4)==============================
# 私有題識別字 = hidden 清單(缺列時退掃 private/ 樹)的檔名去副檔名 +
# hidden .v/.sv 內的 module 宣告名。只抓識別字不抓內容: TB 內容若被抄進
# skill,module 名必然伴隨出現;而通用詞(def/class 名)誤報面大,不收。

def _check_pack_names(tp_dir, min_len):
    """一個 taskpack 的私有識別字集合(檔名 base + hidden verilog module 名)。"""
    names = set()
    tpy = os.path.join(tp_dir, 'task.yaml')
    if not os.path.isfile(tpy):
        return names
    tp = load_yaml(tpy)
    hidden = tp.get('hidden') or []
    if not hidden:
        priv = os.path.join(tp_dir, 'private')
        if os.path.isdir(priv):
            for r, _dirs, fs in os.walk(priv):
                hidden.extend(os.path.join(r, f) for f in fs)
    for h in hidden:
        p = h if os.path.isabs(h) else os.path.join(tp_dir, h)
        base = os.path.splitext(os.path.basename(p))[0]
        if len(base) >= min_len:
            names.add(base)
        if os.path.isfile(p) and p.endswith(('.v', '.sv')):
            try:
                with open(p, errors='replace') as f:
                    txt = f.read()
            except OSError:
                continue
            for m in re.finditer(r'(?m)^\s*module\s+([A-Za-z_]\w*)', txt):
                if len(m.group(1)) >= min_len:
                    names.add(m.group(1))
    return names


def cmd_check(a):
    packs = []
    for root in a.roots:
        if os.path.isfile(os.path.join(root, 'task.yaml')):
            packs.append(root)
            continue
        # 佈局支援兩種:roots 直指 pack、或 taskpack/<group>/<pack>/ —
        # walk 到有 task.yaml 的目錄即算 pack,不再下探(pack 自含不嵌套)
        for r, dirs, fs in os.walk(root):
            if 'task.yaml' in fs:
                packs.append(r)
                dirs[:] = []
            else:
                dirs[:] = sorted(d for d in dirs if d not in ('.git', '__pycache__'))
    packs = sorted(set(packs))
    names = {}
    for tp in packs:
        for n in _check_pack_names(tp, a.min_len):
            names.setdefault(n, []).append(os.path.basename(os.path.normpath(tp)))
    if not packs:
        _safe_print('check FAIL:roots 內找不到任何 taskpack(%s)' % ', '.join(a.roots))
        return 1
    if not names:
        _safe_print('check FAIL:掃描面破損 — %d 個 pack 都沒有私有識別字' % len(packs))
        return 1
    if not a.targets:
        _safe_print('check FAIL:無掃描目標(.agents/skills 不存在?)')
        return 1
    pat = re.compile(r'\b(' + '|'.join(re.escape(n) for n in
                                       sorted(names, key=len, reverse=True)) + r')\b')
    hits = []
    for t in a.targets:
        for r, dirs, fs in os.walk(t):
            dirs[:] = [d for d in dirs if d not in ('.git', '__pycache__', 'results')]
            for f in fs:
                p = os.path.join(r, f)
                try:
                    with open(p, errors='replace') as fh:
                        txt = fh.read()
                except OSError:
                    continue
                if '\x00' in txt[:4096]:  # 二進位檔跳過
                    continue
                for m in pat.finditer(txt):
                    hits.append((m.group(1), p, txt.count('\n', 0, m.start()) + 1))
    if hits:
        for n, p, ln in hits[:50]:
            _safe_print('POLLUTE %s @ %s:%d' % (n, p, ln))
        if len(hits) > 50:
            _safe_print('... 共 %d 筆' % len(hits))
        _safe_print('check FAIL:%d 個私有題識別字外洩於 %s' % (len(hits), ', '.join(a.targets)))
        return 1
    _safe_print('check PASS:%d 個 taskpack / %d 個私有識別字 × 目標 %s — 零外洩'
                % (len(packs), len(names), ', '.join(a.targets)))
    return 0


def _on_sigterm(signum, _frame):
    # 轉為 SystemExit 以觸發上層 except BaseException 收乾淨子行程群組
    raise SystemExit(128 + signum)


def main(argv=None):
    signal.signal(signal.SIGTERM, _on_sigterm)
    ap = argparse.ArgumentParser(description='agentbench harness 核心(E1 骨架)')
    sub = ap.add_subparsers(dest='cmd', required=True)
    v = sub.add_parser('verify', help='對 solution 跑 taskpack 的 verifier 們')
    v.add_argument('taskpack')
    v.add_argument('solution')
    v.add_argument('--agent', required=True)
    v.add_argument('--results', default=DEFAULT_RESULTS)
    v.add_argument('--notes')
    v.set_defaults(fn=cmd_verify)
    r = sub.add_parser('run', help='限時執行 --cmd 於 agent 沙箱(work),後接 verify')
    r.add_argument('taskpack')
    r.add_argument('--cmd', required=True)
    r.add_argument('--agent', required=True)
    r.add_argument('--results', default=DEFAULT_RESULTS)
    r.set_defaults(fn=cmd_run)
    p = sub.add_parser('report', help='彙總 results/ → markdown')
    p.add_argument('--results', default=DEFAULT_RESULTS)
    p.set_defaults(fn=cmd_report)
    _repo = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
    _skills = os.path.join(_repo, '.agents', 'skills')
    c = sub.add_parser('check', help='AB5 污染檢查:私有題識別字 × skills 零外洩')
    c.add_argument('--roots', nargs='+',
                   default=[os.path.join(os.path.dirname(os.path.abspath(__file__)),
                                         'taskpack')])
    c.add_argument('--targets', nargs='+', default=[_skills],
                   help='掃描目標目錄(預設 .agents/skills;§4.4 的「文件」面靠收題把關)')
    c.add_argument('--min-len', type=int, default=8,
                   help='識別字最小長度(濾掉 tb/top 這類通用短名)')
    c.set_defaults(fn=cmd_check)
    a = ap.parse_args(argv)
    return a.fn(a)


if __name__ == '__main__':
    sys.exit(main())
