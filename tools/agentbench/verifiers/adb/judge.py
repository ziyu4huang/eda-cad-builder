#!/usr/bin/env python3
"""judge.py — ADB(ngspice-sky130 verifier)的判定層:讀官方 gate 的 log 與官方產物
reward.json,印一行判定(ab.py `_classify_metric` 據此分桶),exit 0 = PASS。

  PASS checks=n/n partial=x      → pass
  FAIL checks=k/n partial=x      → tb-fail(官方:未全過 = not solved)
  INVALID_NETLIST: …             → validity(交付不存在 / 空檔 / 官方結構段擋下)
  HARNESS …                      → harness-error(量測管線異常,不得記分)

用法:judge.py <reward.json> <log> [<metric.json> <net> <has_checker>]
     judge.py --selfcheck     恆開單元自檢(合成 log / 合成 reward;verify gate 用)

判定原則(都以「官方自己的輸出」為據,不重做官方語義):
  * log 有 Traceback → 官方 verifier 對壞網表是 fail-closed 不拋例外,拋例外 = 管線壞。
  * 官方 test.sh 含結構閘步驟(45/46 題;current-starved-ring-vco 官方本來就沒有)時,
    以 checker 的通過行 `<檔>: netlist check passed` 為準 — 它對「自己拿到的那個檔」印
    (可能是面積檢查轉換過的副本,不是交付路徑)。沒有這一行 = 結構段就擋下、電氣簽核根本
    沒跑 → validity。違規行只依 checker 文法辨識,僅供計數。
  * solved ⇔ tests_passed == tests_total(官方定義);partial 僅診斷 → metric 層。
"""
import json
import os
import re
import sys

CHECKER_PASS = re.compile(r'^\S+: netlist check passed$', re.M)
# checker 違規文法:<檔>[:行]: <原因>: <文字>(兩個「: 」分隔)。官方面積檢查的 OK 行
# (`…: total on-chip device area OK …`)只有一個「: 」→ 不得視為違規。
CHECKER_VIOLATION = re.compile(r'^\S+?\.spi(?::\d+)?: [^:\n]+: .+$', re.M)


class Verdict(Exception):
    def __init__(self, line, code):
        Exception.__init__(self, line)
        self.line, self.code = line, code


def judge(log_text, reward, has_checker=True):
    """回 (判定行, exit code, metric dict);不過的判定以 Verdict 送出。
    reward = 已解析的 dict;None = 檔案缺(官方 failing closed)。"""
    if 'Traceback (most recent call last)' in log_text:
        raise Verdict('HARNESS verifier 拋例外(量測管線異常;見 log 尾)', 1)
    if has_checker and not CHECKER_PASS.search(log_text):
        viol = CHECKER_VIOLATION.findall(log_text)
        raise Verdict('INVALID_NETLIST: 官方結構閘不過(%s)'
                      % ('%d 項違規;見 log' % len(viol) if viol else '見 log'), 1)
    if reward is None:
        raise Verdict('FAIL checks=0/0 partial=0.0 reward-missing', 1)   # tests_total 未知 → 0/0
    try:
        total, passed = int(reward['tests_total']), int(reward['tests_passed'])
        partial = float(reward.get('partial', passed / total if total else 0.0))
    except Exception as e:
        raise Verdict('HARNESS reward.json 無法解析:%s' % type(e).__name__, 1)
    ok = total > 0 and passed == total
    metric = {'value': partial, 'unit': 'checks-passed-fraction', 'higher_is_better': True,
              'detail': {'passed': passed, 'total': total, 'reward': reward.get('reward')}}
    return ('%s checks=%d/%d partial=%s' % ('PASS' if ok else 'FAIL', passed, total, partial),
            0 if ok else 1, metric)


