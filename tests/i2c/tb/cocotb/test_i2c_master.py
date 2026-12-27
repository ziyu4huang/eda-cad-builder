# test_i2c_master.py — cocotb tests T1-T12 for the I2C master (contract: tests/i2c/README.md §8)
#
# Run (cocotb 1.9.2 core, iverilog VPI) — see tests/i2c/run_sim.sh. Gate line:
#     ** TESTS=n PASS=n FAIL=0 ...
import random

import cocotb
from cocotb.clock import Clock
from cocotb.triggers import FallingEdge, Timer, RisingEdge

from i2c_bus import Apb, I2cSlave, PinMonitor

#            div_low, div_high, tLOW min ns, tHIGH min ns  (spec §5 examples at 100 MHz)
MODES = {0: (499, 499, 4700.0, 4000.0),      # Standard-mode
         1: (149, 99, 1300.0, 600.0),        # Fast-mode
         2: (59, 39, 500.0, 260.0)}          # Fast-mode Plus

R_CTRL, R_STATUS, R_DIV, R_ADDR, R_TX, R_RX, R_CMD, R_INT = 0x00, 0x04, 0x08, 0x0C, 0x10, 0x14, 0x18, 0x1C
C_START, C_WRITE, C_READ, C_ACK, C_STOP = 0x1, 0x2, 0x4, 0x8, 0x10
F_DONE, F_NACK, F_ERR = 0x1, 0x2, 0x4
CTRL_EN, CTRL_IE_DONE, CTRL_IE_NACK = 0x1, 0x2, 0x4
SLAVE_ADDR = 0x50


class Env:
    def __init__(self, dut, mode=1):
        self.dut = dut
        self.apb = Apb(dut)
        self.mode = mode
        self.slave = I2cSlave(dut, SLAVE_ADDR)
        self.mon = PinMonitor(dut, self.slave, MODES[mode][2], MODES[mode][3])

    def start_model(self):
        self.slave_task = cocotb.start_soon(self.slave.serve())
        self.mon_task = cocotb.start_soon(self.mon.run())

    async def start(self):
        cocotb.start_soon(Clock(self.dut.clk, 10, units="ns").start())
        self.dut.py_sda_low.value = 0
        self.dut.py_scl_low.value = 0
        await self.reset()                      # DUT outputs defined before the model watches the pins
        self.start_model()

    async def reset(self):
        self.dut.rst.value = 1
        self.dut.py_sda_low.value = 0          # a parked slave model may still be stretching
        self.dut.py_scl_low.value = 0
        self.dut.psel.value = 0
        self.dut.penable.value = 0
        for _ in range(4):
            await FallingEdge(self.dut.clk)
        self.dut.rst.value = 0
        for _ in range(6):
            await FallingEdge(self.dut.clk)

    def restart_model(self, mode=None):
        """After a mid-transaction reset the slave model may be parked on an edge."""
        self.slave_task.kill()
        self.mon_task.kill()
        if mode is not None:
            self.mode = mode
        self.slave = I2cSlave(self.dut, SLAVE_ADDR)
        self.mon = PinMonitor(self.dut, self.slave, MODES[self.mode][2], MODES[self.mode][3])
        self.start_model()

    async def init(self, mode=None):
        if mode is not None and mode != self.mode:
            self.restart_model(mode)
        dl, dh = MODES[self.mode][0], MODES[self.mode][1]
        await self.apb.write(R_DIV, (dh << 16) | dl)
        await self.apb.write(R_ADDR, SLAVE_ADDR)
        await self.apb.write(R_CTRL, CTRL_EN | CTRL_IE_DONE | CTRL_IE_NACK)

    async def wait_idle(self, limit_us=20000):
        limit = limit_us * 1000
        t0 = cocotb.utils.get_sim_time(units="ns")
        while True:
            st = await self.apb.read(R_STATUS)
            if st & 0x1 == 0:
                return
            assert cocotb.utils.get_sim_time(units="ns") - t0 < limit, "timeout waiting for BUSY=0"
            await FallingEdge(self.dut.clk)

    async def wait_done(self, limit_us=20000):
        limit = limit_us * 1000
        t0 = cocotb.utils.get_sim_time(units="ns")
        while True:
            f = await self.apb.read(R_INT)
            if f & F_DONE:
                return f
            assert cocotb.utils.get_sim_time(units="ns") - t0 < limit, "timeout waiting for DONE"
            await FallingEdge(self.dut.clk)

    async def clear_flags(self):
        await self.apb.write(R_INT, 0x7)
        assert await self.apb.read(R_INT) == 0
        assert int(self.dut.irq.value) == 0

    # transaction helpers -------------------------------------------------
    async def write_bytes(self, data, stop=True):
        """Open with START+W and write `data`; STOP at the end if `stop`."""
        await self.apb.write(R_ADDR, SLAVE_ADDR)
        for i, b in enumerate(data):
            last = i == len(data) - 1
            await self.apb.write(R_TX, b)
            cmd = C_WRITE | (C_START if i == 0 else 0) | (C_STOP if (last and stop) else 0)
            await self.apb.write(R_CMD, cmd)
            if last and stop:
                await self.wait_idle()
            else:
                await self.wait_done()

    async def read_bytes(self, n, stop=True):
        """Open with START+R and read n bytes (ACK all but the last); STOP if `stop`."""
        await self.apb.write(R_ADDR, SLAVE_ADDR | 0x80)
        out = []
        for i in range(n):
            last = i == n - 1
            cmd = C_READ | (C_START if i == 0 else 0) | (0 if last else C_ACK) | (C_STOP if (last and stop) else 0)
            await self.apb.write(R_CMD, cmd)
            if last and stop:
                await self.wait_idle()
            else:
                await self.wait_done()
            out.append((await self.apb.read(R_RX)) & 0xFF)
        return out

    def check_model(self):
        self.mon.final_check()
        assert self.slave.error is None, self.slave.error
        assert self.mon.errors == 0, "%d pin timing / protocol errors" % self.mon.errors


