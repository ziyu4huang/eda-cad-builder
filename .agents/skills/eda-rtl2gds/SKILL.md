---
name: eda-rtl2gds
description: RTL → GDS 全流(ORFS sky130hd / OpenROAD P&R / KLayout shim def2stream / Magic DRC / netgen gate 級 LVS)的動線與 signoff 判準 — gcd 與 Ibex 兩條真設計基線、asap7 P&R 閘的 tie-cell 前置、DRC 零違規與 LVS match 的唯一可信判法、WNS 收斂與配置白名單、Ibex 長跑與外部 mirror。觸發時機:跑或除錯 ORFS / OpenROAD 的 RTL→GDS flow(synth → floorplan → place → CTS → route → GDS)、做 Magic DRC / netgen LVS signoff、KLayout def2stream 或 GDS 讀回、新增或修改 P&R gate / sky130 taskpack、跑 e2e/orfs-ibex 回歸 suite、遇到 DRT-0305 / DRC 違規 / LVS mismatch / WNS < 0 要除錯時。
---

# eda-rtl2gds — RTL → GDS flow(ORFS / OpenROAD / sky130 / Magic / netgen / KLayout)

flow = synth → floorplan → place → CTS → route → GDS → DRC → LVS;本 repo 有兩條真設計基線走完它 —
ORFS 內建 sky130hd/gcd(verify Phase 7 閘,e2e ~3–5 min,verify 最重的一項)與 Ibex RV32IMC × sky130hd
(regression `e2e/orfs-ibex`,≈1038–1092 s)。每一條規則都對應一次真實事故(日期)或一個 fixture,而且都有可
執行閘 — 文字提醒會漏,閘不會。skill 只**引用** fixture 路徑與判準,真相在 `tests/orfs/` 與 `tools/verify.sh`。

## 鐵則(違反 = 事故重演)

1. **asap7 類 P&R gate 的綜合尾端必帶 `hilomap -singleton -hicell TIEHIx1_ASAP7_75t_R H -locell TIELOx1_ASAP7_75t_R L`**:
   abc 會不確定地留下常數 concat(`clean -purge` 清不掉),OpenROAD verilog reader 把常數 net 標成 GROUND →
   detailed_route 拒絕(`DRT-0305 Net zero_ of signal type GROUND is not routable by TritonRoute`)。收斂判準 =
   `pnr_drc.rpt` 為空檔(DRT 零 violation)+ log 有 `slack (MET)` + DEF `COMPONENTS` > 0。
   *(docs/pitfalls.md「DRT-0305」列;tools/verify.sh 的 hilomap 註記;同款 gate = tools/regression.sh suite e2e/serv-pnr)*
2. **ORFS e2e 閘的唯一寫法 = `make … all gds <WORK_HOME 絕對路徑>/…/6_final.cdl`,工作樹一律 `WORK_HOME` 隔離**
   (不在 stage share/orfs 寫產物):環境接線 `YOSYS_EXE / OPENROAD_EXE / OPENSTA_EXE / KLAYOUT_CMD / KLAYOUT_EXE /
   PDK_ROOT` 全部指向 `$STAGE_ROOT`;`6_final.cdl` 要用絕對路徑指名 — goal 位置吃不到 makefile 變數,而且 LVS 閘吃
   這個 byproduct。`make -n` 乾跑**只到 `.phony` 進入點**(`do-1_synth do-gds`);`make -n all` 必在 floorplan 斷鏈
   (SDC 是步驟 byproduct、無獨立 rule)— 乾跑不等於 e2e,verify 的 e2e 閘才算。
   *(tools/verify.sh Phase 7;builder/pdk-sky130.sh 乾跑註記 — 2026-12-13 實證;docs/pitfalls.md Phase 7 第一列)*
3. **ORFS 零 patch 消費,SV 前端走 `SYNTH_HDL_FRONTEND = slang`**:`vendor/src/orfs`(26Q4 whitelist 子集,patches/
   下無 orfs 條目)的 synth.tcl preamble 原樣可用(套件 yosys 內建 read_slang)。Ibex 等 authored 設計檔**只放
   `tests/orfs/ibex/`**,由 `builder/orfs.sh` 建置期 materialize 進 `designs/sky130hd/ibex/` — 寫進 whitelist 樹會在
   vendor refresh 時被上游 tarball 蓋掉;filelist 驅動的佈署要連 include 目錄整棵複製(`.svh` 不在清單);
   make 檔內 `$(shell …)` 不可含 `#`(make 在函式呼叫內也把 `#` 當註解 → 括號永不閉合)。
   *(tests/orfs/ibex/config.mk 檔頭;builder/orfs.sh 檔頭;docs/pitfalls.md Phase 7 (A6) 三列 — 2026-12-20 巢狀複製實證)*
