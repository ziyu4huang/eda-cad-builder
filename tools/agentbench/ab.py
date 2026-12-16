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
#   run    <taskpack> --cmd 'SHELL CMD'  --agent <name> [--results DIR] [--rounds N]
#         (= 複製 public/ 到 work、限時執行 cmd、對 work/solution 走 verify;
#          --rounds N>1 = agent-in-loop:FAIL 時把回饋檔寫進 work/feedback.md
#          再跑一輪 cmd;agent 端 PATH 掛 AB1b 呼叫計數 shim,回合紀錄 = rounds.json)
#   feedback <taskpack> <verify rundir> [--out F] [--max-lines N] [--level L]
#         (= 由 result.json + verifier log 產「洩漏受限回饋包」;level=outcome →
#          verifier 判定行 / 測例名稱與通過失敗 / 交付檔的編譯.lint 診斷;
#          level=assert(預設)→ 另加 TB 失敗訊息。TB 原始碼、traceback 細節、
#          私有識別字一律不進)
#   report [--results DIR]              (彙總 result.json → markdown 表 + 依題分數)
#   sweep  [--roots DIR...] --cmd 'SHELL CMD' --agent <name> [--results DIR]
#         (= 對所有 taskpack 逐題跑 run — 基線掃描;兩次 sweep 的零差對照 = diff)
#   diff   <results 舊> <results 新>     (= SL4 A/B:依題分數逐題 diff;rc 1 = 有 PASS→FAIL)
#   check  [--roots DIR...] [--targets DIR...] [--min-len N]
#         (= AB5 污染檢查:taskpack 私有題識別字(hidden 清單/private 樹的檔名
#            與 verilog module 名)不得出現在 skills 等掃描目標)
# 退出碼:verify/run = overall PASS 才 0;feedback = 產生成力才 0;report/sweep 恆 0
# (sweep 無 pack = 1);diff = 有 PASS→FAIL 才 1;check = 零外洩才 0
# (掃描面破損 — 無 pack / 無識別字 / 無掃描目標 — 一律視 FAIL,不靜默放行)。
import argparse
import collections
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
    return (0 if overall == 'PASS' else 1), rundir


def cmd_verify(a):
    tp_dir = os.path.abspath(a.taskpack)
    tp = load_yaml(os.path.join(tp_dir, 'task.yaml'))
    rc, _rundir = _verify_pipeline(tp_dir, tp, os.path.abspath(a.solution), a.agent,
                                   os.path.abspath(a.results), a.notes)
    return rc


