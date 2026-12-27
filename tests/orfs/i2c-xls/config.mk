# tests/orfs/i2c-xls/config.mk — ORFS sky130hd/i2c-xls: I2C master, XLS-generated kernel
#
# materialize 契約(builder/orfs.sh 建置期佈入 stage):
#   designs/src/i2c-xls/     = tests/i2c/xls/shell/i2c_master.v(register shell)
#   designs/sky130hd/i2c-xls/ = 本目錄兩檔
# The kernel is a build product: tests/i2c/xls/gen.sh <dir> i2c_next writes <dir>/i2c_next.v
# and the caller exports I2C_XLS_DIR=<dir> (tests/i2c/run_gds.sh does both). Fail-closed if unset.
ifeq ($(I2C_XLS_DIR),)
$(error I2C_XLS_DIR is not set: generate the kernel first — tests/i2c/xls/gen.sh <dir> i2c_next)
endif

export DESIGN_NICKNAME = i2c-xls
export DESIGN_NAME     = i2c_master
export PLATFORM        = sky130hd

export VERILOG_FILES = $(I2C_XLS_DIR)/i2c_next.v \
                       $(DESIGN_HOME)/src/$(DESIGN_NICKNAME)/i2c_master.v
export SDC_FILE      = $(DESIGN_HOME)/$(PLATFORM)/$(DESIGN_NICKNAME)/constraint.sdc

# generated Verilog uses SystemVerilog functions (automatic logic ...)
export SYNTH_HDL_FRONTEND = slang

export ADDER_MAP_FILE :=

export CORE_UTILIZATION = 40
export TNS_END_PERCENT = 100
export SWAP_ARITH_OPERATORS = 1
export OPENROAD_HIERARCHICAL = 1
