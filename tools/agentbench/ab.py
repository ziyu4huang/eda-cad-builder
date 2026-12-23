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
#          私有識別字一律不進;cocotb 面另帶「失敗情境」= 失敗點前最後 N 個頂層
#          訊號變化(verifier 落的 VCD;--no-trace 關),可在自己的 TB 重現)
#   report [--results DIR]              (彙總 result.json → markdown 表 + 依題分數)
#   sweep  [--roots DIR...] --cmd 'SHELL CMD' --agent <name> [--results DIR]
#         (= 對所有 taskpack 逐題跑 run — 基線掃描;兩次 sweep 的零差對照 = diff)
#   diff   <results 舊> <results 新>     (= SL4 A/B:依題分數逐題 diff;rc 1 = 有 PASS→FAIL)
#   selfcheck <taskpack> <solution> [--kind K]... [--tb F]... [--deck F] [--budget N] [--log F]
#         (= agent 端自檢 / tool loop:compile / lint / synth 面積 / 自備 TB sim / 公開 spice
#          deck — 不含隱藏 TB 資訊;每次呼叫記一行到 --log,達 --budget 即拒)
#   check  [--roots DIR...] [--targets DIR...] [--min-len N]
#         (= AB5 污染檢查:taskpack 私有題識別字(hidden 清單/private 樹的檔名
#            與 verilog module 名)不得出現在 skills 等掃描目標)
# 退出碼:verify/run = overall PASS 才 0;平台不支援的 SKIP(不計分;verifier / agent 都不跑)= 3;
#         feedback = 產生成力才 0;report/sweep 恆 0
# (sweep 無 pack = 1);diff = 有 PASS→FAIL 才 1;check = 零外洩才 0;selfcheck = 全乾淨才 0
# (預算用盡 / 參數不合法 = 2)
# (掃描面破損 — 無 pack / 無識別字 / 無掃描目標 — 一律視 FAIL,不靜默放行)。
# task.yaml 可選 `platforms: [linux, …]`:題目只在列出的平台計分(量測隨平台數值而變的題);
# 其他平台 = SKIP(--allow-platform 可強制評分,只供自檢)。
import argparse
import collections
import glob
import gzip
import json
import os
import re
import shutil
import signal
import subprocess
import sys
import tempfile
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

# 平台閘:task.yaml `platforms: [linux, …]`(sys.platform 名;省略 = 任何平台)。題目在非支援
# 平台 = SKIP(overall 'SKIP'、class 'platform';不計分 — verifier 與 agent 都不跑)。用於量測
# 結果隨平台數值而變的題(例:類比簽核的邊際 MC 檢查,官方數字定義在 Linux/glibc)。
# verify/run/sweep 遇 SKIP 回 rc 3;--allow-platform(或 env AB_ALLOW_PLATFORM=1)強制照常
# 評分 — 只供產生器自檢 / 明知後果的對照實驗,分數檔必須標明。
SKIP_CLASS = 'platform'
RC_SKIP = 3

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
    # FAIL orfs-tune objective= … = flow 跑完、指標未達(orfs-tune);invalid-config / 範圍外另歸 validity
    if re.search(r'^(?:FAIL checks=|FAIL gates=|FAIL:|FAIL orfs-tune (?:objective=|flow-incomplete)|wns=\S+ drc_ok=)', txt, re.M):
        return 'tb-fail'
    # verifier 內置結構/白名單閘拒收(agent 交付不合契約)
    if re.search(r'^(?:INVALID_CONFIG:|INVALID_NETLIST:|FAIL orfs-tune invalid-config)', txt, re.M):
        return 'validity'
    return 'harness-error'


def classify_result(r, rundir=None):
    """依 docs/self-improve-plan-v1.md §2 推導 task 級失敗分類(五桶 + pass;另:平台略過)。
    優先序:平台略過 > validity > timeout > pass > 首個 FAIL verifier 的 log 判讀 > harness-error。"""
    if r.get('overall') == 'SKIP':
        return SKIP_CLASS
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


def _this_platform():
    return 'linux' if sys.platform.startswith('linux') else sys.platform


def platform_block(tp, allow_platform=False):
    """task.yaml 的平台閘:回 (是否照常評分, 略過原因)。
    allow_platform(--allow-platform)或 env AB_ALLOW_PLATFORM=1 = 強制照常評分。"""
    want = tp.get('platforms') or []
    if not want:
        return False, None
    here = _this_platform()
    if here in want or allow_platform or os.environ.get('AB_ALLOW_PLATFORM') == '1':
        return False, None
    return True, 'platform 不支援:題目限定 %s、本機 %s' % ('/'.join(want), here)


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


def _metric_str(metrics):
    """metrics 判定字串(report / 依題視圖 / diff 共用);有 metric 層數值者附在後
    (name=PASS:0.6 unit)。"""
    parts = []
    for m in metrics:
        s = '%s=%s' % (m['name'], m['verdict'])
        if isinstance(m.get('value'), (int, float)):
            s += ':%g %s' % (m['value'], m.get('unit') or '')
        parts.append(s)
    return ','.join(parts)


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
        # metric 層(契約 v2 §4.5 第 1 點):verifier「可選」寫 JSON
        # {value, unit, higher_is_better, detail} → 併進該 metric;不影響閘(overall)
        metric_f = os.path.join(rundir, 'metric-%s.json' % v['name'])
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
            # 固定依賴源(cocotb2):絕對路徑 — verifier 的 cwd 是 rundir,相對路徑會
            # `cp: … No such file`(sweep 帶相對 --roots 時實證 3 題誤判 harness-error)
            'AB_SRCS': ' '.join(os.path.abspath(os.path.join(tp_dir, s)) for s in
                                v.get('srcs', '').split()),
            'AB_PLUSARGS': v.get('plusargs', ''),    # "NAME LO HI" 向量 sweep(cocotb2)
            'AB_PORTS': v.get('ports', ''),          # 埠面清單(ngspice-sky130 結構閘)
            'AB_METRIC': metric_f,                   # metric 層 JSON 輸出路徑(verifier 可選寫)
        })
        if TRACE and _FB_POLICY.get(v['name']) == 'cocotb':     # 失敗情境的追蹤面(見 _fb_trace_context)
            trace_dir = os.path.join(rundir, 'trace-%s' % v['name'])
            os.makedirs(trace_dir, exist_ok=True)
            env['AB_TRACE_DIR'] = trace_dir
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
        if os.path.isfile(metric_f):                 # 不過閘也記(部分給分 = 診斷面)
            try:
                with open(metric_f) as f:
                    mv = json.load(f)
                m.update({k: mv[k] for k in ('value', 'unit', 'higher_is_better') if k in mv})
                if isinstance(mv.get('detail'), dict):
                    m['detail'] = mv['detail']
            except (OSError, ValueError):
                m['error'] = (m['error'] or '') + ' metric 檔無法解析'
        m['class'] = _classify_metric(m, rundir)
        metrics.append(m)
        if verdict == 'FAIL':
            break   # 有效性先於分數:第一個 FAIL 即停(不浪費預算)
    return metrics, round(time.time() - wall0, 2)


