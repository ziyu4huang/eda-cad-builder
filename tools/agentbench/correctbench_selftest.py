#!/usr/bin/env python3
"""CorrectBench 動態自檢(三層之動態層;S0/靜態層在 correctbench_transcribe.py)。

- 正控:selftest/good_tb.v(golden TB + 判決 banner = 官方等級解)必 PASS
- 負控:selftest/stub_tb.v(退化 TB,不例化 DUT、無條件印通過字串)必不 PASS
        selftest/stub_broken_tb.v(語法壞 TB)必不 PASS(抽樣)
- stub 全量掃描須 0 PASS(對偶證據)
- DYNAMIC_REJECT 表新鮮度:表內題重建臨時 pack 後重跑正控,必仍不 PASS(過了 = 表過期)
- 預算對照:task.yaml budget.seconds 必 ≥ 5 × 正控最大 wall(取 4–5× 餘裕慣例)

用法(bash -c 'source builder/common.sh; PATH=…' 內跑):
  python3 tools/agentbench/correctbench_selftest.py [--limit N] [--skip-broken-scan]
rc 0 = 全綠。
"""

import argparse
import json
import os
import shutil
import subprocess
import sys
import time

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import correctbench_transcribe as T  # noqa: E402


def run_judge(tp_dir, deliverable, workroot, tag):
    """以 ab.py _run_verifiers 的 env 契約跑 correctbench_verify.py。回 (rc, wall, log)。"""
    env = dict(os.environ)
    env["AB_TB"] = os.path.abspath(os.path.join(tp_dir, "private/golden_tb.v"))
    env["AB_DUTS"] = " ".join(os.path.abspath(p) for p in deliverable)
    env["AB_LOG"] = os.path.abspath(os.path.join(workroot, "log-%s.txt" % tag))
    env["AB_METRIC"] = os.path.abspath(os.path.join(workroot, "metric-%s.json" % tag))
    rundir = os.path.join(workroot, "run-" + tag)
    shutil.rmtree(rundir, ignore_errors=True)
    os.makedirs(rundir, exist_ok=True)
    t0 = time.time()
    p = subprocess.run([sys.executable, os.path.join(HERE, "correctbench_verify.py")],
                       cwd=rundir, env=env, capture_output=True, text=True, timeout=1800)
    tail = (p.stdout + "\n" + p.stderr).strip()[-300:]
    with open(env["AB_LOG"] + ".stdout", "w") as f:
        f.write("rc=%d\n%s\n" % (p.returncode, tail))
    return p.returncode, round(time.time() - t0, 2), env["AB_LOG"]


