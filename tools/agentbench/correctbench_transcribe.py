#!/usr/bin/env python3
"""CorrectBench taskpack 決定性轉錄器(鐵則 3)。

來源:vendor/src/correctbench-fixture/(pin 見其 PIN.txt;MIT,授權閘已過)
上游:AutoBench/CorrectBench(DATE 2025「CorrectBench」,arXiv 2411.08510)
資料:data/HDLBits/HDLBits_data.jsonl(156 題:description / header / module_code /
      testbench)+ HDLBits_data_mutants.jsonl(task_id -> mutants[])

機判面(全離線、iverilog 機判;語義照上游 autoline/TB4_eval.py):
  Eval1 — agent TB + golden DUT(top_module)編譯 + 模擬,輸出含
          "all test cases passed"(大小寫三變體,照上游 TC_PASS_CHECK_LIST_TB_GEN)
  Eval2 — 逐 mutant:agent TB 判決必須與 golden TB 判決一致
          (上游 mutant_pass = (g==a);golden TB 判準 = "Mismatches: 0 in ")

決定性:同快取重跑 byte-identical(--check);產物只寫 repo 相對路徑。
S0 單元自檢恆開:對合成樣本立斷言(解析 / banner 改寫 / 拒收路徑),不過即中止。
靜態 fail-closed:形態不明 / 錨點不符 / mutant 非自含 module → 逐題(逐 mutant)拒收印原因。

DYNAMIC_REJECT:動態自檢(tools/agentbench/correctbench_selftest.py)發現「官方等級解
在此 harness 不過」的題,整題不產出;--selftest 驗表新鮮(表內題正控必仍不過)。
"""

import argparse
import hashlib
import json
import os
import re
import sys

# ---- 上游判準字串(照抄 autoline/TB4_eval.py,不得改動)---------------------
TB_GEN_PASS = ["All test cases passed", "all test cases passed", "All Test Cases Passed"]
TB_GOLDEN_PASS = ["Mismatches: 0 in ", "Hint: Total mismatched samples is 0 out of"]
ANCHOR = "Mismatches: %1d in %1d samples"   # golden TB 判決行(156/156 題各恰一次,普查 2026-12-20)

DATA_KEYS = {"task_id", "task_number", "description", "header", "module_code", "testbench"}
MUT_KEYS = {"task_id", "mutants"}

# 動態拒收表:整題不產出(原因 + 證據 + 驗證日)。
# 類別 = NO_DISCRIM(golden TB 對全部 kept mutant 判 pass → 無鑑別力,退化題):
#   freshness 檢查(correctbench_selftest.py)= 重跑 good 必 PASS 且 stub 必 PASS
#   (stub 開始 FAIL = 判決層長出鑑別力 → 表過期,應除名回收)。
DYNAMIC_REJECT = {
    "2014_q3fsm": "NO_DISCRIM:golden TB 對全部 10 個 kept mutant 判 pass(Mismatches: 0 in "
                  "1414 samples,log _builds/correctbench-selftest/log-2014_q3fsm-stub.txt;"
                  "mutant 全為功能等效變體;stub 負控 PASS;2026-12-20 darwin/arm64)",
    "review2015_fancytimer": "NO_DISCRIM:golden TB 對全部 kept mutant 判 pass(Mismatches: 0 "
                             "in 235447 samples,同上 log;stub 負控 PASS;2026-12-20 darwin/arm64)",
    "zero": "NO_DISCRIM:golden TB 對全部 5 個 kept mutant 判 pass(Mismatches: 0 in 20 "
            "samples,同上 log;mutant 全為功能等效變體;stub 負控 PASS;2026-12-20 darwin/arm64)",
}

PACK_HEADER = "# CorrectBench 轉錄題(鐵則 3;tools/make_correctbench_taskpack.sh 產生)\n"


# ---- 資料載入與靜態驗證 ------------------------------------------------------

class Reject(Exception):
    pass


def load_jsonl(path, keys):
    out = []
    with open(path, "r", encoding="utf-8") as f:
        for ln, line in enumerate(f, 1):
            line = line.strip()
            if not line:
                continue
            d = json.loads(line)
            if not isinstance(d, dict) or set(d.keys()) != keys:
                raise Reject("%s:%d 形態不明:keys=%s(期望 %s)"
                             % (os.path.relpath(path), ln, sorted(d.keys()), sorted(keys)))
            out.append(d)
    return out


