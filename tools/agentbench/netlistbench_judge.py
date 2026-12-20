#!/usr/bin/env python3
"""netlistbench-oracle verifier 的判定核心(env 契約 = tools/agentbench/ab.py `_run_verifiers`)。

env:
  AB_TB    = taskpack 內 private/oracle.json 的絕對路徑(唯讀;由此反推 taskpack 目錄)
  AB_DUTS  = 交付檔清單(空格分隔;取第一個)
  AB_LOG   = 判定 log 輸出路徑
  AB_METRIC= metric JSON 輸出路徑(可選,本 verifier 寫 pass 布林)

判定 = 上游官方 oracle 原文(vendor/src/netlistbench-fixture/scripts/,Apache-2.0):
  edit        → eval_ir_match.evaluate(交付網表 vs private/expected.sp,IR 比對)
  equivalence → eval_equivalence_label.evaluate(case.json, 交付 yes/no 文本)
  recognition → eval_recognition.grade_case(private/, 交付 JSON 文本)

退出碼:0 = PASS、1 = FAIL、2 = harness-error(管線異常;官方 oracle 對壞交付
是 fail-closed 回 PASS=false,不拋例外 — 見 docs/pitfalls.md ADB 條目)。
"""
import json
import os
import sys
import traceback


def _fail(log, msg, rc):
    with open(log, 'a') as f:
        f.write(msg + '\n')
    sys.exit(rc)


def main():
    tb = os.environ.get('AB_TB', '')
    duts = os.environ.get('AB_DUTS', '').split()
    log = os.environ.get('AB_LOG') or os.devnull
    metric = os.environ.get('AB_METRIC', '')
    if not tb or not os.path.isfile(tb):
        _fail(log, 'AB_TB 未設或不存在:%r' % tb, 2)
    if not duts:
        _fail(log, 'AB_DUTS 空:無交付檔', 1)
    dut = os.path.abspath(duts[0])
    if not os.path.isfile(dut):
        _fail(log, '交付檔不存在:%s' % dut, 1)
    tp_private = os.path.dirname(os.path.abspath(tb))
    with open(tb) as f:
        cfg = json.load(f)
    kind = cfg.get('kind')
    repo = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
    scripts = os.path.join(repo, 'vendor', 'src', 'netlistbench-fixture', 'scripts')
    if not os.path.isdir(scripts):
        _fail(log, 'oracle scripts 不存在:%s' % scripts, 2)
    sys.path.insert(0, scripts)
    try:
        if kind == 'edit':
            os.chdir(tp_private)   # case.json 的 expected_artifact.path 以此為基準
            import eval_ir_match
            from pathlib import Path
            r = eval_ir_match.evaluate(Path('case.json'), Path(dut), 'spice', 'spice')
            ok = bool(r.get('pass'))
            detail = 'diagnostics=%d' % len(r.get('diagnostics', []))
        elif kind == 'equivalence':
            import eval_equivalence_label
            from pathlib import Path
            r = eval_equivalence_label.evaluate(Path(tp_private) / 'case.json', Path(dut))
            ok = bool(r.get('pass'))
            detail = 'syntax=%s structural=%s' % (r.get('syntax_pass'), r.get('structural_pass'))
        elif kind == 'recognition':
            import eval_recognition
            from pathlib import Path
            with open(dut) as f:
                text = f.read()
            r = eval_recognition.grade_case(Path(tp_private), text)
            ok = r.get('verdict') == 'pass'
            detail = 'verdict=%s fmt_ok=%s' % (r.get('verdict'), r.get('output_format_ok'))
        else:
            _fail(log, '未知 oracle kind:%r' % kind, 2)
    except SystemExit:
        raise
    except Exception:
        with open(log, 'a') as f:
            f.write('Traceback(harness-error):\n' + traceback.format_exc())
        sys.exit(2)
    with open(log, 'a') as f:
        f.write('oracle=%s pass=%s (%s)\n' % (kind, ok, detail))
    if metric:
        with open(metric, 'w') as f:
            json.dump({'value': 1 if ok else 0, 'unit': 'pass',
                       'higher_is_better': True, 'detail': detail}, f)
    sys.exit(0 if ok else 1)


if __name__ == '__main__':
    main()
