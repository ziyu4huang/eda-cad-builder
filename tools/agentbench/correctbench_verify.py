#!/usr/bin/env python3
"""CorrectBench judge(全離線;語義照上游 autoline/TB4_eval.py)。

env 契約(ab.py _run_verifiers 同款):
  AB_TB     golden TB 絕對路徑(private/golden_tb.v;唯讀)— 其所在目錄即
            golden_dut.v 與 mutants/ 的根
  AB_DUTS   agent 交付檔(solution/*.v,空白分隔絕對/相對路徑;= testbench)
  AB_LOG    判決 log 路徑(逐 sim 診斷寫入此檔;stdout 只印判定行)
  AB_METRIC 可選 metric JSON 路徑
  AB_SIM_TIMEOUT  單 sim 秒數上限(預設 30;上游 120,實測 golden 解遠低於此)

判準(逐字照上游):
  TB_GEN pass    = 輸出含 "All test cases passed" / "all test cases passed" /
                   "All Test Cases Passed"
  TB_GOLDEN pass = 輸出含 "Mismatches: 0 in " 或 "Hint: Total mismatched samples is 0 out of"
  Eval1: agentTB + golden_dut 編譯+模擬 → TB_GEN pass,否則 FAIL
  Eval2: 逐 mutant m:goldenTB + m 與 agentTB + m 各得 pass/fail;兩者不同 → 該 mutant 失格;
         全部一致才 PASS。編譯失敗 = fail(上游 try/except 同語義;兩側皆敗 = 一致 = 過)

輸出契約(verifiers/ 慣例):
  stdout "PASS correctbench ..." / "FAIL: correctbench ..." / "HARNESS correctbench ..."
  exit 0 / 1(tb-fail)/ 2(harness-error:golden 側編譯不過或 judge 自身異常)
"""

import glob
import json
import os
import shutil
import subprocess
import sys

TB_GEN_PASS = ["All test cases passed", "all test cases passed", "All Test Cases Passed"]
TB_GOLDEN_PASS = ["Mismatches: 0 in ", "Hint: Total mismatched samples is 0 out of"]
SIM_TIMEOUT = int(os.environ.get("AB_SIM_TIMEOUT", "30"))
MUTANT_GLOB = "mut*.v"


def die_harness(msg):
    print("HARNESS correctbench %s" % msg)
    sys.exit(2)


def which_or_die(name):
    p = shutil.which(name)
    if not p:
        die_harness("%s 不在 PATH(需 stage 工具鏈環境)" % name)
    return p


def run_sim(workdir, tb_files, sim_tag, logf):
    """官方語義:dir 內放 TB+DUT,iverilog -g2012 全檔編譯 → vvp;回 (pass, err_tail)。
    pass = 編譯 rc0 且 vvp rc0(上游 run_info haserror 語義);判準字串由呼叫者對 out 檢查。"""
    shutil.rmtree(workdir, ignore_errors=True)   # 舊產物(run.vvp、sim_out)不清會混進編譯
    os.makedirs(workdir, exist_ok=True)
    vvp_bin = which_or_die("vvp")
    iv_bin = which_or_die("iverilog")
    out_path = os.path.join(workdir, "sim_out.txt")
    # 檔案全部複製進 workdir(上遊 run_in_dir 同款;避免 cwd 相對引用)
    for i, src in enumerate(tb_files):
        dst = os.path.join(workdir, "f%02d_%s" % (i, os.path.basename(src)))
        shutil.copyfile(src, dst)
    files = sorted(os.listdir(workdir))
    compile_cmd = [iv_bin, "-g2012", "-o", "run.vvp"] + files
    try:
        c = subprocess.run(compile_cmd, cwd=workdir, capture_output=True, text=True,
                           timeout=SIM_TIMEOUT)
    except subprocess.TimeoutExpired:
        logf.write("[%s] compile timeout(%ds)\n" % (sim_tag, SIM_TIMEOUT))
        return False, "compile timeout"
    if c.returncode != 0:
        logf.write("[%s] compile FAILED\n%s%s\n" % (sim_tag, c.stdout, c.stderr))
        return False, (c.stderr or c.stdout).strip().splitlines()[-1:] and (c.stderr or c.stdout).strip().splitlines()[-1] or ""
    try:
        r = subprocess.run([vvp_bin, "run.vvp"], cwd=workdir, capture_output=True, text=True,
                           timeout=SIM_TIMEOUT)
    except subprocess.TimeoutExpired:
        logf.write("[%s] sim timeout(%ds)\n" % (sim_tag, SIM_TIMEOUT))
        return False, "sim timeout"
    with open(out_path, "w") as f:
        f.write(r.stdout)
    logf.write("[%s] vvp rc=%d out_tail=%r\n" % (sim_tag, r.returncode, r.stdout[-200:]))
    if r.returncode != 0:
        return False, "vvp rc=%d" % r.returncode
    return True, r.stdout


