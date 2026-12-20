#!/usr/bin/env python3
"""rtlbenchls_verifier.py — RTL-BenchLS(hkust-zhiyao;Direct 1.1 / 2.1 / 3.1)的評分核心。

**評分一律走官方評分器原文**(fixture = vendor/src/rtlbenchls-fixture/,MIT;修剪方式見
tools/agentbench/rtlbenchls_fixture.py),本檔只做:組裝暫存目錄 → 呼叫官方
`artifacts.py stage --control submission` → 照 staged `evaluation.json` 的指令逐條執行
→ 讀官方判定。自己不重寫任何等價 / SAT 邏輯。

官方的兩種套件與判定訊號:
  rtl_benchls.module_formal_package.v1  `evaluator/module_formal.py` → result/result.json:
                                        status == 'scored' 且 benchmark_score == 1 才算等價
  rtl_benchls.dual_formal_package.v1    yosys 腳本(equivalence.ys)或 SEC runner →
                                        proof_result/result.json 的 status == 'equivalent';
                                        沒有 result.json 時以指令離開碼為準(腳本帶 -assert)

開源路線 = Yosys(+ yosys 內建 read_slang)。上游評分器以 `yosys -m <slang 外掛>` 呼叫;
我們的 yosys v0.71 內建 read_slang,所以 PATH 前面放一個只濾掉 `-m <路徑>` 的 shim
(tools/agentbench/rtlbenchls-shim/yosys),並把 `--slang-plugin` 指向一個存在的空檔
(評分器只檢查路徑存在)。**不改上游評分器**。

退出碼:0 = PASS、1 = FAIL、2 = HARNESS(fixture / 工具鏈缺失,或評分器自己無法完成
— 例如 Icarus 路線、套件缺檔)。agent 的交付讓評分器拋例外 = FAIL(交付不合法),
不算 HARNESS。

呼叫:
  rtlbenchls_verifier.py <taskpack 目錄> <交付檔>              (verifiers/rtlbenchls.sh;task.yaml 以
                                        tb 欄指 private/case.json → AB_TB)
  rtlbenchls_verifier.py <taskpack 目錄> --control negative   (自檢用:官方校準的負控)
"""
import json
import os
import shlex
import shutil
import subprocess
import sys
import tempfile

REPO = os.path.abspath(os.path.join(os.path.dirname(__file__), '..', '..'))
FIXTURE = os.path.join(REPO, 'vendor', 'src', 'rtlbenchls-fixture')
SHIM = os.path.join(REPO, 'tools', 'agentbench', 'rtlbenchls-shim')
STAGE_BIN = os.path.join(REPO, 'output', 'stage', 'bin')


def _env():
    env = dict(os.environ)
    env['PATH'] = os.pathsep.join([SHIM, STAGE_BIN, env.get('PATH', '')])
    env['REAL_YOSYS'] = os.path.join(STAGE_BIN, 'yosys')
    env['RTL_BENCHLS_SLANG_PLUGIN'] = os.path.join(SHIM, 'slang-plugin.stub')
    env['PYTHONDONTWRITEBYTECODE'] = '1'      # fixture 是唯讀的 vendor 樹,不留 .pyc
    return env


def _run(argv, cwd, env, trace=None, out=None):
    """執行一條官方指令。trace = 紀錄檔路徑時,python 指令改由帶 audit hook 的啟動器執行
    (fixture 修剪用:記下評分器實際開啟、位於 root 下的檔);非 python 指令照常。"""
    if trace and os.path.basename(argv[0]).startswith('python'):
        argv = [sys.executable, '-B', '-c', TRACE_PY, trace] + argv[1:]
    return subprocess.call(argv, cwd=cwd, env=env, stdout=out or subprocess.DEVNULL,
                           stderr=subprocess.STDOUT if out else subprocess.DEVNULL)


TRACE_PY = r"""
import os, runpy, sys
log = sys.argv[1]; sys.argv = sys.argv[2:]
argv = sys.argv
if argv and argv[0] == '-B':
    argv = argv[1:]; sys.argv = argv
root = os.path.realpath(os.environ['RTLBL_ROOT']) + os.sep
def hook(event, args):
    if event == 'open' and args and isinstance(args[0], (str, bytes, os.PathLike)):
        p = os.path.realpath(os.fsdecode(args[0]))
        if p.startswith(root) and os.path.isfile(p):
            with open(log, 'a', encoding='utf-8') as f:
                f.write(os.path.relpath(p, root) + '\n')
sys.addaudithook(hook)
script = argv[0]
sys.path.insert(0, os.path.dirname(os.path.abspath(script)))   # runpy 不會把腳本目錄放進 sys.path
runpy.run_path(script, run_name='__main__')
"""


def _cmd_argv(c, env):
    if isinstance(c, str):
        return shlex.split(c.replace('"$RTL_BENCHLS_SLANG_PLUGIN"', env['RTL_BENCHLS_SLANG_PLUGIN']))
    return [env['RTL_BENCHLS_SLANG_PLUGIN'] if '$RTL_BENCHLS_SLANG_PLUGIN' in a else a for a in c]


def evaluate(tp, submission=None, control='submission', root=None, trace=None):
    """回傳 (rc, 判定行, metric dict)。rc:0 PASS / 1 FAIL / 2 HARNESS。
    root = fixture 根(預設 vendor/src/rtlbenchls-fixture);trace = 紀錄檔路徑(修剪用)。"""
    root = root or FIXTURE
    work = tempfile.mkdtemp(prefix='rtlbenchls-')
    try:
        return _evaluate(tp, submission, control, root, trace, work)
    finally:
        shutil.rmtree(work, ignore_errors=True)