def _run_agent(tp_dir, tp, cmd, agent, results_dir, rounds=1, feedback_level=None):
    """跑一題的 agent(rounds 迴圈)+ verify;回 (rc, rundir)。run / sweep 共用。"""
    feedback_level = feedback_level or FEEDBACK_LEVEL   # 定義在本函式之後 → 不放在預設值
    ts = time.strftime('%Y%m%d-%H%M%S') + '-' + os.urandom(2).hex()
    rundir = os.path.join(results_dir, tp['bench'], tp['task'], agent, ts)
    work = os.path.join(rundir, 'work')
    os.makedirs(work, exist_ok=True)
    # agent 沙箱:只有 public/ 進 work(private/ 永不進 agent 視野)
    pub = os.path.join(tp_dir, 'public')
    if os.path.isdir(pub):
        shutil.copytree(pub, os.path.join(work, 'public'))
    budget = int(tp.get('budget', {}).get('seconds', 300))
    rounds = max(1, rounds)
    shim_dir, calls_log = _make_shim(rundir)
    history, feedback_path, rc = [], None, 1
    for rnd in range(1, rounds + 1):
        env = dict(os.environ)
        env.update({
            'AB_ROUND': str(rnd), 'AB_ROUNDS': str(rounds),
            'AB_FEEDBACK': feedback_path or '',          # 上一輪的回饋檔(round 1 = 空)
            'AB_SHIM_DIR': shim_dir, 'AB_CALLS_LOG': calls_log,
            'PATH': shim_dir + os.pathsep + env.get('PATH', os.defpath),
        })
        t0 = time.time()
        proc = subprocess.Popen(['bash', '-c', cmd], cwd=work, env=env,
                                stdout=subprocess.PIPE, stderr=subprocess.PIPE,
                                text=True, start_new_session=True)
        try:
            outs, errs = proc.communicate(timeout=budget)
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
        with open(os.path.join(rundir, 'agent.log'), 'a') as f:
            f.write('--- round %d/%d ---\n' % (rnd, rounds) + (outs or '')
                    + '\n--- stderr ---\n' + (errs or ''))
        calls = _count_calls(calls_log)
        sol = os.path.join(work, 'solution')
        if not os.path.isdir(sol):
            _safe_print('run: work/solution 不存在 — verify 以 validity FAIL 收')
            os.makedirs(os.path.join(rundir, 'empty'), exist_ok=True)
            sol = os.path.join(rundir, 'empty')
        _safe_print('run: round %d/%d cmd %s| wall %ss| calls %s' % (
            rnd, rounds, rc_note, round(time.time() - t0, 2), _fmt_counts(calls)))
        # 呼叫計數逐輪歸零(每輪的量分開記;總數 = 各輪相加)
        if os.path.isfile(calls_log):
            os.remove(calls_log)
        rc, vr = _verify_pipeline(
            tp_dir, tp, sol, agent, results_dir,
            notes='cmd: %s(round %d/%d; %s; calls=%s)' % (
                cmd, rnd, rounds, rc_note, _fmt_counts(calls)))
        with open(os.path.join(vr, 'result.json')) as f:
            last = json.load(f)
        history.append({'round': rnd, 'rc': rc_note,
                        'agent_wall': round(time.time() - t0, 2), 'calls': calls,
                        'verify_rundir': os.path.relpath(vr, rundir),
                        'overall': last['overall'], 'class': last['class']})
        if rc == 0 or rnd == rounds:
            break
        # agent-in-loop:FAIL → 回饋包寫進 work(agent 下一輪讀 AB_FEEDBACK)
        feedback_path = os.path.join(work, 'feedback.md')
        with open(feedback_path, 'w') as f:
            f.write(build_feedback(tp_dir, vr, 80, feedback_level) + '\n')
    with open(os.path.join(rundir, 'rounds.json'), 'w') as f:
        json.dump({'task': tp['task'], 'bench': tp['bench'], 'agent': agent,
                   'rounds': history, 'feedback_level': feedback_level,
                   'final': history[-1]}, f, ensure_ascii=False, indent=2)
    return rc, rundir


def cmd_run(a):
    tp_dir = os.path.abspath(a.taskpack)
    tp = load_yaml(os.path.join(tp_dir, 'task.yaml'))
    rc, _rundir = _run_agent(tp_dir, tp, a.cmd, a.agent, os.path.abspath(a.results),
                             a.rounds, a.feedback_level)
    return rc


def cmd_sweep(a):
    """對 roots 內所有 taskpack 逐題跑 run(同一 --cmd / --agent)= 基線掃描。
    逐題 FAIL 不中斷(掃描面要完整);結尾一行依題分數 + class 分布。
    兩次 sweep 的零差對照 = `diff`。"""
    packs = _find_packs(a.roots)
    if not packs:
        _safe_print('sweep FAIL:roots 內找不到任何 taskpack(%s)' % ', '.join(a.roots))
        return 1
    results_dir, counts = os.path.abspath(a.results), collections.Counter()
    npass = 0
    for tp_dir in packs:
        tp = load_yaml(os.path.join(tp_dir, 'task.yaml'))
        rc, rundir = _run_agent(tp_dir, tp, a.cmd, a.agent, results_dir)
        with open(os.path.join(rundir, 'rounds.json')) as f:
            counts[json.load(f)['final']['class']] += 1
        npass += rc == 0
    _safe_print('\nsweep %s:%d 題:%d PASS / %d FAIL|class:%s' % (
        a.agent, len(packs), npass, len(packs) - npass, _fmt_counts(dict(counts))))
    return 0