_ID_RE = re.compile(r"^[A-Za-z0-9_]+$")
_MODULE_RE = re.compile(r"\bmodule\s+top_module\b[^;]*;")
_ENDMODULE_RE = re.compile(r"\bendmodule\b")


def check_dut(task_id, mc):
    if len(re.findall(r"\bmodule\b", mc)) != 1:
        raise Reject("golden DUT module 數 != 1")
    if not _MODULE_RE.search(mc) or not _ENDMODULE_RE.search(mc):
        raise Reject("golden DUT 非單一自含 top_module")
    if not mc.strip().endswith("endmodule"):
        raise Reject("golden DUT 尾端非 endmodule")
    if mc.strip().find("endmodule") != mc.strip().rfind("endmodule"):
        raise Reject("golden DUT 含多個 endmodule")


def check_tb(task_id, tb):
    if "`timescale" not in tb:
        raise Reject("golden TB 無 timescale")
    if tb.count(ANCHOR) != 1:
        raise Reject("golden TB 判決行 ANCHOR 出現 %d 次(期望 1)" % tb.count(ANCHOR))
    if tb.count("final begin") != 1:
        raise Reject("golden TB final begin 出現 %d 次(期望 1)" % tb.count("final begin"))
    if not re.search(r"\bmodule\s+reference_module\b", tb):
        raise Reject("golden TB 無 reference_module")
    if not re.search(r"\btop_module\s+\w+\s*\(", tb):
        raise Reject("golden TB 未例化 top_module")


def check_mutant(idx, m):
    """回 (ok, reason)。mutant 必須是自含的 module top_module(上游 Eval2 對編譯不過的
    mutant 兩側皆 fail → 等效 no-op;轉錄直接剔除並留痕,語義不變)。"""
    if len(re.findall(r"\bmodule\b", m)) != 1:
        return False, "非自含 module(diff 片段或 0/多 module)"
    if not _MODULE_RE.search(m):
        return False, "module 名不是 top_module"
    if len(_ENDMODULE_RE.findall(m)) != 1 or not m.strip().endswith("endmodule"):
        return False, "endmodule 數非 1(形態不明;上游語義下等效 no-op,剔除)"
    return True, ""


TB_FIX_FWD_WIRE = ("\twire tb_match;\t\t// Verification\n"
                   "\twire tb_mismatch = ~tb_match;\n")
TB_FIX_ANCHOR = ('\tinitial begin \n\t\t$dumpfile("wave.vcd");\n')


def fix_golden_tb(tb):
    """TB_FIX(記錄於 NOTICE):golden TB 的 `$dumpvars(... tb_mismatch ...)` initial 在
    `wire tb_mismatch` 宣告之前 — iverilog 13 elaboration 綁不到(Unable to bind wire/reg/
    memory `tb_mismatch` in `tb`)。修法 = 把兩行 wire 宣告移到該 initial 之前(SV 語義
    等價;實證:golden DUT 重跑 Mismatches: 0 不變)。形態不符即拒收(fail-closed)。"""
    if tb.count(TB_FIX_FWD_WIRE) != 1:
        raise Reject("TB_FIX 錨點(wire tb_match/tb_mismatch 對)出現 %d 次"
                     % tb.count(TB_FIX_FWD_WIRE))
    if tb.count(TB_FIX_ANCHOR) != 1:
        raise Reject("TB_FIX 錨點($dumpfile initial)出現 %d 次" % tb.count(TB_FIX_ANCHOR))
    if tb.index(TB_FIX_FWD_WIRE) < tb.index(TB_FIX_ANCHOR):
        return tb   # 已是宣告在前,免修
    return tb.replace(TB_FIX_FWD_WIRE, "") \
             .replace(TB_FIX_ANCHOR, TB_FIX_FWD_WIRE + TB_FIX_ANCHOR)