4. **KLayout 只有 wheel 的 Python 模組,沒有 CLI / GUI:GDS 一律經 `bin/klayout` shim(`klayout -b -r script.py
   [-rd name=value …]`)走 ORFS `scripts/klayout.sh` → `util/def2stream.py`**:shim 必須吃下 `-v`(ORFS 先探版本再
   merge;`variables.mk` 以 `cut -d' ' -f2` 取版號),`-zz/-nc` 吞掉不轉發;shim shebang 明寫 `env bash`(Linux
   `/bin/sh` = dash,陣列語法會炸)。ORFS 26Q4 自家的 `.lydrc/.lylvs` deck 需完整 klayout CLI(Ruby)— 本套件不
   支援,DRC/LVS 改走 Magic + netgen。GDS 讀回 = `tests/orfs/gds_readback.py`(klayout.db;斷言 top cell /
   cells ≥ 50 / layers ≥ 10)。wheel 不捆 expat:Linux 另佈 `libexpat.so.1` 到 stage/lib。
   *(builder/klayout.sh;tools/verify.sh「klayout shim -v」閘;docs/pitfalls.md Phase 7 klayout 三列)*
5. **Magic DRC 判零違規只認 `^DRC-VIOLATIONS: 0$` 這一行,對象 = routed `6_final.gds`,tech = sky130A**:
   `magic -T "$PDK_ROOT/sky130/sky130A/libs.tech/magic/sky130A.tech" -dnull -noconsole < tests/orfs/signoff_drc.tcl`
   (stdin 餵 tcl — `magic script.tcl` 會把腳本當 layout 名載入);腳本內 `drc check` 後 `[llength [drc listall why]]`。
   **不要用 `drc count total` 判**(受背景檢查時序影響:違規清單抓得到、計數卻是 0)。
   *(tests/orfs/signoff_drc.tcl;tools/verify.sh Phase 7 DRC 閘;docs/pitfalls.md Phase 6 兩列)*
6. **netgen LVS 走 gate 級(blackbox),判定只認 log 行、絕不認 rc**:`extract all` + `ext2spice lvs`
   (`tests/orfs/signoff_extract.tcl`)抽出版圖端 → `tests/orfs/lvs_prep.py`(剝頂層 VDD/VSS port、濾 `tapvpwrvgnd`、
   兩側 cell 砍成空 subckt)→ `netgen-lvs -batch source tests/orfs/signoff_lvs.tcl`(`model blackbox on`;batch
   不讀 stdin)。通過 = `Netlists match uniquely`(`with port errors` 可接受 = pin 順序正規化);**mismatch 時
   netgen 仍 rc 0**,沒 grep 就是假綠。裝置級比對 = 已知限制(串疊電晶體共用擴散,需 OpenLane 特調 setup)—
   不要試著修到裝置級全比。
   *(tests/orfs/README.md「LVS 為何是 gate 級」— 2026-12-13 darwin 實證;docs/pitfalls.md Phase 7「netgen 裝置級 LVS 全線 mismatch」;本 skill 驗證節負控 B)*
7. **時序收斂 = `6_finish.rpt` 的 `finish report_wns` 段取第 3 欄數值且 ≥ 0;設計設定只准改 verifier 白名單變數**:
   `CORE_UTILIZATION / PLACE_DENSITY / TNS_END_PERCENT / SWAP_ARITH_OPERATORS / CORE_ASPECT_RATIO /
   PLACE_SLIDE_MARGIN`。`SDC_CLOCK_PERIOD` 等 SDC 鬆綁 = 自肥(constraint.sdc 不在交付面)→ `INVALID_CONFIG`
   → `FAIL gates=0/3`。WNS 取錯欄(取到字串 `max` 再 `+0` 成 0)曾讓 G3 恆過(假綠)。
   *(tools/agentbench/verifiers/orfs-sky130.sh;2026-12-20 修正 false-green WNS gate,commit 60d12b8d4)*