def selfcheck():
    cases = []
    area_ok = '/run/solution/circuit.spi: total on-chip device area OK (33669.9um^2 <= 35000um^2)\n'
    copy_pass = '/run/tmp/circuit_checked.spi: netlist check passed\n'
    full = {'tests_total': 24, 'tests_passed': 24, 'partial': 1.0, 'reward': 1.0, 'checks': []}

    def raises(k, name, cond):
        try:
            judge(k[0], k[1], k[2] if len(k) > 2 else True)
            cases.append((name, False))
        except Verdict as v:
            cases.append((name, cond(v)))

    # J1 面積檢查 OK 行(以交付路徑開頭)+ checker 對副本印通過 → 不得誤判結構違規
    line, code, _ = judge(area_ok + copy_pass + 'PASSED g1\n', full)
    cases.append(('area-ok line not a violation', code == 0 and line == 'PASS checks=24/24 partial=1.0'))
    # J2 無行號的 checker 違規 → validity,計數 1
    raises(('/run/solution/circuit.spi: R1 uses ideal resistor: R1 a b 1k\n', None), 'violation without line number',
           lambda v: v.line.startswith('INVALID_NETLIST: 官方結構閘不過(1 項違規') and v.code == 1)
    # J3 帶行號的 checker 違規 ×3 → validity,計數 3
    raises((''.join('/x/circuit.spi:%d: K%d references unknown inductor: K%d a b 1u\n' % (i, i, i)
                    for i in (3, 7, 9)), {'tests_total': 9, 'tests_passed': 0, 'partial': 0.0}),
           'violations with line numbers', lambda v: '(3 項違規' in v.line)
    # J4 面積檢查 OK 行 + 違規同時出現 → 只計 checker 文法(面積 OK 行不算)
    raises((area_ok + '/run/tmp/circuit_checked.spi:7: subcircuit x has no approved leaf: x\n', None),
           'area-ok not counted', lambda v: '(1 項違規' in v.line)
    # J5 trap 寫的 fail-closed 零 reward(結構段擋下)→ validity,不是 tb-fail
    raises(('/run/solution/circuit.spi:7: bad: x\n', {'reward': 0, 'tests_total': 13, 'tests_passed': 0, 'partial': 0.0}),
           'trap-shaped reward → validity', lambda v: v.line.startswith('INVALID_NETLIST'))
    # J6 gate 無結構閘步驟(官方本來就沒有)→ 不以通過行推論,照 reward 判
    line, code, m = judge('PASSED a\n', full, has_checker=False)
    cases.append(('no-checker gate falls through', code == 0 and m['value'] == 1.0))
    # J7 電氣未全過 → tb-fail + metric 層 value = 官方 partial
    half = {'tests_total': 11, 'tests_passed': 10, 'partial': 0.909090909091, 'reward': 0.909}
    line, code, m = judge(copy_pass + 'FAILED supply_rejection: worst=38dB\n', half)
    cases.append(('partial → FAIL + metric', line.startswith('FAIL checks=10/11 partial=0.909')
                  and code == 1 and abs(m['value'] - 0.909090909091) < 1e-12))
    # J8 Traceback → harness-error(優先於其他)
    raises(('Traceback (most recent call last):\n  File x\n', None), 'traceback → HARNESS',
           lambda v: v.line.startswith('HARNESS') and v.code == 1)
    # J9 reward.json 缺(結構已過)→ fail-closed 零 reward
    raises((copy_pass, None), 'reward missing → FAIL 0/0', lambda v: v.line == 'FAIL checks=0/0 partial=0.0 reward-missing')
    # J10 reward.json 欄位壞 → harness-error
    raises((copy_pass, {'tests_total': 'x'}), 'bad reward → HARNESS', lambda v: v.line.startswith('HARNESS'))
    bad = [k for k, ok in cases if not ok]
    for k, ok in cases:
        print('  %s %s' % ('ok  ' if ok else 'FAIL', k))
    if bad:
        print('judge selfcheck: FAIL %s' % ', '.join(bad))
        return 1
    print('judge selfcheck: %d 斷言全過' % len(cases))
    return 0


def main(argv):
    if argv and argv[0] == '--selfcheck':
        return selfcheck()
    if len(argv) < 2:
        print('usage: judge.py <reward.json> <log> [<metric.json> <net> <has_checker>]', file=sys.stderr)
        return 2
    rw, log = argv[0], argv[1]
    metric_path = argv[2] if len(argv) > 2 and argv[2] else ''
    has_checker = len(argv) > 4 and argv[4] == '1'
    reward, parse_err = None, None                # None = 檔案缺(官方 failing closed)
    if os.path.isfile(rw):
        try:
            with open(rw) as f:
                reward = json.load(f)
        except ValueError as e:
            parse_err = 'HARNESS reward.json 無法解析:%s' % type(e).__name__
    try:
        if parse_err:
            raise Verdict(parse_err, 1)
        with open(log, errors='replace') as f:
            line, code, metric = judge(f.read(), reward, has_checker)
    except Verdict as v:
        line, code, metric = v.line, v.code, None
    print(line)
    with open(log, 'a') as f:
        f.write(line + '\n')
    if metric and metric_path:
        with open(metric_path, 'w') as f:            # metric 層(契約 v2 §4.5 第 1 點)
            json.dump(metric, f)
    return code


if __name__ == '__main__':
    sys.exit(main(sys.argv[1:]))