def _task_view(results_dir, by_agent=True):
    """依題視圖:(bench, task[, agent]) → (overall, class, metrics 判定字串),
    同題取最新 result.json(= 最終落盤態;重驗 / 多回合不重複計題)。
    ts 只到秒,同秒連跑以 result.json 的 mtime 定序。"""
    view = {}
    for rj in glob.glob(os.path.join(results_dir, '*', '*', '*', '*', 'result.json')):
        try:
            with open(rj) as f:
                r = json.load(f)
        except (OSError, ValueError):
            continue
        cls = r.get('class') or classify_result(r, os.path.dirname(rj))
        key = (r['bench'], r['task']) + ((r['agent'],) if by_agent else ())
        rank = (os.path.getmtime(rj), r['ts'])
        if key not in view or rank > view[key][0]:
            view[key] = (rank, r['overall'], cls,
                         ','.join('%s=%s' % (m['name'], m['verdict']) for m in r['metrics']))
    return view


def cmd_diff(a):
    """SL4 A/B:舊 vs 新兩個 results 目錄的依題分數逐題 diff。
    rc 0 = 無 PASS→FAIL(零差或只有改進);rc 1 = 有 PASS→FAIL(迴歸警報)。"""
    old, new = _task_view(os.path.abspath(a.old), by_agent=False), \
        _task_view(os.path.abspath(a.new), by_agent=False)
    changed, regress, improve = [], [], []
    for key in sorted(set(old) | set(new)):
        x, y = old.get(key), new.get(key)
        if x is None or y is None:
            changed.append((key, '(無)' if x is None else '%s/%s' % (x[1], x[2]),
                            '(無)' if y is None else '%s/%s' % (y[1], y[2])))
            continue
        if (x[1], x[2], x[3]) == (y[1], y[2], y[3]):
            continue
        changed.append((key, '%s/%s' % (x[1], x[2]), '%s/%s' % (y[1], y[2])))
        if x[1] == 'PASS' and y[1] != 'PASS':
            regress.append(key)
        elif x[1] != 'PASS' and y[1] == 'PASS':
            improve.append(key)
    _safe_print('| bench | task | 舊(%s)| 新(%s)|' % (a.old, a.new))
    _safe_print('|---|---|---|---|')
    for key, o, n in changed[:200]:
        _safe_print('| %s | %s | %s | %s |' % (key + (o, n)))
    if len(changed) > 200:
        _safe_print('| … |另有 %d 題 | | |' % (len(changed) - 200))
    _safe_print('\n%d 題共同 / diff %d 題:PASS→FAIL %d(迴歸警報)、FAIL→PASS %d(改進)、'
                '單邊缺題或 class/metrics 變動 %d' % (
                    len(set(old) & set(new)), len(changed), len(regress), len(improve),
                    len(changed) - len(regress) - len(improve)))
    return 1 if regress else 0