def _verify_pipeline(tp_dir, tp, solution, agent, results_dir, notes=None, allow_platform=False):
    bench, task = tp['bench'], tp['task']
    # 秒級時間戳 + 亂數後綴:同秒連跑(selftest 的 good→bad)不撞目錄
    ts = time.strftime('%Y%m%d-%H%M%S') + '-' + os.urandom(2).hex()
    rundir = os.path.join(results_dir, bench, task, agent, ts)
    os.makedirs(rundir, exist_ok=True)
    budget = int(tp.get('budget', {}).get('seconds', 300))

    # 平台閘先於一切:題目限定的平台不含本機 → SKIP(不複製交付、不跑 verifier、不計分)
    blocked, why = platform_block(tp, allow_platform)
    if blocked:
        result = {
            'task': task, 'bench': bench, 'agent': agent, 'ts': ts,
            'profile': tp.get('profile', 'core'), 'overall': 'SKIP', 'class': SKIP_CLASS,
            'validity': [], 'metrics': [],
            'budget': {'seconds_limit': budget, 'wall': 0.0}, 'solution': [],
            'git': git_sha(), 'notes': notes, 'skip': why,
        }
        with open(os.path.join(rundir, 'result.json'), 'w') as f:
            json.dump(result, f, ensure_ascii=False, indent=2)
        _safe_print('%s/%s/%s: SKIP(%s)' % (bench, task, agent, why))
        _safe_print('run dir: %s' % rundir)
        return RC_SKIP, rundir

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
    sol = os.path.abspath(a.solution)
    if not os.path.exists(sol):   # 呼叫端給錯路徑 = 用法錯,不是 agent 的 validity FAIL
        _safe_print('verify:solution 路徑不存在:%s(空交付請給一個空目錄)' % sol)
        return 2
    rc, _rundir = _verify_pipeline(tp_dir, tp, sol, a.agent, os.path.abspath(a.results), a.notes,
                                   getattr(a, 'allow_platform', False))
    return rc


def _run_agent(tp_dir, tp, cmd, agent, results_dir, rounds=1, feedback_level=None,
               allow_platform=False):
    """跑一題的 agent(rounds 迴圈)+ verify;回 (rc, rundir)。run / sweep 共用。"""
    feedback_level = feedback_level or FEEDBACK_LEVEL   # 定義在本函式之後 → 不放在預設值
    ts = time.strftime('%Y%m%d-%H%M%S') + '-' + os.urandom(2).hex()
    rundir = os.path.join(results_dir, tp['bench'], tp['task'], agent, ts)
    # 平台閘:非支援平台連 agent 都不跑(不花預算)— rounds.json 記 final = SKIP 供 sweep 計數
    blocked, why = platform_block(tp, allow_platform)
    if blocked:
        os.makedirs(rundir, exist_ok=True)
        _safe_print('%s/%s/%s: SKIP(%s;agent 未執行)' % (tp['bench'], tp['task'], agent, why))
        final = {'round': 0, 'rc': 'skip', 'agent_wall': 0.0, 'calls': {},
                 'verify_rundir': '.', 'overall': 'SKIP', 'class': SKIP_CLASS}
        with open(os.path.join(rundir, 'rounds.json'), 'w') as f:
            json.dump({'task': tp['task'], 'bench': tp['bench'], 'agent': agent,
                       'rounds': [final], 'feedback_level': feedback_level, 'final': final},
                      f, ensure_ascii=False, indent=2)
        with open(os.path.join(rundir, 'result.json'), 'w') as f:
            json.dump({'task': tp['task'], 'bench': tp['bench'], 'agent': agent, 'ts': ts,
                       'profile': tp.get('profile', 'core'), 'overall': 'SKIP', 'class': SKIP_CLASS,
                       'validity': [], 'metrics': [], 'budget': {'seconds_limit': 0, 'wall': 0.0},
                       'solution': [], 'git': git_sha(), 'notes': None, 'skip': why},
                      f, ensure_ascii=False, indent=2)
        return RC_SKIP, rundir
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
                cmd, rnd, rounds, rc_note, _fmt_counts(calls)),
            allow_platform=allow_platform)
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
                             a.rounds, a.feedback_level, getattr(a, 'allow_platform', False))
    return rc


def cmd_sweep(a):
    """對 roots 內所有 taskpack 逐題跑 run(同一 --cmd / --agent)= 基線掃描。
    逐題 FAIL 不中斷(掃描面要完整);結尾一行依題分數 + class 分布。
    平台閘略過的題(SKIP)另計,不進 PASS/FAIL。兩次 sweep 的零差對照 = `diff`。"""
    packs = _find_packs(a.roots)
    if not packs:
        _safe_print('sweep FAIL:roots 內找不到任何 taskpack(%s)' % ', '.join(a.roots))
        return 1
    results_dir, counts = os.path.abspath(a.results), collections.Counter()
    npass = nskip = 0
    for tp_dir in packs:
        tp = load_yaml(os.path.join(tp_dir, 'task.yaml'))
        rc, rundir = _run_agent(tp_dir, tp, a.cmd, a.agent, results_dir,
                                allow_platform=getattr(a, 'allow_platform', False))
        with open(os.path.join(rundir, 'rounds.json')) as f:
            final = json.load(f)['final']
        counts[final['class']] += 1
        npass += final['overall'] == 'PASS'
        nskip += final['overall'] == 'SKIP'
    nfail = len(packs) - npass - nskip
    _safe_print('\nsweep %s:%d 題:%d PASS / %d FAIL%s|class:%s' % (
        a.agent, len(packs), npass, nfail, ' / %d SKIP(platform)' % nskip if nskip else '',
        _fmt_counts(dict(counts))))
    return 0