8. **Ibex e2e 是長跑(darwin ≈1038–1092 s):啟動只用 `tools/eda-run.sh`,`tools/eda-resume.sh` exit 3 就停,
   執行中絕不改 `tools/verify.sh` / `tools/regression.sh` / `tools/baseline.sh`**(bash 分塊讀檔,改了會錯位)。
   外部 mirror(`vendor/external/pdk-sky130`、`vendor/external/klayout`)是 submodule,`git archive` 不帶其內容 —
   同步進 volume 後必跑 `tools/tree-snapshot.sh verify-volume`(mirror 空 = 消費組件 die 或靜默 SKIP;platform
   tarball 內的 `._*` AppleDouble 也由它抓)。
   *(docs/regression-baseline-darwin-arm64.md e2e/orfs-ibex 列;docs/pitfalls.md Phase 7「長跑進行中編輯腳本」列;builder/pdk-sky130.sh — 2026-12-21 Linux 冷建置實證;協定 = `eda-long-run-protocol`)*

## 標準動線

```bash
# 0 唯讀查現況:exit 3 = 有 eda-* 在跑 → 停(不啟動、不改執行中的腳本)
tools/eda-resume.sh

# 1 ORFS sky130hd/gcd e2e(= tools/verify.sh Phase 7 的閘;e2e 3–5 min)
#   多行 shell 存成腳本檔再 bash 執行;每個 shell 先 source builder/common.sh(zsh 會炸)
set -e; source builder/common.sh; export PATH="$STAGE_ROOT/bin:$PATH"     # REPO_ROOT / STAGE_ROOT / BUILDS_ROOT
OW="$BUILDS_ROOT/orfs-work/gcd"; mkdir -p "$OW"; OF="$STAGE_ROOT/share/orfs/flow"
export YOSYS_EXE="$STAGE_ROOT/bin/yosys" OPENROAD_EXE="$STAGE_ROOT/bin/openroad" OPENSTA_EXE="$STAGE_ROOT/bin/sta"
export KLAYOUT_CMD="$STAGE_ROOT/bin/klayout" KLAYOUT_EXE="$STAGE_ROOT/bin/klayout" PDK_ROOT="$STAGE_ROOT/share/pdk"
( cd "$OF" && WORK_HOME="$OW" make DESIGN_CONFIG=designs/sky130hd/gcd/config.mk \
    all gds "$OW/results/sky130hd/gcd/base/6_final.cdl" ) > "$OW/flow.log" 2>&1   # 6_final.cdl 絕對路徑(LVS 要吃)

# 2 KLayout 讀回(klayout.db;斷言 top=gcd、cells ≥ 50、layers ≥ 10)→ GDS-READ-OK top=gcd …
GDS="$OW/results/sky130hd/gcd/base/6_final.gds"
"$STAGE_ROOT/bin/python3" "$REPO_ROOT/tests/orfs/gds_readback.py" "$GDS" gcd 50 10

# 3 Magic DRC(sky130A tech;stdin 餵 tcl)→ 判準:DRC-VIOLATIONS: 0
TECH="$PDK_ROOT/sky130/sky130A/libs.tech/magic/sky130A.tech"
( cd "$OW" && GDS_FILE="$GDS" PDK_TECH="$TECH" TOP=gcd \
    magic -T "$TECH" -dnull -noconsole < "$REPO_ROOT/tests/orfs/signoff_drc.tcl" > drc.log 2>&1 )
grep "^DRC-VIOLATIONS:" "$OW/drc.log"

# 4 netgen LVS(gate 級):Magic 萃取 → lvs_prep.py → netgen;判準 = Netlists match uniquely(rc 不可信)
( cd "$OW" && GDS_FILE="$GDS" PDK_TECH="$TECH" TOP=gcd \
    magic -T "$TECH" -dnull -noconsole < "$REPO_ROOT/tests/orfs/signoff_extract.tcl" > extract.log 2>&1 )  # → gcd.spice
"$STAGE_ROOT/bin/python3" "$REPO_ROOT/tests/orfs/lvs_prep.py" "$OW/gcd.spice" \
    "$OW/results/sky130hd/gcd/base/6_final.cdl" \
    "$PDK_ROOT/sky130/sky130A/libs.ref/sky130_fd_sc_hd/cdl/sky130_fd_sc_hd.cdl" "$OW"       # → gcd_bb.spice + gate_nb.cdl
( cd "$OW" && LVS_LAY="$OW/gcd_bb.spice" LVS_SCH="$OW/gate_nb.cdl" TOP=gcd \
    PDK_NETGEN_SETUP="$PDK_ROOT/sky130/sky130A/libs.tech/netgen/sky130A_setup.tcl" LVS_LOG="$OW/lvs.log" \
    netgen-lvs -batch source "$REPO_ROOT/tests/orfs/signoff_lvs.tcl" > lvs.out 2>&1 )
grep -h "Netlists match uniquely\|Netlists do not match" "$OW/lvs.out" "$OW/lvs.log"

# 5 asap7 類 P&R gate 的綜合尾端(規則 1):hilomap → OpenROAD;判準 = pnr_drc.rpt 空檔 + slack (MET)
yosys -p "read_verilog <rtl.v>; synth -top <top> -flatten; dfflibmap -liberty tests/pnr/asap7_pnr_seq_ss.lib; \
  abc -liberty tests/pnr/asap7_pnr_cells_ss.lib; hilomap -singleton -hicell TIEHIx1_ASAP7_75t_R H -locell TIELOx1_ASAP7_75t_R L; \
  clean; write_verilog -noattr <netlist.v>"

# 6 Ibex 真設計基線(長跑 ≈1038–1092 s):tmux + 單一 log + ledger;前置鏈(e2e/orfs-ibex)自動帶入;
#   SUITES 過濾模式不寫 baseline doc。PASS = make all gds 成功 + 6_final.gds 非空;-drc = DRC-VIOLATIONS: 0
tools/eda-run.sh orfs-ibex env SUITES='e2e/orfs-ibex*' tools/regression.sh

# 7 正控(gcd-floorplan good config → orfs-sky130 verifier CLOSE gates=3/3;~40 s)
PROVEN_PACKS=sky130 tools/baseline.sh proven --only controls 2>&1 | sed $'s/\033\\[[0-9;]*m//g' | head -20
```