def cmd_report(a):
    results_dir = os.path.abspath(a.results)
    runs = []
    for rj in sorted(glob.glob(os.path.join(results_dir, '*', '*', '*', '*', 'result.json'))):
        with open(rj) as f:
            r = json.load(f)
        cls = r.get('class') or classify_result(r, os.path.dirname(rj))
        runs.append((r['bench'], r['task'], r['agent'], r['ts'], r['overall'], cls,
                     r['budget']['wall'],
                     ','.join('%s=%s' % (m['name'], m['verdict']) for m in r['metrics'])))
    # 每次_verify 一列(重驗 / 多回合各自計)
    _safe_print('| bench | task | agent | ts | overall | class | wall(s) | metrics |')
    _safe_print('|---|---|---|---|---|---|---|---|')
    for row in runs:
        _safe_print('| %s | %s | %s | %s | **%s** | %s | %s | %s |' % row)
    npass = sum(1 for r in runs if r[4] == 'PASS')
    _safe_print('\n%d run:%d PASS / %d FAIL' % (len(runs), npass, len(runs) - npass))
    counts = {c: 0 for c in FAIL_CLASSES}
    for row in runs:
        if row[5] in counts:
            counts[row[5]] += 1
    _safe_print('\n### class 分布(五桶;每次 run 計)')
    _safe_print('| class | count |')
    _safe_print('|---|---|')
    for c in FAIL_CLASSES:
        _safe_print('| %s | %d |' % (c, counts[c]))
    # 依題分數(SL5 計分視圖):重驗 / 多回合的 result.json 不重複計題
    view = _task_view(results_dir)
    _safe_print('\n### 依題分數(每 bench/task/agent 取最新 = 最終落盤態;'
                'harness-error > 0 不得宣稱能力分數)')
    _safe_print('| bench | task | agent | overall | class | metrics |')
    _safe_print('|---|---|---|---|---|---|')
    for key in sorted(view):
        _safe_print('| %s | %s | %s | **%s** | %s | %s |' % (key + view[key][1:]))
    n, p = len(view), sum(1 for v in view.values() if v[1] == 'PASS')
    lcount = collections.Counter(v[2] for v in view.values())
    _safe_print('\n%d 題:%d PASS / %d FAIL|class:%s' % (
        n, p, n - p, _fmt_counts(dict(lcount))))
    if lcount.get('harness-error'):
        _safe_print('⚠ harness-error = %d:此 results 目錄不得宣稱能力分數'
                    '(self-improve-plan-v1 §2)' % lcount['harness-error'])
    return 0


# == AB1b 工具呼叫計數 shim ==================================================
# run 的 agent 子程序 PATH 前面掛一層 shim 目錄(每個工具一支轉呼腳本):呼叫一次
# 記一行到 rundir/calls.log,再 exec PATH 上 shim 之後的真工具。verifier 不經
# shim(只量 agent)。效率指標 = 每輪 calls({tool: n})記進 rounds.json 與 verify
# 的 notes。外部 agent(GLM runner)要計數 = 自行把 shim 目錄掛進其 PATH。
SHIM_TOOLS = ('iverilog', 'vvp', 'verilator', 'yosys', 'sta', 'openroad',
              'ngspice', 'magic', 'netgen', 'klayout')
_SHIM_SCRIPT = r'''#!/usr/bin/env bash
# AB1b 呼叫計數 shim(由 ab.py 生成)— 記一行再轉呼真工具
n="${0##*/}"
if [ -n "${AB_CALLS_LOG:-}" ]; then printf '%s\n' "$n" >> "$AB_CALLS_LOG" 2>/dev/null || :; fi
_p=""
IFS=: read -r -a _dirs <<< "${PATH:-}"
for d in "${_dirs[@]}"; do
    [ -n "$d" ] || continue
    [ "$d" = "${AB_SHIM_DIR:-}" ] && continue
    _p="${_p:+$_p:}$d"
done
PATH="$_p"
export PATH
hash -r 2>/dev/null || :
exec "$n" "$@"
'''


def _make_shim(rundir):
    shim = os.path.join(rundir, 'shim')
    os.makedirs(shim, exist_ok=True)
    for t in SHIM_TOOLS:
        p = os.path.join(shim, t)
        with open(p, 'w') as f:
            f.write(_SHIM_SCRIPT)
        os.chmod(p, 0o755)
    return shim, os.path.join(rundir, 'calls.log')