def _task_view(results_dir, by_agent=True):
    """依題視圖:(bench, task[, agent]) → (overall, class, metrics 判定字串, metric 數值),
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
            view[key] = (rank, r['overall'], cls, _metric_str(r['metrics']),
                         {m['name']: m['value'] for m in r['metrics']
                          if isinstance(m.get('value'), (int, float))})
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
        if x[1] == 'PASS' and y[1] not in ('PASS', 'SKIP'):     # SKIP(平台略過)= 沒評分,不是迴歸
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
                     r['budget']['wall'], _metric_str(r['metrics'])))
    # 每次_verify 一列(重驗 / 多回合各自計)
    _safe_print('| bench | task | agent | ts | overall | class | wall(s) | metrics |')
    _safe_print('|---|---|---|---|---|---|---|---|')
    for row in runs:
        _safe_print('| %s | %s | %s | %s | **%s** | %s | %s | %s |' % row)
    npass = sum(1 for r in runs if r[4] == 'PASS')
    nskip = sum(1 for r in runs if r[4] == 'SKIP')
    _safe_print('\n%d run:%d PASS / %d FAIL%s' % (
        len(runs), npass, len(runs) - npass - nskip,
        ' / %d SKIP(platform)' % nskip if nskip else ''))
    counts = {c: 0 for c in FAIL_CLASSES}
    for row in runs:
        if row[5] in counts:
            counts[row[5]] += 1
    _safe_print('\n### class 分布(五桶;每次 run 計;平台略過不計)')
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
        _safe_print('| %s | %s | %s | **%s** | %s | %s |' % (key + view[key][1:4]))
    scored = {k: v for k, v in view.items() if v[1] != 'SKIP'}
    n, s = len(scored), len(view) - len(scored)
    p = sum(1 for v in scored.values() if v[1] == 'PASS')
    lcount = collections.Counter(v[2] for v in scored.values())
    _safe_print('\n%d 題%s:%d PASS / %d FAIL|class:%s' % (
        n, '(另 %d 題平台略過,不計分)' % s if s else '', p, n - p, _fmt_counts(dict(lcount))))
    if lcount.get('harness-error'):
        _safe_print('⚠ harness-error = %d:此 results 目錄不得宣稱能力分數'
                    '(self-improve-plan-v1 §2)' % lcount['harness-error'])
    # metric 層平均(契約 v2 §4.5 第 1 點):不過閘也計 = 部分給分 / SpecScore 面;
    # 與 gate 通過率分欄,不混寫
    agg = collections.defaultdict(list)
    for (bench, _task, agent), v in view.items():       # 按 (bench, agent) 分 — 不同 agent 不混
        for name, val in v[4].items():
            agg[(bench, agent, name)].append(val)
    if agg:
        _safe_print('\n### metric 層平均(依題最新;不過閘也計 — 診斷用,非 pass)')
        _safe_print('| bench | agent | verifier | n | mean |')
        _safe_print('|---|---|---|---|---|')
        for (bench, agent, name), vals in sorted(agg.items()):
            _safe_print('| %s | %s | %s | %d | %.4f |' % (
                bench, agent, name, len(vals), sum(vals) / len(vals)))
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
# adb(ngspice-sky130;2026-12-17 ADB scaling)= 只回 verifier 自印的最終判定行
# (PASS/FAIL checks=k/n partial=x、HARNESS)與官方結構閘對「交付檔」的違規行
# (= agent 在官方環境自己跑得到 checker 的等價資訊);**官方 verify 的
# PASSED/FAILED <check>: <message> 行各級皆不回** — 隱藏檢查名 + PVT/corner 參數,
# 官方 agent 看不到(hidden bench 面不得因回饋通道外洩)。
_FB_POLICY = {
    'cocotb2': 'cocotb',
    'cid007-lint': 'verifier', 'cid007-synth': 'verifier',
    'ngspice-sky130': 'adb', 'orfs-sky130': 'verifier', 'orfs-tune': 'verifier',
    'rtlbenchls': 'verifier',          # 判定行 + 對交付檔的結構違規(同 orfs-sky130 政策)
}
_FB_ADB_FINAL = re.compile(r'^(?:PASS checks=|FAIL checks=|FAIL struct-gate|HARNESS\b|INVALID_NETLIST:)')
_FB_ADB_STRUCT = re.compile(r'^solution/[^\s:]+:(?:\d+:)?\s')       # 官方 checker 對交付檔的輸出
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
        elif policy == 'adb':
            if not (_FB_ADB_FINAL.match(line) or _FB_ADB_STRUCT.match(line)):
                continue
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


# == 失敗情境(SL5-b ③:回饋帶可重現的失敗情境)==================================
# assert 級只給「第一個失敗點的訊息」→ agent 修完之後的行為仍是盲測(toolloop-1/2 的
# FAIL 題幾乎都自帶「隱藏 TB 看不到」的殘留風險)。cocotb 面:verifier 開 AB_TRACE_DIR
# 時每次模擬落一份 VCD($dumpvars(1, <top>) = 交付設計頂層訊號:埠 + 頂層內部訊號),
# log 以 AB-TRACE-BEGIN/END 標記行分段;這裡對每個失敗測例取「失敗時刻前最後 N 個
# 變化點」= agent 可在自己 TB 重現的刺激面。邊界:輸入 = TB 給的刺激、輸出 = 它
# 自己這一版的輸出、訊號名 = 它自己的識別字;不含 TB 原始碼 / 私有名 / 期望值
# (期望值仍只在 assertion 訊息裡)。outcome 級不回;verifier PASS 不回。
TRACE = True                        # verify/run/sweep 的 --no-trace 關閉(落盤量對照用)
TRACE_CHANGES = 24                  # 每個失敗測例回的最後 N 個變化點
TRACE_MAX_TESTS = 3                 # 最多回幾個失敗測例的情境
_FB_TRACE_BEGIN = re.compile(r'^AB-TRACE-BEGIN (\S+)')
_FB_TRACE_END = re.compile(r'^AB-TRACE-END ')
_FB_FAIL_TIME = re.compile(
    r'^\s*([\d.]+)\s*(fs|ps|ns|us|ms|s)\s+(?:INFO|WARNING|ERROR|CRITICAL)\s+cocotb\.regression\s+'
    r'(\S+)\s+(?:FAIL|failed)\s*$')
_T_NS = {'fs': 1e-6, 'ps': 1e-3, 'ns': 1.0, 'us': 1e3, 'ms': 1e6, 's': 1e9}
_VCD_TIMESCALE = re.compile(r'^\s*([\d.]+)\s*([fpmun]?s)\b')


def _vcd_top_scope(path, top):
    """讀 VCD,只取名為 top 的 module scope → (ns_per_unit, vars{id: (name, width)},
    changes[(t_units, {id: value})])。changes 含 #0 的 $dumpvars 初值。"""
    unit_ns, variables, changes = None, {}, []
    in_top, want_ts, cur = False, False, None
    opener = gzip.open if path.endswith('.gz') else open      # verifier 對 > 1 MiB 的 VCD 存 .gz
    with opener(path, 'rt', errors='replace') as f:
        for raw in f:
            ln = raw.rstrip()
            if want_ts:
                m = _VCD_TIMESCALE.match(ln)
                if m:
                    unit_ns = float(m.group(1)) * _T_NS[m.group(2)]
                want_ts = False
                continue
            if ln.startswith('$timescale'):
                m = _VCD_TIMESCALE.match(ln[len('$timescale'):])   # 單行式 `$timescale 1ns $end`
                if m:
                    unit_ns = float(m.group(1)) * _T_NS[m.group(2)]
                else:
                    want_ts = True                               # iverilog 式:數值在下一行
            elif ln.startswith('$scope'):
                p = ln.split()
                in_top = len(p) >= 3 and p[1] == 'module' and p[2] == top
            elif ln.startswith('$upscope'):
                in_top = False
            elif ln.startswith('$var'):
                p = ln.split()
                if in_top and len(p) >= 5:
                    variables[p[3]] = (p[4], int(p[2]))
            elif ln.startswith('#'):
                cur = {}
                changes.append((int(ln[1:]), cur))
            elif ln.startswith('$'):
                continue
            elif cur is not None and ln:
                if ln[0] in '01xzXZ':
                    ident = ln[1:]
                    if ident in variables:
                        cur[ident] = ln[0].lower()
                elif ln[0] in 'bB':
                    val, _sep, ident = ln[1:].partition(' ')
                    if ident in variables:
                        cur[ident] = val.lower()
    return unit_ns, variables, changes


