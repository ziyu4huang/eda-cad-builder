"""cocotb2 verifier demo TB(unit= = cocotb 2 契約;E4 鑑別 §3)。"""
import cocotb
from cocotb.clock import Clock
from cocotb.triggers import RisingEdge, Timer


@cocotb.test()
async def count_five(dut):
    """復位後數 5 個 posedge,count 應為 1..5"""
    cocotb.start_soon(Clock(dut.clk, 10, unit="ns").start())

    dut.rst_n.value = 0
    await RisingEdge(dut.clk)
    await RisingEdge(dut.clk)
    dut.rst_n.value = 1

    for expect in range(1, 6):
        await RisingEdge(dut.clk)
        await Timer(1, unit="ns")
        got = dut.count.value
        assert got == expect, f"count = {got}, expected {expect}"
    dut._log.info("count 1..5 OK")