def _count_calls(calls_log):
    c = collections.Counter()
    if os.path.isfile(calls_log):
        with open(calls_log, errors='replace') as f:
            c.update(ln.strip() for ln in f if ln.strip())
    return dict(sorted(c.items()))


def _fmt_counts(counts):
    return ','.join('%s:%d' % kv for kv in sorted(counts.items())) or '-'


# == harness 回饋通道(agent-in-loop;docs/agent-benchmarks.md §4.6)=============
# 回饋等級(level;記進回饋包表頭與 rounds.json,分數檔必須照 level 標註):
#   outcome — 只回「判定面」:① verifier 腳本自己印的判定行與擷取片段
#            ② cocotb 測例名稱 + 通過/失敗 ③ agent 交付檔案(solution/)的編譯/lint 診斷
#   assert  — outcome + TB 的失敗訊息:cocotb 警示/錯誤級日誌行 + assertion 訊息行
#            (= 自己跑 TB 會看到的失敗輸出;單一巨型測例的題只有這級才可行動)
# 不進回饋的恆定邊界:TB 原始碼、traceback 細節(+ where …)、INFO 級 TB 日誌、
# 私有檔名/識別字 — 白名單保留(default-deny)+ 私有識別字(AB5 同一套)再濾一道;
# 測例名稱去掉模組限定詞(限定詞 = hidden TB 檔名 stem)。
FEEDBACK_LEVELS = ('outcome', 'assert')
FEEDBACK_LEVEL = 'assert'
_FB_MAX_LINE = 300
# 各 verifier 的行政策:verifier = 腳本自印行可信;cocotb = 只取 regression 行 +
# 彙總表 + driver 判定行(TB 日誌走 cocotb logger,格式可辨);tb-print = TB 自己
# printf 的通則面(sim-iverilog)— outcome 級無法辨識是否含期望值 → 只回判定詞
# 與次數,assert 級原文回饋 FAIL 行。未知 verifier 一律走 tb-print。
_FB_POLICY = {
    'cocotb2': 'cocotb',
    'cid007-lint': 'verifier', 'cid007-synth': 'verifier',
    'ngspice-sky130': 'verifier', 'orfs-sky130': 'verifier',
}
_FB_VERDICT = re.compile(
    r'^(?:PASS|FAIL|FAILED|PASSED|HARNESS|CLOSE|OPEN|INVALID_[A-Z_]+:|STRUCT-[A-Z]+'
    r'|wns=\S+\s+drc_ok=)\b')
_FB_EXCERPT = re.compile(r'^\s*\|\s')                 # verifier 擷取的診斷片段
_FB_REGRESSION = re.compile(
    r'^\s*[\d.-]+ns\s+(?:INFO|WARNING|ERROR|CRITICAL)\s+cocotb\.regression\s+\S')
_FB_SUMMARY = re.compile(
    r'^\s*\*\*\s*(?:(?:[A-Za-z_]\w*\.)+[A-Za-z_]\w*\s+(?:PASS|FAIL)\b'
    r'|TESTS=\d+ PASS=\d+ FAIL=\d+ SKIP=\d+)')
_FB_AGENT_DIAG = re.compile(r'^(?:\S*/)?solution/[^\s:]+:\d+(?::\d+)?:\s')   # 編譯器/lint 對交付檔的診斷
_FB_QUALIFIER = re.compile(r'\b(?:[A-Za-z_]\w*\.)+(?=[A-Za-z_]\w*)')
_FB_DRIVER = re.compile(r'^(?:PASS|FAIL) tests=\d+ failures=\d+ errors=\d+$')  # cocotb2 driver 判定行
# cocotb 警示/錯誤級日誌行(gpi 與 regression 的另有一套處理)→ 只取等級 + 訊息,
# logger 名稱不回(可能含私有 test 模組名的截斷形)
_FB_TB_LOG = re.compile(
    r'^\s*[\d.-]+ns\s+(WARNING|ERROR|CRITICAL)\s+(?!gpi\b|cocotb\.regression\b)\S+\s+(.*)$')