def _evaluate(tp, submission, control, root, trace, work):
    if not os.path.isfile(os.path.join(root, 'benchmark', 'evaluation', 'artifacts.py')):
        return 2, 'HARNESS rtlbenchls fixture 缺(%s)' % root, {}
    """回傳 (rc, 判定行, metric dict)。rc:0 PASS / 1 FAIL / 2 HARNESS。"""
    if not os.path.isfile(os.path.join(FIXTURE, 'benchmark', 'evaluation', 'artifacts.py')):
        return 2, 'HARNESS rtlbenchls fixture 缺(vendor/src/rtlbenchls-fixture)', {}
    yosys = os.path.join(STAGE_BIN, 'yosys')
    if not os.path.isfile(yosys) or not os.access(yosys, os.X_OK):
        return 2, 'HARNESS rtlbenchls stage 缺 yosys', {}
    try:
        with open(os.path.join(tp, 'private', 'case.json'), encoding='utf-8') as f:
            meta = json.load(f)
    except (OSError, ValueError) as e:
        return 2, 'HARNESS rtlbenchls private/case.json 無法讀取:%s' % e, {}
    if control == 'submission' and (submission is None or not os.path.isfile(submission)):
        return 1, 'FAIL rtlbenchls solution/design.v 不存在', {}
    staged = os.path.join(work, 'staged')
    env = _env()
    if trace:
        env['RTLBL_ROOT'] = str(root)
    cmd = ['python3', '-B', 'benchmark/evaluation/artifacts.py', 'stage',
           '--task', meta['task'], '--case', meta['case_id'], '--backend', 'open_source',
           '--control', control, '--output', staged]
    if control == 'submission':
        cmd += ['--submission', os.path.abspath(submission)]
    log = os.path.join(work, 'eval.log')
    with open(log, 'wb') as lf:
        rc = _run(cmd, root, env, trace, lf)
        if rc != 0:
            # staging 只做檔案搬運與雜湊核對:失敗 = fixture / 套件的問題(與交付內容無關)
            err = open(log, 'rb').read()[-300:].decode('utf-8', 'replace').strip()
            return 2, 'HARNESS rtlbenchls stage 失敗:%s' % err, {}
        with open(os.path.join(staged, 'evaluation.json'), encoding='utf-8') as f:
            ev = json.load(f)
        for c in ev['commands']:
            rc = _run(_cmd_argv(c, env), staged, env, trace, lf)
    ver = _verdict(staged, ev, rc, control)
    ver['tool'] = ev.get('tool')
    return ver['rc'], '%s rtlbenchls %s %s' % (
        'PASS' if ver['rc'] == 0 else ('FAIL' if ver['rc'] == 1 else 'HARNESS'), ver['signal'], ev['tool']), ver


def _verdict(staged, ev, rc, control):
    """官方判定訊號 → (rc, 訊號字串, metric)。結果檔的形態不一(module_formal 系:score 可能是
    int 或字串、不一定有 status;SEC runner:status = equivalent / non_equivalent),所以以
    分數 / behavior_preservation / proof status 為準,status 只用來區分「評分器自己沒完成」。"""
    def load(rel):
        p = os.path.join(staged, rel)
        try:
            with open(p, encoding='utf-8') as f:
                return json.load(f)
        except (OSError, ValueError):
            return None
    m = load('result/result.json')
    if m is not None:
        sc, bp, st = m.get('benchmark_score'), m.get('behavior_preservation'), m.get('status')
        why = m.get('reason') or m.get('error')
        if sc in (1, '1') or bp == 'equivalent':
            return {'rc': 0, 'signal': 'official_score=%s' % sc, 'status': st}
        if sc in (0, '0') or bp == 'non_equivalent':
            return {'rc': 1, 'signal': 'official_score=%s' % sc, 'status': st}
        if st == 'invalid_submission':
            # 交付不合法(空殼 / 缺埠 / 語法)= agent 的問題,不是 harness
            return {'rc': 1, 'signal': 'official_status=invalid_submission', 'status': st, 'reason': why}
        return {'rc': 2, 'signal': 'official_status=%s%s' % (st, ' (%s)' % why if why else ''), 'status': st,
                'reason': why}
    m = load('proof_result/result.json')
    if m is not None:
        ok = (m.get('status') == 'equivalent') and m.get('equivalent') is True
        return {'rc': 0 if ok else 1, 'signal': 'proof_status=%s' % m.get('status'),
                'counterexample': m.get('counterexample')}
    # 沒有判定檔:指令成功 = 通過(腳本帶 -assert),失敗 = 不通過
    return {'rc': (0 if rc == 0 else 1), 'signal': 'command_rc=%d' % rc}


def main():
    if len(sys.argv) < 2:
        print('HARNESS rtlbenchls usage: rtlbenchls_verifier.py <taskpack> <交付檔 | --control negative>')
        return 2
    tp = os.path.abspath(sys.argv[1])
    if len(sys.argv) >= 4 and sys.argv[2] == '--control':
        rc, line, _ = evaluate(tp, None, sys.argv[3])
        print(line)
        return rc
    if len(sys.argv) != 3:
        print('HARNESS rtlbenchls usage: rtlbenchls_verifier.py <taskpack> <交付檔>')
        return 2
    rc, line, metric = evaluate(tp, os.path.abspath(sys.argv[2]))
    print(line)
    log = os.environ.get('AB_LOG')
    if log:
        try:
            with open(log, 'a', encoding='utf-8') as f:
                f.write(line + '\n')
        except OSError:
            pass
    mp = os.environ.get('AB_METRIC')
    if mp:
        try:
            with open(mp, 'w', encoding='utf-8') as f:
                json.dump(metric, f, indent=1, sort_keys=True)
        except OSError:
            pass
    return rc


if __name__ == '__main__':
    sys.exit(main())
