# tests/orfs/i2c-sv/config.mk — ORFS sky130hd/i2c-sv: I2C master, hand-written kernel
#
# materialize 契約(builder/orfs.sh 建置期佈入 stage;同 ibex A6):
#   designs/src/i2c-sv/     = tests/i2c/rtl/{i2c_master.v,i2c_next.v}
#   designs/sky130hd/i2c-sv/ = 本目錄兩檔
# 設定值比照 designs/sky130hd/gcd(小設計);時脈 10 ns = testbench 假設的 100 MHz(spec §5)。
export DESIGN_NICKNAME = i2c-sv
export DESIGN_NAME     = i2c_master
export PLATFORM        = sky130hd

export VERILOG_FILES = $(DESIGN_HOME)/src/$(DESIGN_NICKNAME)/i2c_master.v \
                       $(DESIGN_HOME)/src/$(DESIGN_NICKNAME)/i2c_next.v
export SDC_FILE      = $(DESIGN_HOME)/$(PLATFORM)/$(DESIGN_NICKNAME)/constraint.sdc

export ADDER_MAP_FILE :=

export CORE_UTILIZATION = 40
export TNS_END_PERCENT = 100
export SWAP_ARITH_OPERATORS = 1
export OPENROAD_HIERARCHICAL = 1