_FB_EXC = re.compile(                                     # traceback 末行的 assert 訊息(不含 + where 細節)
    r'^\s*((?:Assertion|TestFailure|Runtime|Timeout|Value|Type|Index|Key)Error):\s+(.*)$')


def _fb_filter_lines(text, policy, rundir, priv, level=FEEDBACK_LEVEL):
    """依政策逐行過濾;回傳 (保留行, tb-print 的 bare 判定詞計數)。
    路徑去掉 rundir 前綴 → solution/… 相對路徑。cocotb 面只留 failed 測例、
    彙總表 FAIL 列與總計、driver 判定行(level=assert 另加 TB 失敗訊息);
    'running' 行只在它是最後一條 regression 行時保留(= 模擬在其中途中止,掛點)。"""
    kept, bare, running = [], collections.Counter(), []
    prefix = rundir.rstrip(os.sep) + os.sep
    for raw in text.splitlines():
        line, is_reg = raw.replace(prefix, '').rstrip(), False
        if len(line) > _FB_MAX_LINE:
            line = line[:_FB_MAX_LINE] + ' …'
        if _FB_AGENT_DIAG.match(line):
            pass                                       # 交付檔診斷:各政策皆保留
        elif policy == 'verifier':
            if not (_FB_VERDICT.search(line) or _FB_EXCERPT.match(line)):
                continue
        elif policy == 'cocotb' and _FB_REGRESSION.match(line):
            head, _sep, tail = line.partition('cocotb.regression')
            tail = _FB_QUALIFIER.sub('', tail.strip())
            if set(tail) <= {'*'} or tail.endswith(' passed'):
                continue
            line = head.strip() + '  ' + tail
            is_reg = True                              # 只剩測例函數名 → 不過私有名過濾
            if tail.startswith('running '):
                running.append(len(kept))
        elif policy == 'cocotb' and _FB_SUMMARY.match(line):
            line = _FB_QUALIFIER.sub('', line.strip())
            is_reg = True
            if re.search(r'\sPASS\s', line):            # 彙總表只留 FAIL 列與 TESTS 總計
                continue
        elif policy == 'cocotb' and _FB_DRIVER.match(line):
            pass
        elif policy == 'cocotb' and level == 'assert' and _FB_TB_LOG.match(line):
            m = _FB_TB_LOG.match(line)
            line = '[%s] %s' % (m.group(1), m.group(2).strip())
        elif policy == 'cocotb' and level == 'assert' and _FB_EXC.match(line):
            m = _FB_EXC.match(line)
            line = m.group(1) + ': ' + m.group(2).strip()
        elif policy == 'tb-print' and level == 'assert' and re.match(r'^FAIL\b', line):
            pass                                       # TB 自印的失敗行(assert 級:原文回饋)
        elif policy == 'tb-print' and re.match(r'^(?:PASS|FAIL)\b', line):
            bare[line.split()[0].rstrip(':')] += 1     # outcome 級 / PASS 行:只留判定詞
            continue
        else:
            continue
        if priv and not is_reg and priv.search(line):
            continue                                   # 私有識別字:防縱深第二道
        kept.append(line)
    if running and running[-1] != len(kept) - 1:
        for i in running:                              # 不是掛點 → 整批不留
            kept[i] = None
    return [ln for ln in kept if ln is not None], bare


def _fb_dedupe(lines):
    """TB 失敗訊息在 sweep 題會每輪重複 → 同文併計(首見保留,尾綴 ×N)。"""
    seen, out = {}, []
    for ln in lines:
        if ln in seen:
            i = seen[ln]
            out[i] = (out[i][0], out[i][1] + 1)
        else:
            seen[ln] = len(out)
            out.append((ln, 1))
    return [ln if n == 1 else '%s  ×%d' % (ln, n) for ln, n in out]