async def fresh(dut, mode=1):
    dut.py_sda_low.value = 0
    dut.py_scl_low.value = 0
    # every input defined at t=0: X on the APB control lines would poison the
    # register write muxes right after reset
    dut.rst.value = 1
    dut.psel.value = 0
    dut.penable.value = 0
    dut.pwrite.value = 0
    dut.paddr.value = 0
    dut.pwdata.value = 0
    env = Env(dut, mode)
    await env.start()
    return env


# ---------------------------------------------------------------------------
@cocotb.test()
async def test_t1_reset_releases_bus(dut):
    env = await fresh(dut)
    assert int(dut.scl_oe.value) == 0 and int(dut.sda_oe.value) == 0
    assert await env.apb.read(R_DIV) == 0xFFFFFFFF
    assert await env.apb.read(R_STATUS) & 0xF == 0x6      # EN=0, lines high, BUSY=0
    assert await env.apb.read(R_CTRL) == 0 and await env.apb.read(R_ADDR) == 0
    assert await env.apb.read(R_INT) == 0 and int(dut.irq.value) == 0
    await env.init(1)
    assert await env.apb.read(R_STATUS) & 0xF == 0xE
    env.check_model()


@cocotb.test()
async def test_t2_single_write_and_irq(dut):
    env = await fresh(dut)
    await env.init(1)
    await env.write_bytes([0xA5])
    assert env.slave.rx_data == [0xA5], env.slave.rx_data
    assert env.slave.starts == 1 and env.slave.stops == 1 and env.slave.last_rw == 0
    assert await env.apb.read(R_INT) & 0x7 == F_DONE
    assert int(dut.irq.value) == 1
    await env.clear_flags()
    env.check_model()


@cocotb.test()
async def test_t3_burst_write(dut):
    env = await fresh(dut)
    await env.init(1)
    data = [0x11, 0x22, 0x33, 0x44]
    await env.write_bytes(data)
    assert env.slave.rx_data == data, env.slave.rx_data
    assert env.slave.starts == 1 and env.slave.stops == 1
    env.check_model()


@cocotb.test()
async def test_t4_write_repeated_start_read(dut):
    env = await fresh(dut)
    await env.init(1)
    await env.write_bytes([0x77], stop=False)
    env.slave.tx_data = [0x5A, 0xC3]
    got = await env.read_bytes(2)
    assert got == [0x5A, 0xC3], got
    assert env.slave.rx_data == [0x77]
    assert env.slave.starts == 2 and env.slave.stops == 1
    assert env.slave.ack_log == [True, False], env.slave.ack_log
    env.check_model()


@cocotb.test()
async def test_t5_address_nack(dut):
    env = await fresh(dut)
    await env.init(1)
    env.slave.ack_addr = False
    await env.write_bytes([0x5A])
    assert await env.apb.read(R_INT) & 0x7 == F_DONE | F_NACK
    assert int(dut.irq.value) == 1
    assert env.slave.stops == 1
    env.check_model()


@cocotb.test()
async def test_t6_clock_stretching(dut):
    env = await fresh(dut)
    await env.init(1)
    env.slave.stretch_ns = 2000
    await env.write_bytes([0xDE, 0xAD])
    env.slave.tx_data = [0xBE, 0xEF]
    assert await env.read_bytes(2) == [0xBE, 0xEF]
    env.slave.stretch_ns = 0
    assert await env.apb.read(R_INT) & 0x7 == F_DONE
    env.check_model()