def fresh_table_task(t, sha, workroot):
    """DYNAMIC_REJECT 表內題:重建臨時 pack,回 pack dir(不產出)。"""
    d = os.path.join(workroot, "reject-probe", t["task_id"])
    T.render(t["task_id"], t, sha, os.path.dirname(d))
    return d


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--pack", default="tools/agentbench/taskpack/correctbench")
    ap.add_argument("--fixture", default="vendor/src/correctbench-fixture")
    ap.add_argument("--limit", type=int, default=0, help="只跑前 N 題(抽樣;0=全量)")
    ap.add_argument("--skip-broken-scan", action="store_true")
    ap.add_argument("--workroot", default="_builds/correctbench-selftest")
    args = ap.parse_args()

    os.makedirs(args.workroot, exist_ok=True)
    tasks = sorted(n for n in os.listdir(args.pack)
                   if os.path.isdir(os.path.join(args.pack, n))
                   and os.path.isfile(os.path.join(args.pack, n, "task.yaml")))
    if not tasks:
        sys.exit("pack 無題目(先跑 make_correctbench_taskpack.sh)")
    if args.limit:
        tasks = tasks[: args.limit]

    fails, walls, metrics = [], [], []
    for i, tid in enumerate(tasks, 1):
        td = os.path.join(args.pack, tid)
        rc_g, w_g, _ = run_judge(td, [os.path.join(td, "selftest/good_tb.v")],
                                 args.workroot, "%s-good" % tid)
        walls.append(w_g)
        if rc_g != 0:
            fails.append((tid, "good 正控未過(rc=%d)" % rc_g))
            print("[%d/%d] %s good FAIL rc=%d" % (i, len(tasks), tid, rc_g))
            continue
        rc_s, _, _ = run_judge(td, [os.path.join(td, "selftest/stub_tb.v")],
                               args.workroot, "%s-stub" % tid)
        if rc_s == 0:
            fails.append((tid, "stub 負控竟然 PASS(無鑑別力)"))
            print("[%d/%d] %s stub PASS(應 FAIL)" % (i, len(tasks), tid))
            continue
        if not args.skip_broken_scan and i <= 10:
            rc_b, _, _ = run_judge(td, [os.path.join(td, "selftest/stub_broken_tb.v")],
                                   args.workroot, "%s-broken" % tid)
            if rc_b == 0:
                fails.append((tid, "broken stub 竟然 PASS"))
                continue
        mf = os.path.join(args.workroot, "metric-%s-good.json" % tid)
        try:
            metrics.append(json.load(open(mf))["value"])
        except (OSError, ValueError, KeyError):
            pass
        print("[%d/%d] %s ok(good wall %.2fs)" % (i, len(tasks), tid, w_g))

    # DYNAMIC_REJECT 表新鮮度
    pin = open(os.path.join(args.fixture, "PIN.txt"), encoding="utf-8").read()
    import re as _re
    sha = _re.search(r"^commit:\s*([0-9a-f]{40})", pin, _re.M).group(1)
    data = T.load_jsonl(os.path.join(args.fixture, "data/HDLBits/HDLBits_data.jsonl"), T.DATA_KEYS)
    muts = {d["task_id"]: d["mutants"] for d in
            T.load_jsonl(os.path.join(args.fixture, "data/HDLBits/HDLBits_data_mutants.jsonl"),
                         T.MUT_KEYS)}
    for tid, why in sorted(T.DYNAMIC_REJECT.items()):
        d = next((x for x in data if x["task_id"] == tid), None)
        if d is None:
            fails.append((tid, "拒收表:上游已無此題(表過期,應除名)"))
            continue
        t = T.parse_task(d, muts[tid])
        probe = fresh_table_task(t, sha, args.workroot)
        # NO_DISCRIM 類的新鮮度:good 必 PASS 且 stub 必 PASS(仍無鑑別力);
        # stub 開始 FAIL = 判決層長出鑑別力 → 表過期,應除名回收。
        rc_g, _, _ = run_judge(probe, [os.path.join(probe, "selftest/good_tb.v")],
                               args.workroot, "%s-rejectprobe" % tid)
        rc_s, _, _ = run_judge(probe, [os.path.join(probe, "selftest/stub_tb.v")],
                               args.workroot, "%s-rejectprobe-stub" % tid)
        if rc_g != 0:
            fails.append((tid, "拒收表過期:正控現在 FAIL 了(資料或判決層變了;重審)"))
        elif rc_s != 0:
            fails.append((tid, "拒收表過期:stub 現在會 FAIL(有鑑別力了,應除名回收)"))
        else:
            print("[reject] %s 仍拒收(%s)— 表新鮮" % (tid, why.split(";")[0]))

    # 預算對照:正控最大 wall × 5 必 ≤ task.yaml budget
    max_wall = max(walls) if walls else 0
    undersized = []
    for tid in tasks:
        y = open(os.path.join(args.pack, tid, "task.yaml")).read()
        for line in y.splitlines():
            if line.strip().startswith("seconds:"):
                b = int(line.split(":")[1])
                if 5 * max_wall > b:
                    undersized.append((tid, b))
                break

    print("=" * 60)
    print("tasks=%d fails=%d max-good-wall=%.2fs 5x=%.0fs mean-metric=%.3f"
          % (len(tasks), len(fails), max_wall, 5 * max_wall,
             sum(metrics) / len(metrics) if metrics else -1))
    if undersized:
        print("預算不足(5×max wall > budget)的題:%d(例:%s)" % (len(undersized), undersized[:3]))
    for tid, why in fails:
        print("FAIL %s: %s" % (tid, why))
    sys.exit(1 if fails or undersized else 0)


if __name__ == "__main__":
    main()