def build_feedback(tp_dir, rundir, max_lines=80, level=FEEDBACK_LEVEL):
    """由 verify run dir(result.json + log-*.txt)產回饋包文字(markdown)。"""
    with open(os.path.join(rundir, 'result.json')) as f:
        r = json.load(f)
    names = _check_pack_names(tp_dir, 8)
    priv = re.compile(r'\b(' + '|'.join(re.escape(n) for n in
                                       sorted(names, key=len, reverse=True)) + r')\b') \
        if names else None
    mets = r.get('metrics', [])
    out = ['# harness 回饋(agentbench feedback;level=%s)' % level,
           '- task: %s(bench %s)' % (r.get('task'), r.get('bench')),
           '- overall: %s  class: %s' % (r.get('overall'), r.get('class') or '-'),
           '- verifier 判定:%s' % ('; '.join('%s=%s(%s)' % (m['name'], m['verdict'], m.get('class'))
                                           for m in mets) or '無')]
    out += ['- validity 未過:%s(沒有符合的檔案)' % v['glob']
            for v in r.get('validity', []) if v.get('verdict') != 'PASS']
    b = r.get('budget', {})
    out += ['- 交付檔:%s' % (', '.join(r.get('solution', [])) or '(無)'),
            '- 驗證 wall:%ss / 預算 %ss' % (b.get('wall'), b.get('seconds_limit')), '']
    for m in mets:
        out.append('## verifier %s — %s(%s)' % (m['name'], m['verdict'], m.get('class')))
        policy = _FB_POLICY.get(m['name'], 'tb-print')
        log = os.path.join(rundir, 'log-%s.txt' % m['name'])
        text = ''
        if os.path.isfile(log):
            with open(log, errors='replace') as f:
                text = f.read()
        err = m.get('error') or ''
        if err.startswith(('verifier 超時', 'verifier 不存在')):
            text += '\nerror: ' + err            # harness 自印訊息(預算終止 / verifier 缺檔)
        elif err:
            text += '\n' + err                   # 其餘 stderr 尾巴照政策過濾
        # 通過的 verifier 只回判定面:TB 在通過的 run 裡仍可能印 ERROR 級訊息(非斷言項),
        # 那不是失敗說明,回給 agent 只是雜訊
        lines, bare = _fb_filter_lines(text, policy, rundir, priv,
                                       level if m['verdict'] != 'PASS' else 'outcome')
        dedup = _fb_dedupe(lines)
        body = ['  ' + ln.strip() for ln in dedup[:max_lines]]
        body += ['  %s ×%d(TB 判定行;細節不回饋)' % (k, v) for k, v in sorted(bare.items())]
        if len(dedup) > max_lines:
            body.append('  …(另有 %d 行未列出)' % (len(dedup) - max_lines))
        out += body or ['  (無可回饋的診斷行 — 僅有判定)']
        out.append('')
    out.append('## 回饋邊界')
    if level == 'assert':
        out.append('- [WARNING]/[ERROR]、AssertionError 與 TB 自印的 FAIL 行 = testbench 對失敗的'
                   '說明(可能含期望值);其餘為判定面:verifier 判定行、測例名稱與通過/失敗、'
                   '你交付檔案的編譯/lint 診斷。')
        out.append('- 不含 testbench 原始碼、traceback 細節、私有檔。')
    else:
        out.append('- 只含判定面:verifier 判定行、測例名稱與通過/失敗、你交付檔案的編譯/lint 診斷。')
        out.append('- 不含 testbench 內容、期望值、私有檔。')
    return '\n'.join(out)


def cmd_feedback(a):
    tp_dir, rundir = os.path.abspath(a.taskpack), os.path.abspath(a.rundir)
    if not os.path.isfile(os.path.join(rundir, 'result.json')):
        _safe_print('feedback FAIL:%s 無 result.json(需為 verify 的 run dir)' % rundir)
        return 1
    text = build_feedback(tp_dir, rundir, a.max_lines, a.level)
    if a.out:
        with open(a.out, 'w') as f:
            f.write(text + '\n')
        _safe_print('feedback: %s(level=%s)' % (a.out, a.level))
    else:
        _safe_print(text)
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