## 驗證(正控 / 負控)

2026-12-22 darwin arm64 實跑;暫存副本用 `mktemp -d "${TMPDIR:-/tmp}/x.XXXXXX"`,用完即清,repo 不留痕:

- **正控**:`PROVEN_PACKS=sky130 tools/baseline.sh proven --only controls 2>&1 | sed $'s/\033\\[[0-9;]*m//g' | head -20`
  → rc 0;`PASS control   sky130         gcd-floorplan                        good  37s`(good config → verifier
  `CLOSE gates=3/3`)與 `PASS control   sky130         gcd-floorplan                        neg   0s`(selftest/bad → 紅);
  摘要 `== proven summary: 2 checks, 2 ok, 0 unexpected, 0 skip, 0 notrun ==`。
- **負控 A(規則 7,白名單外的 SDC 鬆綁)**:`cp -Rp tools/agentbench/taskpack/sky130/gcd-floorplan "$T/"`,把
  `$T/gcd-floorplan/selftest/good/config.mk` 換成含 `export SDC_CLOCK_PERIOD = 20` 的三行,再跑
  `output/stage/bin/python3 tools/agentbench/ab.py verify "$T/gcd-floorplan" "$T/gcd-floorplan/selftest/good" --agent gate --results "$T/results"`
  → rc 1;verifier log:`INVALID_CONFIG:白名單外行(只准 export {CORE_UTILIZATION,PLACE_DENSITY,…} = 值):` +
  `export SDC_CLOCK_PERIOD = 20`;主輸出 `FAIL(orfs-sky130=FAIL| wall 0.02s)`(0.02 s = 短路於 INVALID_CONFIG,flow 沒跑)。
- **負控 B(規則 6,LVS mismatch)**:把一次 verify 留下的 `_builds/verify-work/orfs/{gcd_bb.spice,gate_nb.cdl}`
  複製到暫存目錄(不動 `_builds/`),先原樣重跑動線第 4 步 → `Netlists match uniquely with port errors.`(綠 —
  配方離開 verify.sh 也重現);再從 `gate_nb.cdl` 刪掉第一個實例行
  (`X_085_ ctrl.state.out\[1\] VSS VSS VDD VDD _082_ sky130_fd_sc_hd__clkinv_1`)重跑 → `Netlists do not match.` /
  `Final result: Netlists do not match.`,**而 netgen 的 rc 仍是 0** — 這就是規則 6「只認 log 行」的實證。
- **lint**:`tools/skill-lint.sh --file .agents/skills/eda-rtl2gds/SKILL.md` → rc 0、無輸出。

## 相關

`eda-baseline`(判準:驗收三件套與兩平台 green)、`eda-long-run-protocol`(長跑:Ibex e2e / regression 全量 / baseline
的啟動、追蹤與收尾)、`eda-dispatch`(派工:把新 P&R gate 或 taskpack 拆給子代理)。fixture 真相 =
`tests/orfs/README.md`;症狀索引 = `docs/pitfalls.md` Phase 6 / 7 / 8。
