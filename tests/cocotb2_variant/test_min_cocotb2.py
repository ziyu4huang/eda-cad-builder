# E4b:cocotb 2.0.1 runner × icarus 最小驗證(CVDP 前置;docs/cvdp-plan-v1.md §3)。
# 對照組 = verify 既有 cocotb gate(MODULE/env flow × cocotb 1.9.2)。
# 差異面:2.0 用 runner API(本檔);sim 產物落 COCOTB_SIM_DIR(verify.sh 注入
# $WORK;手動跑預設 _simbuild,已 gitignore)— repo 樹不留建置產物。
import os
from pathlib import Path

import cocotb
from cocotb_tools.runner import get_runner   # 2.0 起 runner 搬到 cocotb_tools(鑑別筆記 #1)
from cocotb.triggers import Timer

HERE = Path(__file__).resolve().parent
SIM_DIR = Path(os.environ.get("COCOTB_SIM_DIR", HERE / "_simbuild"))


@cocotb.test()
async def add_two(dut):  # noqa: ANN001 — cocotb 慣例:首參 = DUT handle
    dut.a.value = 1
    dut.b.value = 2
    await Timer(1, "step")
    assert dut.y.value == 3, f"a+b 應為 3,得 {int(dut.y.value)}"


def test_cocotb2_min_runner():
    runner = get_runner("icarus")
    # 1.9 → 2.0 改名:sim_build → build_dir;test 的產物目錄 = test_dir(鑑別筆記 #2)
    runner.build(
        sources=[str(HERE / "min_add.v")],
        hdl_toplevel="min_add",
        build_dir=str(SIM_DIR),
    )
    runner.test(
        hdl_toplevel="min_add",
        test_module="test_min_cocotb2",
        build_dir=str(SIM_DIR),
        test_dir=str(SIM_DIR),
    )
