"""cocotb SERV e2e fixture:python testbench 直接驅動 serv_rf_top 匯流排執行程式。

匯流排模型 = servant_ram 同款零等待同步協議:core 輸出在 posedge 暫存,TB 於
clk 低相位(下一 posedge 前)以「同一快照」讀取 cyc/we/adr/dat 判斷寫入並備妥
ack/rdt,core 於 posedge 取樣 — 等效 plain TB 在 posedge 取 pre-NBA 值
(negedge 相位讀 dat 會撞上 bufreg 同 posedge 的移位,不可用)。
程式見 tests/serv/README.md;判準:dbus 寫出 0x0000000c @ 0x0(x3 = x1+x2 = 12)。

時脈:手動產生(serv RTL 無內部延遲,precision 不影響 posedge 事件);
初始 clk=0,避免 await RisingEdge 卡在 X 值(無事件 → vvp 立即退出)。
"""
import cocotb
from cocotb.triggers import Timer

PROG = [
    0x00500093,  # addi x1, x0, 5
    0x00700113,  # addi x2, x0, 7
    0x002081B3,  # add  x3, x1, x2
    0x00302023,  # sw   x3, 0(x0)
    0x0000006F,  # jal  x0, 0(自跳)
]

DMEM_WORDS = 256


def _int(val):
    """X-safe 取值:輸入為 sig.value 的結果(BinaryValue 或 int)。

    - 1-bit 訊號回傳 int(2=x、3=z)→ <2 視為真值,否則 0
    - BinaryValue 用 .binstr 在字串層代換 x/z→0(復位期間 MINI reset 下
      部分輸出仍為 X;勿對 BinaryValue 再取 .value — iverilog VPI 下
      雙重包裝會得 0)"""
    if isinstance(val, int):
        return val if val < 2 else 0
    s = str(getattr(val, "binstr", val))
    return int("".join("0" if c in "xXzZ" else c for c in s), 2)


@cocotb.test()
async def serv_add_sw(dut):
    """SERV 執行 x3 = x1(5)+ x2(7)並 sw 到 0(x0);dbus 應寫出 12"""
    clk = dut.clk

    # 初始:clk=0、復位中,所有 TB 驅動訊號歸零
    dut.clk.value = 0
    dut.i_rst.value = 1
    dut.i_timer_irq.value = 0
    dut.i_ibus_ack.value = 0
    dut.i_ibus_rdt.value = 0
    dut.i_dbus_ack.value = 0
    dut.i_dbus_rdt.value = 0
    dut.i_ext_rd.value = 0
    dut.i_ext_ready.value = 0

    # 復位 4 拍(半週期 = 1 個 Timer step)
    for _ in range(4):
        await Timer(1, units="ns")
        clk.value = 1
        await Timer(1, units="ns")
        clk.value = 0
    dut.i_rst.value = 0

    dmem = [0] * DMEM_WORDS
    ibus_ack_prev = 0
    dbus_ack_prev = 0
    done = False

    for cycle in range(300_000):
        # clk 低相位:core 輸出為上一 posedge 的暫存值(穩定)→ 同一快照判讀
        dbus_cyc = _int(dut.o_dbus_cyc.value)
        dbus_we = _int(dut.o_dbus_we.value)
        dbus_dat = _int(dut.o_dbus_dat.value)
        dbus_sel = _int(dut.o_dbus_sel.value)
        dbus_adr = _int(dut.o_dbus_adr.value)

        if dbus_cyc & dbus_we:
            addr = (dbus_adr >> 2) % DMEM_WORDS
            for byte in range(4):
                if dbus_sel & (1 << byte):
                    dmem[addr] = (dmem[addr] & ~(0xFF << (byte * 8))) | (
                        dbus_dat & (0xFF << (byte * 8))
                    )
            if dbus_dat == 0x0000000C and addr == 0:
                done = True

        ibus_cyc = _int(dut.o_ibus_cyc.value)
        dut.i_ibus_ack.value = ibus_cyc & ~ibus_ack_prev
        idx = _int(dut.o_ibus_adr.value) >> 2
        dut.i_ibus_rdt.value = PROG[idx] if idx < len(PROG) else 0
        dut.i_dbus_ack.value = dbus_cyc & ~dbus_ack_prev

        await Timer(1, units="ns")
        clk.value = 1  # posedge:core 取樣 ack/rdt,暫存新輸出
        await Timer(1, units="ns")
        clk.value = 0

        ibus_ack_prev = _int(dut.i_ibus_ack.value)
        dbus_ack_prev = _int(dut.i_dbus_ack.value)

        if done:
            break
    else:
        raise AssertionError("timeout:dbus 未見 0xc 寫出(300k cycles)")

    dut._log.info(f"x3 = x1+x2 = 12 OK(dbus write @ cycle {cycle})")
