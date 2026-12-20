#!/usr/bin/env python3
# floorset_verifier.py — FloorSet taskpack 的機判 verifier(ICCAD 2026 contest
# 評分語義的開源重實作;引擎 = floorset_geom.py,上游依據 =
# iccad2026contest/iccad2026_evaluate.py,見快取 PIN.txt)。
#
# 用法(兩種):
#   1) verifier shim 契約(未建 shim 前由自檢以同契約直接呼叫):
#        env AB_TB   = taskpack 內 public/case.json 的絕對路徑(反推 taskpack 目錄)
#        env AB_DUTS = 交付檔(solution/floorplan.json)絕對路徑(單檔)
#        env AB_METRIC(可選)= metric JSON 輸出路徑
#      stdout 判定行前綴 PASS / FAIL: / HARNESS;退出碼 0/1/2。
#   2) 直接模式:fveval 同款 — floorset_verifier.py <taskpack_dir> <solution.json>
#
# 交付格式:solution/floorplan.json = {"positions": [[x, y, w, h], ...]}
# (block 數必須 = case 的 block_count;未知形態 / 解析失敗 = FAIL,不猜)。
#
# 判準(fail-closed;三條全過 = PASS):
#   1) is_feasible(硬約束:零重疊、軟塊面積 1% 內、fixed/preplaced 尺寸/位置
#      與參考解一致 — 上游官方定義的 4 條 hard constraints)
#   2) hpwl_total <= 1.25 × hpwl_baseline 且 bbox_area <= 1.25 × area_baseline
#      (baseline = 上游 _extract_baseline 的偏好邏輯:metrics 儲存值優先;
#      1.25 = 收錄標定,見 NOTICE)
#   3) violations_relative <= 參考解自身的 violations_relative(官方參考解在
#      soft 約束上的既有違規 = 判準下限;轉錄端預計算存入 private/ref.json)
#
# 退出碼:0 = PASS;1 = FAIL(機判成立);2 = harness-error(輸入缺失/引擎異常,
# 不得記成分數)。

import argparse
import json
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import floorset_geom as g  # noqa: E402

HPWL_RATIO = 1.25
AREA_RATIO = 1.25


def emit(verdict, msg, metric_path=None, metric=None):
    tag = {'PASS': 'PASS', 'FAIL': 'FAIL:', 'HARNESS': 'HARNESS'}[verdict]
    print('%s floorset-cost %s' % (tag, msg))
    if metric_path and metric is not None:
        try:
            with open(metric_path + '.tmp', 'w') as f:
                json.dump(metric, f)
            os.replace(metric_path + '.tmp', metric_path)
        except OSError as e:
            print('HARNESS floorset-cost metric write failed: %s' % e)
    return {'PASS': 0, 'FAIL': 1, 'HARNESS': 2}[verdict]


def _load_case(taskpack_dir, ab_tb):
    if ab_tb:
        case_path = os.path.abspath(ab_tb)
        tp_dir = os.path.dirname(os.path.dirname(case_path))
    else:
        tp_dir = taskpack_dir
        case_path = os.path.join(tp_dir, 'public', 'case.json')
    ref_path = os.path.join(tp_dir, 'private', 'ref.json')
    return tp_dir, case_path, ref_path


