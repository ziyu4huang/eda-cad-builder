#!/usr/bin/env python3
"""NetlistBench taskpack 動態雙向自檢 — 走 ab.py 正式 verifier 管線。

單一進程內 import ab.py 逐題呼叫 `_verify_pipeline`(= `ab.py verify` 同一路徑),
2342 題 × 3 交付(官方參考解 / 決定性負控 / 空交付)免 7000 次直譯器啟動。

用法:
  netlistbench_selftest.py --roots <taskpack 根> --results <dir> [--limit N]
判準:good 必 PASS;bad 與 empty 必不 PASS(harness-error 亦算不過)。
任何違例 → 退出 1 並列出;全過 → 退出 0。
"""
import argparse
import glob
import json
import os
import sys
import time
from pathlib import Path

AB_DIR = Path(__file__).resolve().parent
sys.path.insert(0, str(AB_DIR))
import ab  # noqa: E402
import netlistbench_transcribe as NB  # noqa: E402  (mutate_bad 等決定性輔助)


def _make_bad_dirs(root_packs, res):
    """動態合成負控交付目錄(逐題:mutate_bad(good)= 官方 oracle 必判 FAIL)。"""
    bad_root = os.path.join(res, 'bad-delivery')
    os.makedirs(bad_root, exist_ok=True)
    fixture = NB.DEFAULT_FIXTURE
    NB.load_oracle(fixture)   # chdir fixture;之後 cwd 不依賴
    for tp_dir in root_packs:
        cfg = json.load(open(os.path.join(tp_dir, 'private', 'oracle.json')))
        kind, cid = cfg['kind'], cfg['task']
        good_dir = os.path.join(tp_dir, 'selftest', 'good')
        fn = sorted(os.listdir(good_dir))[0]
        good = open(os.path.join(good_dir, fn)).read()
        case = json.load(open(os.path.join(tp_dir, 'private', 'case.json')))
        d = os.path.join(bad_root, cid)
        os.makedirs(d, exist_ok=True)
        with open(os.path.join(d, fn), 'w') as f:
            f.write(NB.mutate_bad(kind, case, good, fixture))
    return bad_root


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('--roots', required=True)
    ap.add_argument('--results', required=True)
    ap.add_argument('--limit', type=int, default=0, help='只跑前 N 題(0 = 全量)')
    args = ap.parse_args()
    root = os.path.abspath(args.roots)
    res = os.path.abspath(args.results)
    packs = sorted(glob.glob(os.path.join(root, '*', 'task.yaml')))
    packs = [os.path.dirname(p) for p in packs]
    if args.limit:
        packs = packs[:args.limit]
    if not packs:
        print('selftest FAIL:roots 內找不到 taskpack:%s' % root)
        return 2
    empty_dir = os.path.join(res, 'empty-delivery')
    os.makedirs(empty_dir, exist_ok=True)
    bad_root = _make_bad_dirs(packs, res)

    bad = []
    n = 0
    t0 = time.time()
    for tp_dir in packs:
        task = os.path.basename(tp_dir)
        tp = ab.load_yaml(os.path.join(tp_dir, 'task.yaml'))
        good = os.path.join(tp_dir, 'selftest', 'good')
        badsol = os.path.join(bad_root, tp['task'])
        for agent, sol, expect in (('st-good', good, 'PASS'),
                                   ('st-bad', badsol, 'FAIL'),
                                   ('st-empty', empty_dir, 'FAIL')):
            n += 1
            try:
                rc, _rd = ab._verify_pipeline(tp_dir, tp, sol, agent, res, '', False)
            except Exception as e:
                rc, expect = 2, expect
                print('  %s/%s: pipeline exception %r' % (task, agent, e))
            got = 'PASS' if rc == 0 else ('FAIL' if rc == 1 else 'ERROR')
            if got != expect:
                bad.append((task, agent, expect, got))
        if n % 300 < 3:
            print('  ...%d/%d runs (%.0fs)' % (n, len(packs) * 3, time.time() - t0))
    print('selftest:%d 題 × 3 = %d runs(%s)— 違例 %d' % (
        len(packs), n, '%.0fs' % (time.time() - t0), len(bad)))
    for t, a, e, g in bad[:50]:
        print('  VIOLATION %s/%s: expect %s got %s' % (t, a, e, g))
    return 1 if bad else 0


if __name__ == '__main__':
    sys.exit(main())