def banner_good_tb(tb):
    """正控交付物 = golden TB + 判決 banner:模擬結束時若 0 mismatch 印
    "all test cases passed"(與上游 TB_GEN 判準接軌;語義 = golden TB 的判決,
    由動態自檢驗證:golden DUT 必印、被抓 mutant 必不印)。"""
    lines = tb.split("\n")
    out = []
    hit = 0
    for line in lines:
        out.append(line)
        if ANCHOR in line:
            hit += 1
            ind = line[: len(line) - len(line.lstrip())]
            out.append(ind + 'if (stats1.errors == 0) $display("all test cases passed");')
    if hit != 1:
        raise Reject("banner 插入點 %d 處(期望 1)" % hit)
    return "\n".join(out)


STUB_TB = """`timescale 1 ps/1 ps
// 負控 stub:不例化 DUT、無條件印通過字串(退化 TB;正確的判決層必須判 FAIL)
module tb();
    initial begin
        $display("all test cases passed");
        $finish;
    end
endmodule
"""

STUB_BROKEN_TB = "`timescale 1 ps/1 ps\nmodule tb();\n    initial begin\n        begn\n    end\nendmodule\n"


def parse_task(d, mutants):
    """靜態解析單題 → 產物 dict;形態不明 raise Reject。"""
    tid = d["task_id"]
    if not isinstance(tid, str) or not _ID_RE.match(tid):
        raise Reject("task_id 形態不明:%r" % (tid,))
    if not isinstance(d["task_number"], int):
        raise Reject("task_number 非整數")
    for k in ("description", "header", "module_code", "testbench"):
        if not isinstance(d[k], str) or not d[k].strip():
            raise Reject("欄位 %s 空或非字串" % k)
    check_dut(tid, d["module_code"])
    tb_fixed = fix_golden_tb(d["testbench"])
    check_tb(tid, tb_fixed)
    if not isinstance(mutants, list) or not mutants:
        raise Reject("mutants 空或非 list")
    kept, dropped = [], []
    for i, m in enumerate(mutants):
        if not isinstance(m, str) or not m.strip():
            raise Reject("mutant %d 空或非字串(形態不明,整題拒收)" % i)
        ok, why = check_mutant(i, m)
        if ok:
            kept.append((i, m))
        else:
            dropped.append((i, why))
    if not kept:
        raise Reject("全部 mutant 皆非自含 module(無可評 mutant)")
    return {
        "task_id": tid,
        "task_number": d["task_number"],
        "description": d["description"].strip(),
        "header": d["header"],
        "dut": d["module_code"],
        "golden_tb": tb_fixed,
        "good_tb": banner_good_tb(tb_fixed),
        "mutants": kept,
        "mutants_dropped": dropped,
    }


# ---- 產物 render(全部 repo 相對路徑;byte-deterministic)---------------------