def judge(tp_dir, case_path, ref_path, solution_path, metric_path=None):
    for p, what in ((case_path, 'case'), (ref_path, 'ref'),
                    (solution_path, 'solution')):
        if not os.path.isfile(p):
            if what == 'solution':
                # validity 閘在 ab.py 層;直接模式無交付 = FAIL(有交付義務)
                return emit('FAIL', 'missing deliverable %s' % p, metric_path)
            return emit('HARNESS', 'missing %s file %s' % (what, p), metric_path)
    try:
        with open(case_path) as f:
            case = json.load(f)
        with open(ref_path) as f:
            ref = json.load(f)
        with open(solution_path) as f:
            sol = json.load(f)
    except (OSError, ValueError) as e:
        return emit('HARNESS', 'read failed: %s' % e, metric_path)

    if not isinstance(sol, dict) or 'positions' not in sol:
        return emit('FAIL', 'deliverable must be {"positions": [[x,y,w,h],...]}',
                    metric_path)
    raw = sol['positions']
    if not isinstance(raw, list):
        return emit('FAIL', 'positions must be a list', metric_path)
    try:
        positions = []
        for p in raw:
            if not (isinstance(p, (list, tuple)) and len(p) == 4):
                return emit('FAIL', 'each position must be [x, y, w, h]',
                            metric_path)
            vals = [float(v) for v in p]
            if any(v != v or v in (float('inf'), float('-inf')) for v in vals):
                return emit('FAIL', 'position has non-finite value', metric_path)
            if vals[2] < -1e-12 or vals[3] < -1e-12:
                return emit('FAIL', 'negative width/height', metric_path)
            positions.append(vals)
    except (TypeError, ValueError):
        return emit('FAIL', 'positions not numeric', metric_path)

    n = case['block_count']
    if len(positions) != n:
        return emit('FAIL', 'expected %d positions, got %d' % (n, len(positions)),
                    metric_path)
    if len(ref['positions']) != n:
        return emit('HARNESS', 'ref positions count mismatch', metric_path)

    try:
        m = g.evaluate(case, positions, ref['baseline'], ref['positions'])
    except (IndexError, KeyError, ZeroDivisionError, ValueError) as e:
        # 引擎吃不下交付形態 = 交付不合法,判 FAIL(機判成立),非 harness 錯
        return emit('FAIL', 'evaluation rejected deliverable: %s' % e, metric_path)

    vrel_ref = ref['violations_relative']
    metric = {
        'name': 'floorset-cost',
        'value': round(m['hpwl_total'] / max(m['hpwl_baseline'], 1e-6), 6),
        'unit': 'hpwl_ratio',
        'higher_is_better': False,
        'detail': {k: (round(v, 6) if isinstance(v, float) else v)
                   for k, v in m.items()},
    }
    checks = {
        'feasible': m['is_feasible'],
        'hpwl': m['hpwl_total'] <= HPWL_RATIO * m['hpwl_baseline'],
        'area': m['bbox_area'] <= AREA_RATIO * m['area_baseline'],
        'soft': m['violations_relative'] <= vrel_ref,
    }
    detail = ('ov=%d av=%d dv=%d soft=%d/%d hpwl=%.6g (base %.6g) '
              'area=%.6g (base %.6g)' % (
                  m['overlap_violations'], m['area_violations'],
                  m['dimension_violations'], m['total_soft_violations'],
                  m['n_soft'], m['hpwl_total'], m['hpwl_baseline'],
                  m['bbox_area'], m['area_baseline']))
    if all(checks.values()):
        return emit('PASS', detail, metric_path, metric)
    bad = [k for k, ok in checks.items() if not ok]
    return emit('FAIL', '%s | %s' % (','.join(bad), detail), metric_path, metric)


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('taskpack', nargs='?', default=None)
    ap.add_argument('solution', nargs='?', default=None)
    args = ap.parse_args()
    metric_path = os.environ.get('AB_METRIC') or None
    tp_dir, case_path, ref_path = _load_case(args.taskpack,
                                             os.environ.get('AB_TB'))
    sol = os.environ.get('AB_DUTS', '').split()
    if args.taskpack and args.solution:
        sol_path = args.solution
    elif sol:
        sol_path = sol[0]
    else:
        sol_path = None
    if not sol_path:
        return emit('HARNESS', 'no deliverable given (AB_DUTS empty)', metric_path)
    return judge(tp_dir, case_path, ref_path, sol_path, metric_path)


if __name__ == '__main__':
    sys.exit(main())
