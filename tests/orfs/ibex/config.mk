# tests/orfs/ibex/config.mk — ORFS sky130hd/ibex 設定(A6;第二個 RTL→GDS 真設計基線)
#
# materialize 契約(builder/orfs.sh 建置期佈入 stage,本目錄是 committed 真相):
#   - designs/src/ibex/       = tests/ibex/ibex_core.f 清單的 RTL(vendor/src/ibex
#     v2.1.0;前綴 vendor/src/ibex/ 剝除後原樹複製)+ files.f(剝好前綴的清單)
#   - designs/sky130hd/ibex/  = 本目錄三檔(config.mk / constraint.sdc / fastroute.tcl)
#
# 不進 vendor/src/orfs whitelist:vendor refresh 會以上游 tarball 重生 whitelist 樹,
# authored 檔會被蓋掉 — 以「fixture + 建置期 materialize」取代。
#
# 與上游(26Q4 designs/sky130hd/ibex)的差異:上游吃自己的 src/ibex_sv 快照;本設定
# 改吃 vendored Ibex v2.1.0 + 套件 yosys 內建 sv-elab(ORFS 的 SYNTH_HDL_FRONTEND=slang
# 路徑;read_slang 的 --top/-I/-D/-G/--keep-hierarchy/--compat=vcs/--ignore-assertions
# 旗標面 v0.71 全支援,ORFS preamble 原樣可用)。檔案清單走 files.f(與 tests/ibex
# 同源),不用上游的 wildcard Ibex_sv。
#
# 數值基準 = upstream 26Q4 designs/sky130hd/ibex(utilization/density/CTS/clk 8ns)。

export DESIGN_NICKNAME = ibex
export DESIGN_NAME     = ibex_core
export PLATFORM        = sky130hd

IBEX_RTL = $(DESIGN_HOME)/src/ibex
# 檔案清單 = files.f(package 在使用者之前的順序由 tests/ibex/ibex_core.f 保證;
# builder 已剝掉註解/空行 — ⚠️ 這裡不能用 grep -v '^#':$(shell) 內的 # 仍被 make
# 當註解截行 → "unterminated call to function addprefix")
export VERILOG_FILES = $(addprefix $(IBEX_RTL)/,$(shell cat $(IBEX_RTL)/files.f))
export VERILOG_INCLUDE_DIRS = \
    $(IBEX_RTL)/rtl \
    $(IBEX_RTL)/vendor/lowrisc_ip/ip/prim/rtl \
    $(IBEX_RTL)/vendor/lowrisc_ip/ip/prim_generic/rtl \
    $(IBEX_RTL)/vendor/lowrisc_ip/dv/sva

export SYNTH_HDL_FRONTEND = slang

export SDC_FILE      = $(DESIGN_HOME)/$(PLATFORM)/$(DESIGN_NICKNAME)/constraint.sdc

# Adders degrade ibex setup repair(上游同:sky130hd platform 的 adder map 對 ibex 反修)
export ADDER_MAP_FILE :=

export CORE_UTILIZATION = 50
export PLACE_DENSITY_LB_ADDON = 0.25
export TNS_END_PERCENT = 100

export FASTROUTE_TCL = $(DESIGN_HOME)/$(PLATFORM)/$(DESIGN_NICKNAME)/fastroute.tcl

export CTS_CLUSTER_SIZE = 20
export CTS_CLUSTER_DIAMETER = 50

export SWAP_ARITH_OPERATORS = 1
export OPENROAD_HIERARCHICAL = 1
