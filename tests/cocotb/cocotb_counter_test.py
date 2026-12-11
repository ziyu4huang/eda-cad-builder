"""cocotb e2e fixture:python testbench 對 cocotb_counter 做計數斷言。

由 tools/verify.sh 以經典 flow 驅動:
  iverilog 編 DUT → vvp -M <cocotb libs> -m libcocotbvpi_iverilog
  (MODULE/TOPLEVEL/PYTHONPATH/PYTHONHOME 環境變數帶入)
"""
import cocotb
from cocotb.clock import Clock
from cocotb.triggers import RisingEdge, Timer


@cocotb.test()
async def count_five(dut):
    """復位後數 5 個 posedge,count 應為 1..5"""
    cocotb.start_soon(Clock(dut.clk, 10, units="ns").start())

    dut.rst_n.value = 0
    await RisingEdge(dut.clk)
    await RisingEdge(dut.clk)
    dut.rst_n.value = 1

    for expect in range(1, 6):
        await RisingEdge(dut.clk)
        # NBA 後取樣(posedge 當下讀到的是更新前的值)
        await Timer(1, units="ns")
        got = dut.count.value
        assert got == expect, f"count = {got}, expected {expect}"
    dut._log.info("count 1..5 OK")