@cocotb.test()
async def test_t7_random_transactions(dut):
    env = await fresh(dut, 2)
    await env.init(2)
    rng = random.Random(1234)
    for _ in range(20):
        await env.clear_flags()
        n = rng.randint(1, 4)
        if rng.random() < 0.5:
            data = [rng.randrange(256) for _ in range(n)]
            env.slave.nack_mask = rng.randrange(256)
            await env.write_bytes(data)
            exp_nack = any((env.slave.nack_mask >> i) & 1 for i in range(n))
            assert await env.apb.read(R_INT) & 0x7 == (F_DONE | (F_NACK if exp_nack else 0))
            assert env.slave.rx_data == data
        else:
            env.slave.tx_data = [rng.randrange(256) for _ in range(n)]
            got = await env.read_bytes(n)
            assert got == env.slave.tx_data, (got, env.slave.tx_data)
            assert await env.apb.read(R_INT) & 0x7 == F_DONE
            assert env.slave.ack_log == [True] * (n - 1) + [False]
        env.slave.nack_mask = 0
    env.check_model()


@cocotb.test()
async def test_t8_mode_timing_sweep(dut):
    env = await fresh(dut, 0)
    for mode in (0, 1, 2):
        await env.reset()
        await env.init(mode)
        await env.write_bytes([0x10 + mode])
        env.slave.tx_data = [0xA0 + mode]
        assert await env.read_bytes(1) == env.slave.tx_data
        env.check_model()


@cocotb.test()
async def test_t9_enable_gate(dut):
    env = await fresh(dut)
    await env.init(1)
    await env.apb.write(R_CTRL, CTRL_IE_DONE | CTRL_IE_NACK)        # EN = 0
    await env.apb.write(R_TX, 0x99)
    for cmd in (C_START | C_WRITE | C_STOP, C_WRITE, C_STOP):
        await env.apb.write(R_CMD, cmd)
    for _ in range(50):
        await FallingEdge(dut.clk)
    assert await env.apb.read(R_STATUS) & 0x1 == 0
    assert env.slave.starts == 0
    assert int(dut.scl_oe.value) == 0 and int(dut.sda_oe.value) == 0
    env.check_model()


@cocotb.test()
async def test_t10_reset_mid_transaction(dut):
    env = await fresh(dut)
    await env.init(1)
    env.slave.stretch_ns = 200000                                     # slave holds SCL 200 us at the ACK
    await env.apb.write(R_TX, 0x42)
    await env.apb.write(R_CMD, C_START | C_WRITE | C_STOP)
    await Timer(100000, units="ns")
    assert int(dut.scl_oe.value) == 0, "master should have released SCL while stretched"
    await env.reset()
    assert int(dut.scl_oe.value) == 0 and int(dut.sda_oe.value) == 0
    assert await env.apb.read(R_STATUS) & 0xF == 0x6
    env.restart_model(1)
    await env.init(1)
    await env.write_bytes([0x7E])
    assert env.slave.rx_data == [0x7E]
    env.check_model()


@cocotb.test()
async def test_t11_irq_masking(dut):
    env = await fresh(dut)
    await env.init(1)
    await env.apb.write(R_CTRL, CTRL_EN)                             # no enables
    await env.write_bytes([0x01])
    assert await env.apb.read(R_INT) & 0x7 == F_DONE
    assert int(dut.irq.value) == 0
    await env.apb.write(R_CTRL, CTRL_EN | CTRL_IE_DONE)
    assert int(dut.irq.value) == 1
    await env.clear_flags()
    await env.apb.write(R_CTRL, CTRL_EN | CTRL_IE_DONE | CTRL_IE_NACK)
    env.check_model()


@cocotb.test()
async def test_t12_register_behaviour(dut):
    env = await fresh(dut)
    await env.init(1)
    assert await env.apb.read(R_TX) == 0 and await env.apb.read(R_CMD) == 0
    await env.apb.write(R_STATUS, 0xFFFFFFFF)
    assert await env.apb.read(R_STATUS) & 0xF == 0xE
    await env.apb.write(R_DIV, 0x12345678)
    assert await env.apb.read(R_DIV) == 0x12345678
    await env.apb.write(R_ADDR, 0xFF)
    assert await env.apb.read(R_ADDR) & 0xFF == 0xFF
    await env.apb.write(R_CTRL, 0xF)
    assert await env.apb.read(R_CTRL) & 0xF == 0xF
    await env.apb.write(R_CTRL, CTRL_EN | CTRL_IE_DONE | CTRL_IE_NACK)
    await env.apb.write(R_ADDR, SLAVE_ADDR)
    await env.apb.write(R_INT, 0x7)
    assert await env.apb.read(R_INT) == 0
    assert await env.apb.read(0x20) == 0
    await env.apb.write(0x20, 0xDEADBEEF)
    assert await env.apb.read(R_CTRL) & 0xF == 0x7
    await env.init(1)
    await env.write_bytes([0x33])
    assert env.slave.rx_data == [0x33]
    env.check_model()