def passed(out, keys):
    return any(k in out for k in keys)


def main():
    ab_tb = os.environ.get("AB_TB", "")
    duts = [p for p in os.environ.get("AB_DUTS", "").split() if p]
    log_path = os.environ.get("AB_LOG") or "log-correctbench.txt"
    metric_path = os.environ.get("AB_METRIC", "")

    if not ab_tb or not os.path.isfile(ab_tb):
        die_harness("AB_TB 缺或不存在")
    if not duts:
        print("FAIL: correctbench 交付為空(solution 無 *.v)")
        sys.exit(1)
    duts = [os.path.abspath(p) if not os.path.isabs(p) else p for p in duts]
    missing = [p for p in duts if not os.path.isfile(p)]
    if missing:
        print("FAIL: correctbench 交付檔不存在:%s" % missing[0])
        sys.exit(1)

    root = os.path.dirname(os.path.abspath(ab_tb))
    golden_tb = ab_tb
    golden_dut = os.path.join(root, "golden_dut.v")
    mutants_dir = os.path.join(root, "mutants")
    if not os.path.isfile(golden_dut):
        die_harness("golden_dut.v 不存在於 %s" % os.path.relpath(root))
    mutants = sorted(glob.glob(os.path.join(mutants_dir, MUTANT_GLOB)))
    if not mutants:
        die_harness("mutants/ 無 %s" % MUTANT_GLOB)
    # 白盒檢查:pack 內 golden 側必須自洽(golden TB 過 golden DUT)— 否則是 harness 壞
    log_dir = os.path.dirname(os.path.abspath(log_path))
    os.makedirs(log_dir, exist_ok=True)
    with open(log_path, "a") as logf:
        work = os.path.abspath("cb-golden-selfcheck")
        g_ok, g_out = run_sim(work, [golden_tb, golden_dut], "golden-selfcheck", logf)
        if not (g_ok and passed(g_out, TB_GOLDEN_PASS)):
            die_harness("golden TB 對 golden DUT 不過(pack 壞,見 %s)"
                        % os.path.relpath(log_path))
        # Eval1
        work = os.path.abspath("cb-eval1")
        a_ok, a_out = run_sim(work, duts + [golden_dut], "eval1", logf)
        eval1 = a_ok and passed(a_out, TB_GEN_PASS)
        # Eval2
        disagree = []
        for mp in mutants:
            name = os.path.basename(mp)
            wg = os.path.abspath("cb-eval2/g/%s" % name)
            wa = os.path.abspath("cb-eval2/a/%s" % name)
            gp, go = run_sim(wg, [golden_tb, mp], "gold-" + name, logf)
            g_pass = gp and passed(go, TB_GOLDEN_PASS)
            ap, ao = run_sim(wa, duts + [mp], "agent-" + name, logf)
            a_pass = ap and passed(ao, TB_GEN_PASS)
            if g_pass != a_pass:
                disagree.append((name, g_pass, a_pass))
        n = len(mutants)
        agree = n - len(disagree)
        # 收尾:wave.vcd(golden TB 的 $dumpvars)不清會堆在 run dir
        for junk in ("wave.vcd",):
            p = os.path.join(os.path.abspath("."), junk)
            if os.path.isfile(p):
                os.remove(p)
    if metric_path:
        with open(metric_path, "w") as f:
            json.dump({"value": round(agree / n, 4), "unit": "mutants-agreed",
                       "higher_is_better": True,
                       "detail": {"mutants": n, "disagree": len(disagree),
                                  "eval1": bool(eval1)}}, f)
    if not eval1:
        print("FAIL: correctbench Eval1 未過(golden DUT 上無通過字串;詳見 log)")
        sys.exit(1)
    if disagree:
        for name, g, a in disagree[:5]:
            print("FAIL: correctbench mutant %s golden=%s agent=%s(判決不一致)"
                  % (name, g, a))
        print("FAIL: correctbench Eval2 %d/%d 一致" % (agree, n))
        sys.exit(1)
    print("PASS correctbench eval1=pass mutants-agreed=%d/%d" % (agree, n))
    sys.exit(0)


if __name__ == "__main__":
    main()
