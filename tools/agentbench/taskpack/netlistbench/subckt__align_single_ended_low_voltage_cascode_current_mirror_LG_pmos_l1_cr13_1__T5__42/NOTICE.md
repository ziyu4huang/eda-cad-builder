# NOTICE(attribution)

- 來源:NetlistBench(github.com/WoshiMayou/NetlistBench @ `vendor/src/netlistbench-fixture`,
  commit 與抓取日見 PIN.txt)。本題 `subckt__align_single_ended_low_voltage_cascode_current_mirror_LG_pmos_l1_cr13_1__T5__42`(kind=recognition)。
- 授權:**題目資料(CC-BY-4.0)** — benchmark/Cases/、prompts/;**oracle scripts
  (Apache-2.0)** — scripts/(verifier 經 vendor/src/netlistbench-fixture/scripts/ 原樣重用)。
  原始 AnalogGenie / ALIGN 來源語料未隨上游再分發,本題亦不含。
- 轉錄:public/prompt.txt = 上游官方 prompt builder 原文輸出
  (run_all_families._build_case_prompt / run_recognition_on_cases.render_user_prompt,
  strip_hint_comments=True = 官方 runner 預設);private/case.json = 上游原文
  (edit 題僅將 expected_artifact.path 改寫為 private 內相對路徑 expected-netlist.sp);
  private/expected-netlist.sp = 上游 expected_artifact 原文;selftest/good = 官方參考解
  (edit = expected.sp;equivalence = case.json 的 expected_answer;recognition =
  case.json 的 expected JSON)。
- 評分性質:官方 oracle = **決定性結構比對**(IR match / yes-no label / JSON 參數比對),
  非 SPICE 功能模擬 — 拓撲等價但與參考解寫法不同(換節點名、語句重排)的網表可能被判 FAIL;
  上游 normalization(大小寫、數值標準化、對稱被動元件節點序、全域電源節點)內建於 oracle。
- 無模擬 testbench;本題不需要 ngspice / PDK,離線 python 機判。
