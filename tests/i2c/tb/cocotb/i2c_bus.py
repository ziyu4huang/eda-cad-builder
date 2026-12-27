# i2c_bus.py — pin monitor + slave model for the I2C master (cocotb 1.9.2, iverilog VPI)
#
# Bus is resolved by the Verilog wrapper (tb_i2c_cocotb.v):
#     scl_pin = ~(dut.scl_oe | py_scl_low)     sda_pin = ~(dut.sda_oe | py_sda_low)
# The slave drives py_*_low with open-drain semantics (1 = pull low, 0 = release).
# It classifies every SCL high phase by what happens on SDA while SCL is high:
# SCL falls first -> data bit; SDA falls -> START; SDA rises -> STOP.
from cocotb.triggers import RisingEdge, FallingEdge, Edge, Timer, First
import cocotb


def now_ns():
    return cocotb.utils.get_sim_time(units="ns")


class ProtocolError(Exception):
    pass


class PinMonitor:
    """tLOW / tHIGH minimums on SCL, plus the rule that SDA only moves while SCL
    is high for a START or a STOP (counted by the slave model)."""

    def __init__(self, dut, slave, t_low_min, t_high_min):
        self.scl = dut.scl_pin
        self.sda = dut.sda_pin
        self.slave = slave
        self.t_low_min = t_low_min
        self.t_high_min = t_high_min
        self.checks = 0
        self.errors = 0
        self.sda_edges_while_scl_high = 0
        self._t_fall = None
        self._t_rise = None

    def _fail(self, msg):
        self.errors += 1
        self.checks += 1
        cocotb.log.error("FAIL " + msg)

    async def run(self):
        # The DUT changes its outputs only at posedge clk, so one nanosecond after
        # any pin trigger every simultaneous change has settled and levels can be
        # compared deterministically (a raw VPI callback may see the other line's
        # pre-update value).
        prev_scl = int(self.scl.value)
        prev_sda = int(self.sda.value)
        while True:
            await First(Edge(self.scl), Edge(self.sda))
            await Timer(1, units="ns")
            scl = int(self.scl.value)
            sda = int(self.sda.value)
            t = now_ns() - 1.0
            if scl != prev_scl:
                if scl == 1:
                    if self._t_fall is not None:
                        self.checks += 1
                        if t - self._t_fall < self.t_low_min:
                            self._fail("tLOW %.0f ns < min %.0f ns" % (t - self._t_fall, self.t_low_min))
                    self._t_rise = t
                else:
                    if self._t_rise is not None:
                        self.checks += 1
                        if t - self._t_rise < self.t_high_min:
                            self._fail("tHIGH %.0f ns < min %.0f ns" % (t - self._t_rise, self.t_high_min))
                    self._t_fall = t
            if sda != prev_sda and scl == 1 and prev_scl == 1:
                self.sda_edges_while_scl_high += 1
            prev_scl, prev_sda = scl, sda

    def final_check(self):
        self.checks += 1
        n_expected = self.slave.starts + self.slave.stops
        if self.sda_edges_while_scl_high != n_expected:
            self.errors += 1
            cocotb.log.error("FAIL protocol: %d SDA edges while SCL high, START+STOP seen = %d"
                             % (self.sda_edges_while_scl_high, n_expected))