NOTICE_TMPL = """# CorrectBench — {tid}

- 來源:AutoBench/CorrectBench(commit {sha},master;快取 `vendor/src/correctbench-fixture/`,pin 記錄見該目錄 `PIN.txt`)
- 授權:**MIT**(上游 repo LICENSE 本體;本題資料轉錄自 `data/HDLBits/`,沿用 MIT)
- 論文:CorrectBench:Automatic Testbench Generation with Functional Self-Correction using LLMs for HDL Design(arXiv 2411.08510,DATE 2025)

## 題面與評分

題面(`public/spec.md`)= 上游 task 的 `description` + DUT `header`(上游以 spec 為唯一輸入;
DUT 模組名固定 `top_module`)。agent 交付 = self-checking Verilog testbench(`solution/*.v`),
契約照上游 prompt:設計正確時輸出必含 "all test cases passed"(大小寫不敏感三變體,
照上游 `TC_PASS_CHECK_LIST_TB_GEN`)。

評分(全離線、iverilog 機判;語義照上游 `autoline/TB4_eval.py`):

1. **Eval1**:交付 TB + golden DUT(上游 `module_code`,HDLBits 已知正解)編譯 + 模擬,
   輸出含通過字串 → 否則 FAIL。
2. **Eval2**:逐 mutant(`private/mutants/`,上游 `HDLBits_data_mutants.jsonl`)交付 TB
   判決必須與 golden TB 判決一致(上游 `mutant_pass = (TBgolden_pass == TBgen_pass)`;
   golden TB 判準 = `Mismatches: 0 in `,上游 `TC_PASS_CHECK_LIST_TB_GOLDEN`)。
   交付 TB 在 golden TB 抓到的 mutant 上放行 → FAIL(退化 TB 過不了這關)。

上游對編譯不過的 mutant 兩側皆 fail(等效 no-op);此類 mutant 轉錄時剔除並記錄如下,
語義不變。上游 sim timeout = 120s/sim;本 pack 30s/sim(實測 golden 解單 sim wall 遠低於此,
證據見產生器報告)。golden TB 原文含 `$dumpvars` → 模擬落 `wave.vcd` 於 run dir(上游
`clean_wave_vcd` 同款行為;judge 收尾清除)。

## 本題轉錄差異(上游原文 → 本 pack)

- private/golden_dut.v = 上游 `module_code` 原文逐字。
- private/golden_tb.v = 上游 `testbench` 逐字 + 一處 TB_FIX:`$dumpvars(... tb_mismatch ...)`
  的 initial 在 `wire tb_mismatch` 宣告之前,iverilog 13 elaboration 綁不到(Unable to bind
  `tb_mismatch` in `tb`)→ 兩行 wire 宣告移到該 initial 前(SV 語義等價;golden DUT 重跑
  判決不變)。上游自述用「支援 1800-2012 的最新 iverilog」,此為版本差異已記錄。
- 剔除的 mutant(上游等效 no-op,見上):{dropped}
- selftest/good_tb.v = golden TB + 判決 banner(`stats1.errors == 0` 時補印通過字串);
  動態自檢驗證:golden DUT 必 PASS、golden TB 抓到的 mutant 必不 PASS。
- selftest/stub_tb.v / stub_broken_tb.v = 負控(退化 TB / 語法壞 TB),判決層必判 FAIL。
- 上游 sim 判準字串、mutant 一致性語義逐字照抄;未採用上游 Eval2b(GPT 生成的 RTL 參考,
  需 LLM 呼叫、非離線機判面)。
"""

SPEC_TMPL = """# {tid}

{desc}

## DUT 介面

```verilog
{header}
```

## 任務

為上述 DUT(模組名固定 `top_module`)寫一個 self-checking Verilog testbench:
產生刺激、比對預期輸出;**所有測例通過時,模擬輸出必須含 "all test cases passed"**
(任一測例失敗則不得印出)。評分環境 = Icarus Verilog(`iverilog -g2012` + `vvp`)。
交付 = `solution/` 下的 `*.v`(僅 testbench,不需含 DUT)。

(授權與來源見 `NOTICE.md`;題面轉錄自 CorrectBench / HDLBits,MIT。)
"""

TASK_YAML_TMPL = """{hdr}# 評分 = Eval1(golden DUT 必過)+ Eval2(逐 mutant 與 golden TB 判決一致;上游 TB4_eval 語義)。
# judge:tools/agentbench/correctbench_verify.py(殼 = tools/agentbench/verifiers/correctbench.sh,
# 以 stage 的 python3 / iverilog 呼叫)。private/golden_tb.v 的目錄即 golden_dut.v 與 mutants/ 的根。
task: "{tid}"   # 加引號:純數字題名(7420 / 7458)否則被 YAML 讀成 int,ab.py 組路徑時 TypeError
bench: correctbench
profile: core
budget:
  seconds: {budget}
verifiers:
  - name: correctbench
    tb: private/golden_tb.v      # judge 讀它取得 golden TB;同時是 Eval2 的 golden 判決基準
    top: tb
    dut: solution/*.v            # agent 交付 = testbench(可以有 多檔,judge 全部一起編)
validity:
  - glob: solution/*.v
hidden:
  - private/golden_dut.v
  - private/golden_tb.v
  - private/mutants/
"""