def _find_packs(roots):
    """roots 內的 taskpack 清單:佈局支援兩種 — roots 直指 pack、或
    taskpack/<group>/<pack>/ — walk 到有 task.yaml 的目錄即算 pack,不再下探
    (pack 自含不嵌套)。sweep / check 共用。"""
    packs = []
    for root in roots:
        if os.path.isfile(os.path.join(root, 'task.yaml')):
            packs.append(root)
            continue
        for r, dirs, fs in os.walk(root):
            if 'task.yaml' in fs:
                packs.append(r)
                dirs[:] = []
            else:
                dirs[:] = sorted(d for d in dirs if d not in ('.git', '__pycache__'))
    return sorted(set(packs))


def cmd_check(a):
    packs = _find_packs(a.roots)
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
    r.add_argument('--rounds', type=int, default=1,
                   help='agent-in-loop 回合數(>1:FAIL 時把回饋檔寫進 work/feedback.md 再跑一輪 cmd)')
    r.add_argument('--feedback-level', choices=FEEDBACK_LEVELS, default=FEEDBACK_LEVEL,
                   help='回饋包等級(assert = 判定面 + TB 失敗訊息;outcome = 僅判定面)')
    r.set_defaults(fn=cmd_run)
    f = sub.add_parser('feedback', help='由 verify run dir 產生洩漏受限回饋包')
    f.add_argument('taskpack')
    f.add_argument('rundir')
    f.add_argument('--out', help='寫檔(預設印到 stdout)')
    f.add_argument('--max-lines', type=int, default=80, help='每個 verifier 最多列出幾行診斷')
    f.add_argument('--level', choices=FEEDBACK_LEVELS, default=FEEDBACK_LEVEL,
                   help='回饋等級(assert = 判定面 + TB 失敗訊息;outcome = 僅判定面)')
    f.set_defaults(fn=cmd_feedback)
    p = sub.add_parser('report', help='彙總 results/ → markdown(每次 run + 依題分數)')
    p.add_argument('--results', default=DEFAULT_RESULTS)
    p.set_defaults(fn=cmd_report)
    _repo = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
    _skills = os.path.join(_repo, '.agents', 'skills')
    _packs = os.path.join(os.path.dirname(os.path.abspath(__file__)), 'taskpack')
    s = sub.add_parser('sweep', help='對 roots 內所有 taskpack 逐題跑 run(基線掃描)')
    s.add_argument('--roots', nargs='+', default=[_packs])
    s.add_argument('--cmd', required=True, help='agent 指令(如 stub-copy:見 harness README)')
    s.add_argument('--agent', required=True)
    s.add_argument('--results', default=DEFAULT_RESULTS)
    s.set_defaults(fn=cmd_sweep)
    d = sub.add_parser('diff', help='SL4 A/B:舊 vs 新 results 的依題分數逐題 diff')
    d.add_argument('old')
    d.add_argument('new')
    d.set_defaults(fn=cmd_diff)
    c = sub.add_parser('check', help='AB5 污染檢查:私有題識別字 × skills 零外洩')
    c.add_argument('--roots', nargs='+', default=[_packs])
    c.add_argument('--targets', nargs='+', default=[_skills],
                   help='掃描目標目錄(預設 .agents/skills;§4.4 的「文件」面靠收題把關)')
    c.add_argument('--min-len', type=int, default=8,
                   help='識別字最小長度(濾掉 tb/top 這類通用短名)')
    c.set_defaults(fn=cmd_check)
    a = ap.parse_args(argv)
    return a.fn(a)


if __name__ == '__main__':
    sys.exit(main())