class I2cSlave:
    """Behavioural slave: address match / ACK, logs received bytes, transmits
    tx_data on reads, NACKs data bytes selected by nack_mask, optional SCL
    stretching whenever it starts driving SDA."""

    def __init__(self, dut, addr):
        self.scl = dut.scl_pin
        self.sda = dut.sda_pin
        self.py_sda_low = dut.py_sda_low
        self.py_scl_low = dut.py_scl_low
        self.addr = addr
        self.ack_addr = True
        self.nack_mask = 0
        self.stretch_ns = 0
        self.rx_data = []      # bytes received in the current transaction
        self.tx_data = []      # bytes to transmit in the current transaction
        self.ack_log = []      # master's ACK bit for each transmitted byte
        self.starts = 0
        self.stops = 0
        self.last_rw = None
        self.error = None

    # ---- driving helpers ----
    def release(self):
        self.py_sda_low.value = 0
        self.py_scl_low.value = 0

    async def _stretch(self):
        if self.stretch_ns:
            self.py_scl_low.value = 1
            await Timer(self.stretch_ns, units="ns")
            self.py_scl_low.value = 0

    # ---- bit level ----
    async def idle_until_start(self):
        while True:
            await Edge(self.sda)
            await Timer(1, units="ns")          # settled view (see PinMonitor)
            if self.scl.value == 1:
                if self.sda.value == 0:
                    self.starts += 1
                    self.rx_data = []           # a new transaction begins after a STOP / idle
                    self.ack_log = []
                    return
                self.stops += 1                 # STOP of the transaction we were left out of

    async def next_bit(self):
        """Wait for the next SCL high phase; ('data', bit) | ('start',) | ('stop',)."""
        await RisingEdge(self.scl)
        await Timer(1, units="ns")
        bit = int(self.sda.value)
        await First(FallingEdge(self.scl), Edge(self.sda))
        await Timer(1, units="ns")              # settled view: SCL low -> the SCL fall won
        if self.scl.value == 0:
            return ("data", bit)
        if int(self.sda.value) == 0:
            self.starts += 1
            return ("start", None)
        self.stops += 1
        return ("stop", None)

    async def recv_byte(self, first=None):
        val = 0
        for i in range(8):
            if i == 0 and first is not None:
                ev, bit = "data", first
            else:
                ev, bit = await self.next_bit()
            if ev != "data":
                raise ProtocolError("%s in the middle of a byte" % ev)
            val = (val << 1) | bit
        return val

    async def ack_bit(self, drive):
        """Called right after the 8th data bit's falling edge (ACK bit low phase)."""
        await self._stretch()
        self.py_sda_low.value = 1 if drive else 0
        await RisingEdge(self.scl)
        await FallingEdge(self.scl)
        self.py_sda_low.value = 0

    async def recv_ack(self):
        """Slave transmitted a byte: sample the master's ACK/NACK bit."""
        self.py_sda_low.value = 0
        await RisingEdge(self.scl)
        await Timer(1, units="ns")
        ack = (int(self.sda.value) == 0)
        await FallingEdge(self.scl)
        return ack

    async def send_byte(self, b):
        """Called right after the previous ACK bit's falling edge."""
        await self._stretch()
        for i in range(7, -1, -1):
            self.py_sda_low.value = 0 if (b >> i) & 1 else 1
            await RisingEdge(self.scl)
            await FallingEdge(self.scl)
        self.py_sda_low.value = 0

    # ---- transaction level ----
    async def serve(self):
        self.release()
        st = "wait_start"
        while True:
            try:
                if st == "wait_start":
                    await self.idle_until_start()
                    st = "addr"
                elif st == "addr":
                    b = await self.recv_byte()
                    hit = ((b >> 1) == self.addr) and self.ack_addr
                    await self.ack_bit(hit)
                    self.last_rw = b & 1
                    if not hit:
                        st = "wait_start"
                    else:
                        st = "write" if (b & 1) == 0 else "read"
                elif st == "write":
                    first = None
                    while True:
                        b = await self.recv_byte(first)
                        i = len(self.rx_data)
                        await self.ack_bit(not ((self.nack_mask >> i) & 1))
                        self.rx_data.append(b)
                        ev, bit = await self.next_bit()
                        if ev == "data":
                            first = bit
                            continue
                        break
                    st = "addr" if ev == "start" else "wait_start"
                elif st == "read":
                    tx_i = 0
                    while True:
                        b = self.tx_data[tx_i] if tx_i < len(self.tx_data) else 0xFF
                        await self.send_byte(b)
                        ack = await self.recv_ack()
                        self.ack_log.append(ack)
                        tx_i += 1
                        if ack:
                            continue
                        ev, bit = await self.next_bit()
                        break
                    if ev == "data":
                        raise ProtocolError("data bit after a NACK")
                    st = "addr" if ev == "start" else "wait_start"
            except ProtocolError as e:
                self.error = str(e)
                self.release()
                cocotb.log.error("FAIL slave protocol: " + str(e))
                st = "wait_start"


class Apb:
    def __init__(self, dut):
        self.clk = dut.clk
        self.psel = dut.psel
        self.penable = dut.penable
        self.pwrite = dut.pwrite
        self.paddr = dut.paddr
        self.pwdata = dut.pwdata
        self.prdata = dut.prdata
        self.pready = dut.pready
        self.pslverr = dut.pslverr

    async def write(self, addr, data):
        await FallingEdge(self.clk)
        self.psel.value = 1
        self.penable.value = 0
        self.pwrite.value = 1
        self.paddr.value = addr
        self.pwdata.value = data
        await FallingEdge(self.clk)
        self.penable.value = 1
        await FallingEdge(self.clk)
        self.psel.value = 0
        self.penable.value = 0

    async def read(self, addr):
        await FallingEdge(self.clk)
        self.psel.value = 1
        self.penable.value = 0
        self.pwrite.value = 0
        self.paddr.value = addr
        await FallingEdge(self.clk)
        self.penable.value = 1
        await FallingEdge(self.clk)
        d = int(self.prdata.value)
        ok = int(self.pready.value) == 1 and int(self.pslverr.value) == 0
        self.psel.value = 0
        self.penable.value = 0
        assert ok, "pready low or pslverr high during ACCESS"
        return d