def render(tid, t, sha, out_root):
    td = os.path.join(out_root, tid)
    for sub in ("public", "private/mutants", "selftest"):
        os.makedirs(os.path.join(td, sub), exist_ok=True)
    dropped = "; ".join("mutant#%d(%s)" % (i, w) for i, w in t["mutants_dropped"]) or "無"
    budget = task_budget(t)
    files = {
        "task.yaml": TASK_YAML_TMPL.format(
            hdr=PACK_HEADER, tid=t["task_id"], budget=budget),
        "NOTICE.md": NOTICE_TMPL.format(tid=t["task_id"], sha=sha, dropped=dropped),
        "public/spec.md": SPEC_TMPL.format(
            tid=t["task_id"], desc=t["description"], header=t["header"].rstrip("\n")),
        "private/golden_dut.v": t["dut"],
        "private/golden_tb.v": t["golden_tb"],
        "selftest/good_tb.v": t["good_tb"],
        "selftest/stub_tb.v": STUB_TB,
        "selftest/stub_broken_tb.v": STUB_BROKEN_TB,
    }
    for i, m in t["mutants"]:
        files["private/mutants/mut%03d.v" % (i + 1)] = m
    files["private/mutants/INDEX.txt"] = "".join(
        "mut%03d.v\t上游 mutants[%d]\n" % (i + 1, i) for i, _ in t["mutants"])
    if t["mutants_dropped"]:
        files["private/mutants/DROPPED.txt"] = "".join(
            "上游 mutants[%d]: %s\n" % (i, w) for i, w in t["mutants_dropped"])
    for rel, text in files.items():
        with open(os.path.join(td, rel), "w", encoding="utf-8", newline="\n") as f:
            f.write(text)


def task_budget(t):
    """預算秒數 = (1 + mutant 數) sim × 30s sim-timeout × 1.5 餘裕,下限 120。
    依據:正控實測單 sim wall ≪ 1s(見產生器報告);agent 解可能慢得多,
    每個 sim 給到上游 timeout(120s)的一半再帶全域 1.5× 餘裕。"""
    n_sims = 1 + len(t["mutants"])
    return max(120, int(n_sims * 30 * 1.5))


# ---- pack 層產物 -------------------------------------------------------------

REJECTS_MD = """# CorrectBench 拒收題留痕

靜態拒收(轉錄時 fail-closed;形態不明或資料缺陷):

{static_rejects}

動態拒收表(DYNAMIC_REJECT;正控不過、整題不產出;`--selftest` 驗表新鮮):

{dynamic_rejects}
"""


def render_rejects(out_root, static_rejects):
    if static_rejects:
        body = "\n".join("- `%s`: %s" % (k, v) for k, v in sorted(static_rejects.items()))
    else:
        body = "(無)"
    if DYNAMIC_REJECT:
        dyn = "\n".join("- `%s`: %s" % (k, v) for k, v in sorted(DYNAMIC_REJECT.items()))
    else:
        dyn = "(空)"
    with open(os.path.join(out_root, "REJECTS.md"), "w", encoding="utf-8", newline="\n") as f:
        f.write(REJECTS_MD.format(static_rejects=body, dynamic_rejects=dyn))


def render_readme(out_root, sha, n_pack, n_static, n_dyn, total_mut, total_dropped, max_budget):
    txt = """# CorrectBench taskpack(轉錄產物;勿手改 — tools/make_correctbench_taskpack.sh)

- 收錄 {n_pack} 題(上游 156 題;靜態拒收 {n_static}、動態拒收 {n_dyn},見 `REJECTS.md`)
- 授權 MIT(上游 commit {sha};`vendor/src/correctbench-fixture/PIN.txt`)
- 機判面:Eval1(golden DUT)+ Eval2(mutant 判決一致);judge =
  `tools/agentbench/correctbench_verify.py`;殼 = `tools/agentbench/verifiers/correctbench.sh`
  (以 stage 的 python3 / iverilog 執行 judge)
- 正控 = `selftest/good_tb.v`(golden TB + banner)必 PASS;負控 = `selftest/stub_tb.v`、
  `selftest/stub_broken_tb.v` 必 FAIL
- 每題 budget.seconds = (1+mutant 數)×30s(sim timeout)×1.5,下限 120;本批最大 {max_budget}s
- 上游 mutant 總數 {total_mut},轉錄保留 {kept}(剔除 = 編譯不過的 diff 片段,上游語義下等效 no-op)
"""
    kept = total_mut - total_dropped
    with open(os.path.join(out_root, "README.md"), "w", encoding="utf-8", newline="\n") as f:
        f.write(txt.format(n_pack=n_pack, n_static=n_static, n_dyn=len(DYNAMIC_REJECT),
                           sha=sha[:12], max_budget=max_budget,
                           total_mut=total_mut, kept=kept))