def _trace_fmt(width, val):
    if width <= 1:
        return val
    if 'x' in val or 'z' in val:
        return '0b' + val
    return '0x%0*x' % ((width + 3) // 4, int(val, 2))


def _trace_t(ns):
    """時間行的單位:≥ 1 ms 用 ms、≥ 1 µs 用 µs、其餘 ns(碼錶題的 1 Hz 時脈一輪 = 1e8 ns)。"""
    if ns >= 1e6:
        return '%.2fms' % (ns / 1e6)
    if ns >= 1e3:
        return '%.2fus' % (ns / 1e3)
    return '%.2fns' % ns


def _fb_trace_context(text, rundir, top, max_lines, priv):
    """assert 級:cocotb 面每個失敗測例的「失敗點前最後 N 個變化點」。回 markdown 行。"""
    cur_trace, fails = None, []
    for raw in text.splitlines():
        m = _FB_TRACE_BEGIN.match(raw)
        if m:
            cur_trace = None if m.group(1) == '-' else m.group(1)
            continue
        if _FB_TRACE_END.match(raw):
            cur_trace = None
            continue
        m = _FB_FAIL_TIME.match(raw)
        if m and cur_trace and len(fails) < TRACE_MAX_TESTS:
            fails.append((float(m.group(1)) * _T_NS[m.group(2)], m.group(3), cur_trace))
    if not fails or not top:
        return []
    out = ['## 失敗情境(模擬追蹤:交付設計頂層訊號在失敗點前的變化 — 可在你自己的 TB 重現的刺激)',
           '- 輸入 = TB 給的刺激、輸出 = 你這一版的輸出;時間 ns;向量 = 十六進位'
           '(寬度見訊號宣告;含 x/z 者給 0b 原值)']
    cache, budget = {}, max(8, max_lines // len(fails))
    for t_fail, name, path in fails:
        # 標題 = 測例名(去模組限定詞,同 regression 行的處理)→ 不過私有名過濾(與該行同一規則)
        out.append('### %s @%s' % (_FB_QUALIFIER.sub('', name), _trace_t(t_fail)))
        if not os.path.isfile(path):
            out.append('- (無追蹤檔)')
            continue
        if path not in cache:
            cache[path] = _vcd_top_scope(path, top)
        unit_ns, variables, changes = cache[path]
        if not unit_ns or not changes:
            out.append('- (追蹤檔無頂層 %s 的訊號)' % top)
            continue
        order = {k: i for i, k in enumerate(variables)}       # 同一時刻多訊號 → 依宣告序
        idx = -1
        for i, (t, _c) in enumerate(changes):
            if t * unit_ns <= t_fail + 1e-9:
                idx = i
            else:
                break
        start = max(0, idx - TRACE_CHANGES + 1)
        state = {}
        for _t, c in changes[:start]:
            state.update(c)
        # 基準 = 窗口起點前每個訊號的最後值(沒在窗口內變的訊號也要有值才重現得了)
        base = ['%s=%s' % (variables[k][0], _trace_fmt(variables[k][1], v))
                for k, v in state.items()]
        if base:
            out.append('  基準 @%s:%s' % (_trace_t(changes[start][0] * unit_ns), ' '.join(base)))
        lines = []
        for t, c in changes[start:idx + 1]:
            if c:
                lines.append('  @%s  %s' % (_trace_t(t * unit_ns), ' '.join(
                    '%s=%s' % (variables[k][0], _trace_fmt(variables[k][1], c[k])) for k in sorted(c, key=order.get))))
        if len(lines) > budget - 1:
            lines = lines[-(budget - 1):]
        out += lines or ['  (失敗點前無訊號變化)']
    out.append('')
    return [ln for ln in out if ln.startswith('### ') or not (priv and priv.search(ln))]


def build_feedback(tp_dir, rundir, max_lines=80, level=FEEDBACK_LEVEL):
    """由 verify run dir(result.json + log-*.txt)產回饋包文字(markdown)。"""
    with open(os.path.join(rundir, 'result.json')) as f:
        r = json.load(f)
    tp = load_yaml(os.path.join(tp_dir, 'task.yaml'))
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
    ctx = []                       # 本次回饋是否帶了失敗情境(邊界說明只在有帶時列)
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
        if policy == 'cocotb' and level == 'assert' and m['verdict'] != 'PASS':
            top = next((v.get('top') for v in tp.get('verifiers', []) if v.get('name') == m['name']), None)
            ctx = _fb_trace_context(text, rundir, top, max_lines, priv)
            out += ctx
        out.append('')
    out.append('## 回饋邊界')
    if level == 'assert':
        out.append('- [WARNING]/[ERROR]、AssertionError 與 TB 自印的 FAIL 行 = testbench 對失敗的'
                   '說明(可能含期望值);其餘為判定面:verifier 判定行、測例名稱與通過/失敗、'
                   '你交付檔案的編譯/lint 診斷。')
        if ctx:
            out.append('- 失敗情境 = 模擬追蹤擷取的頂層訊號變化(輸入刺激 + 你的輸出),可在自己的 TB 重現。')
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
    with open(os.path.join(rundir, 'result.json')) as f:
        if json.load(f).get('overall') == 'SKIP':     # 平台略過 = 沒評分,沒有可回饋的判定
            _safe_print('feedback SKIP:此 run 為平台略過(未評分)')
            return 1
    text = build_feedback(tp_dir, rundir, a.max_lines, a.level)
    if a.out:
        with open(a.out, 'w') as f:
            f.write(text + '\n')
        _safe_print('feedback: %s(level=%s)' % (a.out, a.level))
    else:
        _safe_print(text)
    return 0


# == agent 端自檢(tool loop;SL5-b ①)===========================================
# agent 在一輪內自己跑的檢查面 — 只含「不需要隱藏 TB」的資訊:
#   compile  iverilog 純編譯(交付檔 + 固定依賴;無 TB)→ 語法 / 寬度 / 宣告錯
#   lint     題目有 cid007-lint 閘時:同一條 verilator 指令(私有 waiver 不外露)
#   synth    題目有 cid007-synth 閘時:同一份官方 synth.tcl 的判定數字 + 通用流的
#            逐細胞型別統計(哪類細胞多 = 面積從哪來;數字僅供定位,判定以上述為準)
#   sim      agent 自備 TB(iverilog + vvp;60s 上限)
#   spice    public/starter/testbench 的公開 deck 或 agent 自備 deck(路徑代換後 ngspice)
# 私有 TB 的 verifier(cocotb2 / ngspice-sky130 / orfs-sky130)一律不跑 — 隱藏 TB
# 資訊只經 feedback 通道。輸出行都過 feedback 的白名單 + 私有識別字過濾。
# 每次呼叫記一行 JSON 到 --log;累計達 --budget 即拒(呼叫預算 = AB1b 的 agent 端計數)。
SC_KINDS = ('compile', 'lint', 'synth', 'sim', 'spice')
SC_GATE = {'lint': 'cid007-lint', 'synth': 'cid007-synth'}   # 同名閘才提供;TB 類閘一律不跑
SC_SIM_SECONDS = 60
SC_SPICE_SECONDS = 600
SC_MAX_LINES = 120
_SC_YOSYS_STAT = re.compile(r'^=== (.+?) ===\s*$')
_SC_ROW = re.compile(r'^\s+(\d+)\s+(.+?)\s*$')
_SC_STAT_KEYS = frozenset((    # stat 的統計鍵(緊湊格式 `N <鍵>`);其餘行 = 細胞型別 / 子模組
    'wires', 'wire bits', 'public wires', 'public wire bits', 'ports', 'port bits', 'cells',
    'memories', 'memory bits', 'processes', 'submodules'))
_SC_PDK_LIBS = ('share/pdk/sky130/sky130A/libs.tech/combined/continuous/sky130.lib.spice',
                'share/pdk/sky130/sky130A/libs.tech/ngspice/sky130.lib.spice')


def _stage_tool(name):
    p = os.path.join(REPO, 'output', 'stage', 'bin', name)
    return p if os.path.isfile(p) else name


def _priv_re(tp_dir, min_len=8):
    """私有識別字 regex(AB5 同一套;_check_pack_names 無名單時回 None)。"""
    names = _check_pack_names(tp_dir, min_len)
    if not names:
        return None
    return re.compile(r'\b(' + '|'.join(re.escape(n) for n in
                                       sorted(names, key=len, reverse=True)) + r')\b')


def _sc_run(cmd, cwd, timeout, env=None):
    """跑一個工具;回 (rc, 合併輸出);超時 = 行程群組終止、rc 124。"""
    proc = subprocess.Popen(cmd, cwd=cwd, env=env, stdout=subprocess.PIPE,
                            stderr=subprocess.STDOUT, text=True, start_new_session=True)
    try:
        out, _ = proc.communicate(timeout=timeout)
        return proc.returncode, out
    except subprocess.TimeoutExpired:
        _kill_process_group(proc)
        try:
            out, _ = proc.communicate(timeout=10)
        except Exception:
            out = ''
        return 124, (out or '') + '\n[timeout] 超過 %ss,已終止' % timeout


def _sc_lines(text, priv, tail=SC_MAX_LINES):
    """輸出 → 去空白行、截長、去私有識別字;超過 tail 行只留尾段(模擬輸出的結論在尾)。"""
    lines = []
    for raw in text.splitlines():
        ln = raw.rstrip()
        if not ln.strip():
            continue
        if len(ln) > _FB_MAX_LINE:
            ln = ln[:_FB_MAX_LINE] + ' …'
        if priv and priv.search(ln):
            continue
        lines.append(ln)
    if len(lines) > tail:
        return ['…(前 %d 行省略)' % (len(lines) - tail)] + lines[-tail:]
    return lines


def _sc_files(tp_dir, tp, rundir):
    """交付檔(已複製進 rundir/solution)+ 固定依賴(公開檔,複製進 rundir/deps;
    同名 = 依賴不覆蓋交付)→ 相對 rundir 的路徑清單。dut glob 取第一個 verifier。"""
    vs = tp.get('verifiers', [])
    pat = vs[0]['dut'] if vs else 'solution/*'
    duts = [os.path.relpath(p, rundir) for p in sorted(glob.glob(os.path.join(rundir, pat), recursive=True))
            if os.path.isfile(p)]
    deps, have = [], {os.path.basename(p) for p in duts}
    for v in vs:
        for s in v.get('srcs', '').split():
            src = os.path.join(tp_dir, s)
            base = os.path.basename(src)
            if os.path.isfile(src) and base not in have:
                os.makedirs(os.path.join(rundir, 'deps'), exist_ok=True)
                shutil.copy2(src, os.path.join(rundir, 'deps', base))
                deps.append('deps/' + base)
                have.add(base)
    return duts, deps


def _sc_compile(rundir, files):
    """iverilog 純編譯(不指定 top:未被例化的模組都是 root → 上層模組也會展開,
     階層 / 埠面錯才抓得到)。"""
    if not files:
        return 1, ['(solution/ 無交付檔)']
    rc, out = _sc_run([_stage_tool('iverilog'), '-g2012', '-o', 'sc-compile.out'] + files,
                      rundir, 120)
    return rc, _sc_lines(out, None)


def _sc_gate(tp_dir, tp, rundir, kind, priv):
    """題目的 lint / synth 閘原樣跑一次;回 (verdict, 過濾後診斷行)。無此閘 = (None, 說明)。"""
    name = SC_GATE[kind]
    tp2 = dict(tp)
    tp2['verifiers'] = [v for v in tp.get('verifiers', []) if v['name'] == name]
    if not tp2['verifiers']:
        return None, ['(題目無 %s 閘 — 不適用)' % name]
    budget = int(tp.get('budget', {}).get('seconds', 300))
    metrics, _wall = _run_verifiers(tp_dir, tp2, rundir, budget)
    m = metrics[0]
    log = os.path.join(rundir, 'log-%s.txt' % name)
    text = ''
    if os.path.isfile(log):
        with open(log, errors='replace') as f:
            text = f.read()
    if m.get('error'):
        text += '\n' + m['error']
    lines, _bare = _fb_filter_lines(text, 'verifier', rundir, priv, FEEDBACK_LEVEL)
    return m['verdict'], lines or ['(無可回饋的診斷行 — 僅有判定)']


def _sc_area(rundir, files, top):
    """通用流面積統計:synth 前粗粒度(逐模組)+ synth 後(逐模組 + design hierarchy)。
    與閘的官方 synth.tcl 不同流 → 數字只供定位,一行一個 stat 區塊。輸入只有 agent
    自己的交付檔 + 公開依賴 → 不過私有識別字過濾(模組名常與隱藏檔名 stem 同名)。"""
    script = ('read_verilog -sv %s; hierarchy -check -top %s; proc; opt; stat; '
              'synth -top %s; stat') % (' '.join(files), top, top)
    rc, out = _sc_run([_stage_tool('yosys'), '-p', script], rundir, 300)
    blocks, cur = [], None
    for ln in out.splitlines():
        m = _SC_YOSYS_STAT.match(ln)
        if m:
            cur = {'name': m.group(1), 'rows': [], 'on': False}
            blocks.append(cur)
            continue
        if cur is None:
            continue
        s = ln.strip()
        if not s:
            if cur['on']:
                cur = None
            continue
        if s[0] in '+|':                      # 統計表的裝飾行
            cur['on'] = True
            continue
        r = _SC_ROW.match(ln)
        if r:
            cur['on'] = True
            cur['rows'].append((r.group(2), int(r.group(1))))
    if not blocks:
        errs = [ln.strip() for ln in out.splitlines() if 'ERROR' in ln][:8]
        return (errs or ['(yosys 無 stat 輸出;rc=%d)' % rc])
    outl = []
    for b in blocks:
        keys = {k: n for k, n in b['rows'] if k in _SC_STAT_KEYS}
        cells = sorted(((k, n) for k, n in b['rows'] if k not in _SC_STAT_KEYS),
                       key=lambda kn: (-kn[1], kn[0]))
        outl.append('%s: cells %s, wires %s, wire bits %s' % (
            b['name'], keys.get('cells', 0), keys.get('wires', 0), keys.get('wire bits', 0)))
        if cells:
            outl.append('    ' + ' '.join('%s×%d' % c for c in cells[:14])
                        + (' …(另 %d 類)' % (len(cells) - 14) if len(cells) > 14 else ''))
    return _sc_lines('\n'.join(outl), None, tail=80)


def _sc_sim(rundir, tbs, files, extra, priv):
    """agent 自備 TB:先編譯(TB + 交付 + 依賴),再 vvp;TB 自行以 $fatal / $finish 決定 rc。"""
    if not tbs:
        return 2, ['(sim 需要 --tb <agent 自備 TB 檔>)']
    os.makedirs(os.path.join(rundir, 'tb'), exist_ok=True)
    rel = []
    for t in tbs:
        shutil.copy2(t, os.path.join(rundir, 'tb', os.path.basename(t)))
        rel.append('tb/' + os.path.basename(t))
    rc, out = _sc_run([_stage_tool('iverilog'), '-g2012', '-o', 'sc-sim.out'] + rel + files,
                      rundir, 120)
    if rc != 0:
        return rc, ['(編譯失敗)'] + _sc_lines(out, priv)
    rc, out = _sc_run([_stage_tool('vvp'), 'sc-sim.out'] + list(extra), rundir, SC_SIM_SECONDS)
    return rc, _sc_lines(out, priv)


def _sc_spice(tp_dir, rundir, dut, deck, priv):
    """公開起始 deck(或 agent 自備 deck):/opt/sky130/…lib.spice → stage PDK 模型庫、
    /app/circuit.spi → 交付網表;cwd = rundir(相對 include 以 solution/ 解)。"""
    lib = ''
    for c in _SC_PDK_LIBS:
        p = os.path.join(REPO, 'output', 'stage', c)
        if os.path.isfile(p):
            lib = p
            break
    if not lib:
        return 2, ['(找不到 sky130 模型庫 — pdk-sky130 external 未建)']
    if not dut:
        return 2, ['(solution/ 無交付網表)']
    decks = [deck] if deck else sorted(glob.glob(
        os.path.join(tp_dir, 'public', 'starter', 'testbench', '*.spi')))
    if not decks:
        return 2, ['(無 deck:題目無 public/starter/testbench/*.spi;請 --deck 自備)']
    base = os.path.basename(dut)
    shutil.copy2(os.path.join(rundir, dut), os.path.join(rundir, base))
    outl, worst = [], 0
    for i, d in enumerate(decks):
        with open(d, errors='replace') as f:
            text = f.read()
        text = re.sub(r'"?/opt/sky130/[^\s"]*sky130\.lib\.spice"?', '"%s"' % lib, text)
        text = re.sub(r'"?/app/circuit\.spi"?', '"%s"' % base, text)
        run_deck = 'sc-deck-%d.spi' % i
        with open(os.path.join(rundir, run_deck), 'w') as f:
            f.write(text)
        rc, out = _sc_run([_stage_tool('ngspice'), '-b', run_deck], rundir, SC_SPICE_SECONDS,
                          env=dict(os.environ, ADB_MODEL=lib))
        worst = max(worst, 1 if rc != 0 else 0)
        outl.append('--- %s:rc=%d' % (os.path.basename(d), rc))
        outl += ['    ' + ln for ln in _sc_lines(out, priv, tail=40)]
    return worst, outl


def _sc_count(log):
    n = 0
    if os.path.isfile(log):
        with open(log, errors='replace') as f:
            n = sum(1 for ln in f if ln.strip())
    return n


def cmd_selfcheck(a):
    tp_dir, sol = os.path.abspath(a.taskpack), os.path.abspath(a.solution)
    tp = load_yaml(os.path.join(tp_dir, 'task.yaml'))
    log = os.path.abspath(a.log)
    used = _sc_count(log)
    if used >= a.budget:
        _safe_print('selfcheck:呼叫預算已用盡(%d/%d)— 以現有結果定稿' % (used, a.budget))
        return 2
    names = {v['name'] for v in tp.get('verifiers', [])}
    rundir = tempfile.mkdtemp(prefix='ab-selfcheck-')
    try:
        if os.path.exists(sol):
            _copy_solution(sol, rundir)
        else:
            os.makedirs(os.path.join(rundir, 'solution'), exist_ok=True)
        duts, deps = _sc_files(tp_dir, tp, rundir)
        priv = _priv_re(tp_dir)
        hdl = bool(duts) and all(d.lower().endswith(('.v', '.sv', '.vh')) for d in duts)
        # 預設 kinds:HDL 題 = compile + 題目有的 lint / synth 閘;非 HDL 題(spice)的 compile 無意義
        # → 有公開 deck 就直接跑 spice(2026-12-19 toolloop-2:analog 題的「最後跑一次 sc」原本恆 OK)
        pub_deck = sorted(glob.glob(os.path.join(tp_dir, 'public', 'starter', 'testbench', '*.spi')))
        if a.kind:
            kinds = a.kind
        elif not hdl and pub_deck:
            kinds = ['spice']
        else:
            kinds = ['compile'] + [k for k in ('lint', 'synth') if SC_GATE[k] in names]
        top = tp.get('verifiers', [{}])[0].get('top', '')
        out = ['# agentbench selfcheck(kinds=%s;call %d/%d)' % (','.join(kinds), used + 1, a.budget),
               '- 交付檔:%s' % (', '.join(duts) or '(無)')]
        clean, refused = True, False
        for k in kinds:
            t0, rc, body = time.time(), 0, []
            if k == 'compile':
                if not duts:
                    rc, body = 1, ['(solution/ 無交付檔)']
                    clean = False
                elif not hdl:
                    body = ['(非 HDL 題 — 不適用;請用 spice kind)']
                else:
                    rc, body = _sc_compile(rundir, duts + deps)
                    clean = clean and rc == 0
                head = 'compile — %s' % ('FAIL' if rc != 0 else ('不適用' if not hdl else 'OK'))
            elif k in SC_GATE:
                verdict, body = _sc_gate(tp_dir, tp, rundir, k, priv)
                if verdict is None:
                    rc, head = 0, '%s — 不適用' % k
                else:
                    rc = 0 if verdict == 'PASS' else 1
                    clean = clean and rc == 0
                    head = '%s — %s' % (k, verdict)
                if k == 'synth' and verdict is not None and hdl:
                    body += ['通用流統計(與閘不同流;僅供定位)…'] + _sc_area(rundir, duts + deps, top)
            else:
                paths = [os.path.abspath(p) for p in (a.tb if k == 'sim' else ([a.deck] if a.deck else []))]
                if any(os.sep + 'private' + os.sep in p for p in paths):
                    rc, body, refused = 2, ['(拒收:不得引用 private/ 路徑)'], True
                elif k == 'sim':
                    rc, body = _sc_sim(rundir, paths, duts + deps, a.extra, priv)
                    refused = refused or rc == 2
                else:
                    rc, body = _sc_spice(tp_dir, rundir, duts[0] if duts else '', a.deck, priv)
                    refused = refused or rc == 2
                clean = clean and rc == 0
                head = '%s — %s' % (k, 'OK' if rc == 0 else ('FAIL' if rc == 1 else 'N/A'))
            out += ['## ' + head] + ['  ' + ln for ln in body]
            with open(log, 'a') as f:
                f.write(json.dumps({'kind': k, 'ts': time.strftime('%Y%m%d-%H%M%S'), 'rc': rc,
                                    'wall': round(time.time() - t0, 2)}) + '\n')
        _safe_print('\n'.join(out))
        return 2 if refused else (0 if clean else 1)
    finally:
        shutil.rmtree(rundir, ignore_errors=True)


# == AB5 污染檢查(docs/agent-benchmarks.md §4.4)==============================
# 私有題識別字(AB5;2026-12-23 依 v1 §1.2 F21 / lessons L0021 分兩類):
#   content(內容詞)= hidden .v/.sv 宣告的 module 名且「≠ 所在檔名 stem」→ 私有題內容,永遠收。
#   structural(結構詞 / 慣用詞)= hidden 檔名 stem、與 stem 同名的 module(testbench.v → testbench、
#     golden_tb.v)、以及出現在任何 pack 公開面(public/)的字 — 這些是檔名 / top 的結構產物或
#     benchmark 慣用名(RefModule、stimulus_gen、counter_tb),不是題目內容;另:同一個詞在 ≥ max_packs
#     個不同 pack 都宣告為 module = 慣用名。預設只收 content;--strict 全收(舊行為)。
# 只抓識別字不抓內容: TB 內容若被抄進 skill,module 名必然伴隨出現。

def _check_pack_names(tp_dir, min_len):
    """一個 taskpack 的私有識別字集合(全收:內容詞 + 結構詞)。回饋包的洩漏邊界(build_feedback)
    用這個 — 回饋通道必須連檔名 stem 一起遮。(2026-12-23 教訓:改這個函式的回傳型別前只 grep 了 def,
    沒 grep 呼叫點,feedback 當場炸;所以這裡保留舊介面。)"""
    return set(_check_pack_kinds(tp_dir, min_len)[0])


def _check_pack_kinds(tp_dir, min_len):
    """一個 taskpack 的私有識別字 → ({name: kind}, public_words);kind ∈ {'content', 'structural'}。
    public_words = 該 pack 公開面(public/)出現過的詞(文字檔;二進位跳過)。"""
    names, public = {}, set()
    tpy = os.path.join(tp_dir, 'task.yaml')
    if not os.path.isfile(tpy):
        return names, public
    tp = load_yaml(tpy)
    hidden = tp.get('hidden') or []
    if not hidden:
        priv = os.path.join(tp_dir, 'private')
        if os.path.isdir(priv):
            for r, _dirs, fs in os.walk(priv):
                hidden.extend(os.path.join(r, f) for f in fs)
    pub = os.path.join(tp_dir, 'public')
    if os.path.isdir(pub):
        for r, _dirs, fs in os.walk(pub):
            for f in fs:
                fp = os.path.join(r, f)
                try:
                    with open(fp, errors='replace') as fh:
                        txt = fh.read()
                except OSError:
                    continue
                if '\x00' in txt[:4096]:
                    continue
                public.update(w for w in re.findall(r'\b[A-Za-z_]\w*\b', txt) if len(w) >= min_len)
    for h in hidden:
        p = h if os.path.isabs(h) else os.path.join(tp_dir, h)
        base = os.path.splitext(os.path.basename(p))[0]
        if len(base) >= min_len:
            names[base] = 'structural'
        if os.path.isfile(p) and p.endswith(('.v', '.sv')):
            try:
                with open(p, errors='replace') as f:
                    txt = f.read()
            except OSError:
                continue
            for m in re.finditer(r'(?m)^\s*module\s+([A-Za-z_]\w*)', txt):
                n = m.group(1)
                if len(n) >= min_len:
                    names[n] = 'structural' if n == base else 'content'
    return names, public


def _find_packs(roots):
    """roots 內的 taskpack 清單:佈局支援兩種 — roots 直指 pack、或
    taskpack/<group>/<pack>/ — walk 到有 task.yaml 的目錄即算 pack,不再下探
    (pack 自含不嵌套)。sweep / check 共用。"""
    packs = []
    for root in roots:
        root = os.path.abspath(root)   # 一律絕對:相對 pack 路徑會讓 AB_SRCS 失效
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
    strict = bool(getattr(a, 'strict', False))
    # --strict-no-public(2026-12-23 SDL5 收案實證):strict 全收,但「該 pack 公開面看得到的詞」不算私有 —
     # 交付稽核用的口徑。任務書契約給的 top 名(= 公開 starter 的 module 名 = hidden before/ 的檔名 stem)
     # 在 --strict 下必被標成 LEAK(aes_key_expansion_0001 的 key_expansion_128aes ×3),那是契約不是外洩;
     # 而內容詞、以及公開面看不到的結構詞(hidden TB 檔名 stem)照樣收。--strict 本身語義不動(selftest 釘住)。
    no_public = bool(getattr(a, 'strict_no_public', False))
    if no_public:
        strict = True
    max_packs = int(getattr(a, 'max_packs', 3))
    kinds, packs_of, public_of = {}, {}, {}
    for tp in packs:
        pk, public = _check_pack_kinds(tp, a.min_len)
        for n, kind in pk.items():
            kinds.setdefault(n, kind)
            packs_of.setdefault(n, set()).add(os.path.basename(os.path.normpath(tp)))
            if n in public:
                public_of.setdefault(n, set()).add(os.path.basename(os.path.normpath(tp)))
    # 預設模式:只收 content 詞,且排除「任一宣告它的 pack 的公開面就看得到」與「≥ max_packs 個 pack 都
    # 宣告」的慣用名;strict = 舊行為全收。排除統計印在 PASS 行,讓誤報面可被看見。
    excluded_struct = sum(1 for n in kinds if kinds[n] == 'structural')
    excluded_pub = excluded_conv = 0
    names = {}
    for n, kind in kinds.items():
        if not strict:
            if kind != 'content':
                continue
            if n in public_of:
                excluded_pub += 1
                continue
            if len(packs_of[n]) >= max_packs:
                excluded_conv += 1
                continue
        elif no_public and n in public_of:
            excluded_pub += 1
            continue
        names[n] = sorted(packs_of[n])
    if not packs:
        _safe_print('check FAIL:roots 內找不到任何 taskpack(%s)' % ', '.join(a.roots))
        return 1
    if not names:
        _safe_print('check FAIL:掃描面破損 — %d 個 pack 都沒有可掃的私有識別字(結構詞 %d 已排除;--strict 全收)'
                    % (len(packs), excluded_struct))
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
    if strict:
        if no_public:
            _safe_print('check PASS(strict-no-public):%d 個 taskpack / %d 個私有識別字(已排除公開面可見 %d)× 目標 %s — 零外洩'
                        % (len(packs), len(names), excluded_pub, ', '.join(a.targets)))
        else:
            _safe_print('check PASS(strict):%d 個 taskpack / %d 個私有識別字 × 目標 %s — 零外洩'
                        % (len(packs), len(names), ', '.join(a.targets)))
    else:
        _safe_print('check PASS:%d 個 taskpack / %d 個私有內容識別字 × 目標 %s — 零外洩'
                    '（已排除:結構詞 %d、公開面可見 %d、慣用名 ≥%d pack %d;--strict 全收）'
                    % (len(packs), len(names), ', '.join(a.targets),
                       excluded_struct, excluded_pub, max_packs, excluded_conv))
    return 0


def _on_sigterm(signum, _frame):
    # 轉為 SystemExit 以觸發上層 except BaseException 收乾淨子行程群組
    raise SystemExit(128 + signum)


def main(argv=None):
    signal.signal(signal.SIGTERM, _on_sigterm)
    ap = argparse.ArgumentParser(description='agentbench harness 核心(E1 骨架)')
    sub = ap.add_subparsers(dest='cmd', required=True)
    def _no_trace(p):
        p.add_argument('--no-trace', action='store_true',
                       help='cocotb 面不落模擬追蹤(回饋就沒有失敗情境;落盤量 / 速度對照用)')
    v = sub.add_parser('verify', help='對 solution 跑 taskpack 的 verifier 們')
    v.add_argument('taskpack')
    v.add_argument('solution')
    v.add_argument('--agent', required=True)
    v.add_argument('--results', default=DEFAULT_RESULTS)
    v.add_argument('--notes')
    v.add_argument('--allow-platform', action='store_true',
                   help='無視 task.yaml 的 platforms 閘(非支援平台照常評分;只供自檢 / 對照實驗)')
    _no_trace(v)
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
    r.add_argument('--allow-platform', action='store_true',
                   help='無視 task.yaml 的 platforms 閘(非支援平台照常跑 agent + 評分)')
    _no_trace(r)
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
    s.add_argument('--allow-platform', action='store_true',
                   help='無視 task.yaml 的 platforms 閘(非支援平台照常跑 agent + 評分)')
    _no_trace(s)
    s.set_defaults(fn=cmd_sweep)
    d = sub.add_parser('diff', help='SL4 A/B:舊 vs 新 results 的依題分數逐題 diff')
    d.add_argument('old')
    d.add_argument('new')
    d.set_defaults(fn=cmd_diff)
    k = sub.add_parser('selfcheck', help='agent 端自檢(tool loop):編譯 / lint / synth 面積 / 自備 TB 模擬 / 公開 spice deck;不碰隱藏 TB')
    k.add_argument('taskpack')
    k.add_argument('solution')
    k.add_argument('--kind', action='append', choices=SC_KINDS,
                   help='要跑的檢查(可重複;預設 = compile + 題目有的 lint / synth 閘;非 HDL 題 = 公開 deck 的 spice)')
    k.add_argument('--budget', type=int, default=20, help='--log 累計呼叫上限(用完即拒;預設 20)')
    k.add_argument('--log', required=True,
                   help='呼叫紀錄(jsonl,絕對路徑;預算以此計數—入口腳本會 cd 到 repo 根,相對路徑無意義)')
    k.add_argument('--tb', action='append', default=[],
                   help='sim:agent 自備 TB 檔(可多個;不得指向 private/)')
    k.add_argument('--deck', help='spice:agent 自備 deck(預設 = public/starter/testbench/*.spi)')
    k.add_argument('extra', nargs='*', default=[], metavar='vvp-args',
                   help='sim:`--` 之後的參數原樣交給 vvp')
    k.set_defaults(fn=cmd_selfcheck)
    c = sub.add_parser('check', help='AB5 污染檢查:私有題識別字 × skills 零外洩')
    c.add_argument('--roots', nargs='+', default=[_packs])
    c.add_argument('--targets', nargs='+', default=[_skills],
                   help='掃描目標目錄(預設 .agents/skills;§4.4 的「文件」面靠收題把關)')
    c.add_argument('--min-len', type=int, default=8,
                   help='識別字最小長度(濾掉 tb/top 這類通用短名)')
    c.add_argument('--strict', action='store_true',
                   help='舊行為:結構詞(檔名 stem / 同名 module)與慣用名也收(預設只收 content 詞)')
    c.add_argument('--strict-no-public', action='store_true',
                   help='交付稽核口徑:strict 全收,但排除「該 pack 公開面看得到的詞」(契約 top 名 / 公開 starter 的 module 名不可能外洩)')
    c.add_argument('--max-packs', type=int, default=3,
                   help='同一個詞在 ≥ N 個不同 pack 宣告為 module = 慣用名,預設不收(strict 時忽略)')
    c.set_defaults(fn=cmd_check)
    a = ap.parse_args(argv)
    if getattr(a, 'no_trace', False):
        global TRACE
        TRACE = False
    return a.fn(a)


if __name__ == '__main__':
    sys.exit(main())