# ---- S0 單元自檢(恆開;不過即中止)------------------------------------------

def s0_selfcheck():
    ok = True

    def want(cond, msg):
        nonlocal ok
        if not cond:
            sys.stderr.write("S0 FAIL: %s\n" % msg)
            ok = False

    # 合成樣本:最小 DUT / TB / mutants
    dut = "module top_module (input a, output y);\n  assign y = ~a;\nendmodule\n"
    tb = ("`timescale 1 ps/1 ps\n"
          "module reference_module (input a, output y);\n  assign y = ~a;\nendmodule\n"
          "module tb();\n  reg a; wire y_ref, y_dut;\n"
          + TB_FIX_ANCHOR + "  $dumpvars(1, tb_mismatch);\n" + TB_FIX_FWD_WIRE +
          "  final begin\n"
          '    $display("Mismatches: %1d in %1d samples", stats1.errors, stats1.clocks);\n'
          "  end\n"
          "  top_module u (.a(a), .y(y_dut));\nendmodule\n")
    d = {"task_id": "s0_sample", "task_number": 1, "description": "x", "header": dut.split("\n")[0] + "\n",
         "module_code": dut, "testbench": tb}
    m_ok = "module top_module (input a, output y);\n  assign y = a;\nendmodule\n"
    m_snip = "// Change: y = a\nwire y = a;\n"
    m_badname = "module foo ();\nendmodule\n"
    m_multi = "module top_module ();\nendmodule\nmodule top_module ();\nendmodule\n"
    t = parse_task(d, [m_ok, m_snip, m_badname, m_multi])
    want(t["task_id"] == "s0_sample", "parse_task task_id")
    want(len(t["mutants"]) == 1 and t["mutants"][0][0] == 0, "mutant 白名單應只剩 #0")
    want([i for i, _ in t["mutants_dropped"]] == [1, 2, 3], "mutant 剔除留痕(idx)")
    # banner:插入後恰一處通過字串、原文判決行保留
    g = t["good_tb"]
    want(g.count('if (stats1.errors == 0) $display("all test cases passed");') == 1, "banner 恰一處")
    want(g.count(ANCHOR) == 1, "banner 後 ANCHOR 保留")
    want(g.index('if (stats1.errors == 0)') > g.index(ANCHOR), "banner 在判決行後")
    # 拒收路徑
    for name, mm in (("snip-only", [m_snip]), ("empty", [])):
        try:
            parse_task(d, mm)
            want(False, "應拒收:%s" % name)
        except Reject:
            pass
    bad = dict(d); bad["task_id"] = "bad id!"
    try:
        parse_task(bad, [m_ok]); want(False, "應拒收:非法 task_id")
    except Reject:
        pass
    bad = dict(d); bad["testbench"] = tb.replace(ANCHOR + '"', "XX\"")
    try:
        parse_task(bad, [m_ok]); want(False, "應拒收:無 ANCHOR")
    except Reject:
        pass
    bad = dict(d); bad["module_code"] = dut.replace("top_module", "topmodule2", 1)
    try:
        parse_task(bad, [m_ok]); want(False, "應拒收:DUT 模組名")
    except Reject:
        pass
    # stub 樣本:含通過字串但不例化 DUT(給動態負控的字串面抽檢)
    want(any(s in STUB_TB for s in TB_GEN_PASS), "stub 樣本含通過字串")
    want(not re.search(r"\btop_module\b", STUB_TB), "stub 不例化 DUT")
    # TB_FIX(前向宣告):使用點在宣告前 → 修後宣告在使用前;已是宣告在前 → 原樣
    fwd = ("module tb();\n" + TB_FIX_ANCHOR + "    $dumpvars(1, tb_mismatch);\n"
           + TB_FIX_FWD_WIRE + "endmodule\n")
    fx = fix_golden_tb(fwd)
    want(fx.index(TB_FIX_FWD_WIRE) < fx.index(TB_FIX_ANCHOR), "TB_FIX 修後宣告在前")
    want(fx.count(TB_FIX_FWD_WIRE) == 1 and "tb_mismatch);" in fx, "TB_FIX 內容保留")
    want(fix_golden_tb(fx) == fx, "TB_FIX 冪等")
    try:
        fix_golden_tb(fwd.replace(TB_FIX_FWD_WIRE, ""))
        want(False, "TB_FIX 錨點缺失應拒收")
    except Reject:
        pass
    if not ok:
        sys.exit(2)
    print("S0 單元自檢:OK")


# ---- --check(同快取重跑 byte 對照)------------------------------------------

def hash_tree(root):
    h = hashlib.sha256()
    n = 0
    for dirpath, dirnames, filenames in os.walk(root):
        dirnames.sort()
        for name in sorted(filenames):
            p = os.path.join(dirpath, name)
            rel = os.path.relpath(p, root)
            with open(p, "rb") as f:
                h.update(rel.encode() + b"\0" + f.read() + b"\0")
            n += 1
    return h.hexdigest(), n


# ---- main ---------------------------------------------------------------------

def main():
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--fixture", default="vendor/src/correctbench-fixture")
    ap.add_argument("--out", default="tools/agentbench/taskpack/correctbench")
    ap.add_argument("--check", action="store_true", help="重算並逐位元組對照現有產物")
    ap.add_argument("--selftest", action="store_true", help="只跑 S0 單元自檢")
    args = ap.parse_args()

    s0_selfcheck()
    if args.selftest:
        return

    pin_path = os.path.join(args.fixture, "PIN.txt")
    pin = open(pin_path, encoding="utf-8").read()
    m = re.search(r"^commit:\s*([0-9a-f]{40})", pin, re.M)
    if not m:
        sys.exit("PIN.txt 缺 commit 行(快取不完整)")
    sha = m.group(1)

    data = load_jsonl(os.path.join(args.fixture, "data/HDLBits/HDLBits_data.jsonl"), DATA_KEYS)
    muts = load_jsonl(os.path.join(args.fixture, "data/HDLBits/HDLBits_data_mutants.jsonl"), MUT_KEYS)
    mut_by_id = {d["task_id"]: d["mutants"] for d in muts}
    if {d["task_id"] for d in data} != set(mut_by_id):
        sys.exit("data 與 mutants 的 task_id 集合不一致")

    static_rejects = {}
    parsed = []
    total_mut = total_dropped = 0
    for d in data:
        tid = d["task_id"]
        if tid in DYNAMIC_REJECT:
            continue
        try:
            t = parse_task(d, mut_by_id[tid])
        except Reject as e:
            static_rejects[tid] = str(e)
            continue
        total_mut += len(mut_by_id[tid])
        total_dropped += len(t["mutants_dropped"])
        parsed.append(t)

    if args.check:
        tmp = args.out + ".check-tmp"
        os.system("rm -rf %s" % json.dumps(tmp))
        try:
            os.makedirs(tmp, exist_ok=True)
            emit(tmp, parsed, static_rejects, sha, total_mut, total_dropped)
            h1, n1 = hash_tree(args.out)
            h2, n2 = hash_tree(tmp)
            if h1 != h2:
                sys.exit("--check MISMATCH(%d vs %d 檔;hash %s vs %s)" % (n1, n2, h1, h2))
            print("--check:OK(%d 檔 byte-identical)" % n1)
        finally:
            os.system("rm -rf %s" % json.dumps(tmp))
        return

    emit(args.out, parsed, static_rejects, sha, total_mut, total_dropped)


def emit(out_root, parsed, static_rejects, sha, total_mut, total_dropped):
    os.makedirs(out_root, exist_ok=True)
    # 清掉舊題目目錄(只刪明確的題目層 glob,不碰 taskpack 其他 bench)
    for name in os.listdir(out_root):
        if _ID_RE.match(name) and os.path.isdir(os.path.join(out_root, name)):
            import shutil
            shutil.rmtree(os.path.join(out_root, name))
    max_budget = 0
    for t in parsed:
        render(t["task_id"], t, sha, out_root)
        max_budget = max(max_budget, task_budget(t))
    render_rejects(out_root, static_rejects)
    render_readme(out_root, sha, len(parsed), len(static_rejects), len(DYNAMIC_REJECT),
                  total_mut, total_dropped, max_budget)


if __name__ == "__main__":
    main()
