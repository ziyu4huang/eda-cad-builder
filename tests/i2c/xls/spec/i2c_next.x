// i2c_next.x — I2C master next-state kernel (xls variant)
//
// Contract: tests/i2c/README.md §6. This is the same combinational function as
// rtl/i2c_next.v (sv variant), transcribed bit for bit; formal/equiv_miter.v
// proves both kernels equal for every state and input.
//
//   next_state = rst ? RESET : f(state, inputs)      outputs = g(state)
// state is the flat 139-bit vector of the sv layout (no struct<->bits cast in
// this XLS pin, so fields are packed explicitly, LSB first — see pack()).
// Open-drain: scl_oe / sda_oe = 1 drives the line low, 0 releases it.

// ---- state layout (LSB first): see the getters and pack(); offsets as in rtl/i2c_next.v ----

// ---- FSM encoding (4 bits) ------------------------------------------------------
const S_IDLE: uN[4] = uN[4]:0;
const S_START_A: uN[4] = uN[4]:1;
const S_RSTART_A: uN[4] = uN[4]:3;
const S_RSTART_B: uN[4] = uN[4]:4;
const S_BIT_LOW: uN[4] = uN[4]:5;
const S_BIT_RISE: uN[4] = uN[4]:6;
const S_BIT_HIGH: uN[4] = uN[4]:7;
const S_HOLD: uN[4] = uN[4]:8;
const S_STOP_A: uN[4] = uN[4]:9;
const S_STOP_B: uN[4] = uN[4]:10;
const S_STOP_C: uN[4] = uN[4]:11;

// ---- field getters (DSLX slices are half-open: s[lo:lo+width]; generated from the layout table) ----
fn en(s: uN[139]) -> bool { s[0:1] == u1:1 }
fn ie_done(s: uN[139]) -> bool { s[1:2] == u1:1 }
fn ie_nack(s: uN[139]) -> bool { s[2:3] == u1:1 }
fn ie_err(s: uN[139]) -> bool { s[3:4] == u1:1 }
fn div_low(s: uN[139]) -> uN[16] { s[4:20] }
fn div_high(s: uN[139]) -> uN[16] { s[20:36] }
fn addr(s: uN[139]) -> uN[7] { s[36:43] }
fn rd_nwr(s: uN[139]) -> bool { s[43:44] == u1:1 }
fn txdata(s: uN[139]) -> uN[8] { s[44:52] }
fn byte_pend(s: uN[139]) -> bool { s[52:53] == u1:1 }
fn pend_rx(s: uN[139]) -> bool { s[53:54] == u1:1 }
fn byte_rx(s: uN[139]) -> bool { s[54:55] == u1:1 }
fn ack_cmd(s: uN[139]) -> bool { s[55:56] == u1:1 }
fn stop_after(s: uN[139]) -> bool { s[56:57] == u1:1 }
fn busy(s: uN[139]) -> bool { s[57:58] == u1:1 }
fn int_done(s: uN[139]) -> bool { s[58:59] == u1:1 }
fn int_nack(s: uN[139]) -> bool { s[59:60] == u1:1 }
fn int_err(s: uN[139]) -> bool { s[60:61] == u1:1 }
fn rxdata(s: uN[139]) -> uN[8] { s[61:69] }
fn prdata_q(s: uN[139]) -> uN[32] { s[69:101] }
fn fsm(s: uN[139]) -> uN[4] { s[101:105] }
fn bit_cnt(s: uN[139]) -> uN[4] { s[105:109] }
fn shr(s: uN[139]) -> uN[8] { s[109:117] }
fn scl_oe_q(s: uN[139]) -> bool { s[117:118] == u1:1 }
fn sda_oe_q(s: uN[139]) -> bool { s[118:119] == u1:1 }
fn tick(s: uN[139]) -> uN[16] { s[119:135] }
fn sda_meta(s: uN[139]) -> bool { s[135:136] == u1:1 }
fn sda_sync(s: uN[139]) -> bool { s[136:137] == u1:1 }
fn scl_meta(s: uN[139]) -> bool { s[137:138] == u1:1 }
fn scl_sync(s: uN[139]) -> bool { s[138:139] == u1:1 }

// ---- field packing (LSB first; mirrors the layout table) --------------------------
fn pack(en: bool, ie_done: bool, ie_nack: bool, ie_err: bool, div_low: uN[16], div_high: uN[16],
        addr: uN[7], rd_nwr: bool, txdata: uN[8], byte_pend: bool, pend_rx: bool, byte_rx: bool,
        ack_cmd: bool, stop_after: bool, busy: bool, int_done: bool, int_nack: bool, int_err: bool,
        rxdata: uN[8], prdata: uN[32], fsm: uN[4], bit_cnt: uN[4], shr: uN[8], scl_oe: bool,
        sda_oe: bool, tick: uN[16], sda_meta: bool, sda_sync: bool, scl_meta: bool,
        scl_sync: bool) -> uN[139] {
    (en as uN[139]) << u32:0
    | (ie_done as uN[139]) << u32:1
    | (ie_nack as uN[139]) << u32:2
    | (ie_err as uN[139]) << u32:3
    | (div_low as uN[139]) << u32:4
    | (div_high as uN[139]) << u32:20
    | (addr as uN[139]) << u32:36
    | (rd_nwr as uN[139]) << u32:43
    | (txdata as uN[139]) << u32:44
    | (byte_pend as uN[139]) << u32:52
    | (pend_rx as uN[139]) << u32:53
    | (byte_rx as uN[139]) << u32:54
    | (ack_cmd as uN[139]) << u32:55
    | (stop_after as uN[139]) << u32:56
    | (busy as uN[139]) << u32:57
    | (int_done as uN[139]) << u32:58
    | (int_nack as uN[139]) << u32:59
    | (int_err as uN[139]) << u32:60
    | (rxdata as uN[139]) << u32:61
    | (prdata as uN[139]) << u32:69
    | (fsm as uN[139]) << u32:101
    | (bit_cnt as uN[139]) << u32:105
    | (shr as uN[139]) << u32:109
    | (scl_oe as uN[139]) << u32:117
    | (sda_oe as uN[139]) << u32:118
    | (tick as uN[139]) << u32:119
    | (sda_meta as uN[139]) << u32:135
    | (sda_sync as uN[139]) << u32:136
    | (scl_meta as uN[139]) << u32:137
    | (scl_sync as uN[139]) << u32:138
}

// reset value: everything quiet, DIVIDER at its slowest
fn reset_state() -> uN[139] {
    pack(false, false, false, false, uN[16]:0xFFFF, uN[16]:0xFFFF, uN[7]:0, false, uN[8]:0,
         false, false, false, false, false, false, false, false, false, uN[8]:0, uN[32]:0,
         S_IDLE, uN[4]:0, uN[8]:0, false, false, uN[16]:0, false, false, false, false)
}

// ---- engine next values -------------------------------------------------------------
struct Eng {
    fsm_n: uN[4],
    tick_n: uN[16],
    bit_cnt_n: uN[4],
    shr_n: uN[8],
    scl_oe_n: bool,
    sda_oe_n: bool,
    busy_n: bool,
    byte_pend_n: bool,
    pend_rx_n: bool,
    byte_rx_n: bool,
    ack_cmd_n: bool,
    stop_after_n: bool,
    set_done: bool,
    set_nack: bool,
    rxdata_n: uN[8],
}

fn defaults(s: uN[139]) -> Eng {
    Eng {
        fsm_n: fsm(s),
        tick_n: tick(s),
        bit_cnt_n: bit_cnt(s),
        shr_n: shr(s),
        scl_oe_n: scl_oe_q(s),
        sda_oe_n: sda_oe_q(s),
        busy_n: busy(s),
        byte_pend_n: byte_pend(s),
        pend_rx_n: pend_rx(s),
        byte_rx_n: byte_rx(s),
        ack_cmd_n: ack_cmd(s),
        stop_after_n: stop_after(s),
        set_done: false,
        set_nack: false,
        rxdata_n: rxdata(s),
    }
}

// the APB command strobes as seen by the engine (already gated by EN)
struct Cmd {
    start: bool,
    write: bool,
    read: bool,
    ack: bool,
    stop: bool,
}

fn engine(s: uN[139], scl_sync_v: bool, sda_sync_v: bool, c: Cmd) -> Eng {
    let d = defaults(s);
    let f = fsm(s);
    let t = tick(s);
    let bc = bit_cnt(s);
    let sh = shr(s);
    let dl = div_low(s);
    let dh = div_high(s);
    let a = addr(s);
    let rw = rd_nwr(s);
    let pend = byte_pend(s);
    let prx = pend_rx(s);
    let brx = byte_rx(s);
    let sa = stop_after(s);

    // the low phase is never shorter than 2 cycles; monotone compares
    let eff_dl = if dl < uN[16]:2 { uN[16]:2 } else { dl };
    let end_low = t >= eff_dl;
    let end_high = t >= dh;
    let mid_tick = dh >> u32:1;
    let at_mid = t == mid_tick;
    let ack_bit = bc == uN[4]:8;
    let master_tx = if ack_bit { brx & ack_cmd(s) } else { !brx };
    let tx_bit = if ack_bit { false } else { sh[7:8] == u1:1 };
    let addr_byte = (a as uN[8]) << u32:1 | (rw as uN[8]);
    let bus_free = sda_sync_v & scl_sync_v;

    // ---- per state ----
    let e: Eng = match f {
        uN[4]:0 => if (busy(s) & bus_free & !c.stop) {
            // SDA falls while SCL is high; a STOP written in this very cycle cancels the pending START
            Eng { scl_oe_n: false, tick_n: uN[16]:0, fsm_n: S_START_A, sda_oe_n: true, shr_n: addr_byte,
                  bit_cnt_n: uN[4]:0, ..d }
        } else {
            Eng { scl_oe_n: false, sda_oe_n: false, tick_n: uN[16]:0, ..d }
        },
        uN[4]:1 => if end_low {   // START_A: SDA low, SCL released (tHD:STA)
            Eng { fsm_n: S_BIT_LOW, scl_oe_n: true, tick_n: uN[16]:0, ..d }
        } else {
            Eng { tick_n: t + uN[16]:1, ..d }
        },
        uN[4]:5 => {   // BIT_LOW: SCL low, SDA takes the bit after one hold cycle
            let sda_n = if t == uN[16]:1 { master_tx & !tx_bit } else { sda_oe_q(s) };
            if end_low {
                Eng { sda_oe_n: sda_n, fsm_n: S_BIT_RISE, scl_oe_n: false, tick_n: uN[16]:0, ..d }
            } else {
                Eng { sda_oe_n: sda_n, tick_n: t + uN[16]:1, ..d }
            }
        },
        uN[4]:6 => Eng { tick_n: uN[16]:0, ..if scl_sync_v { Eng { fsm_n: S_BIT_HIGH, ..d } } else { d } },
        uN[4]:7 => {   // BIT_HIGH: SDA sampled at mid-high
            let e1 = if at_mid {
                if ack_bit {
                    if brx { Eng { rxdata_n: sh, ..d } } else { Eng { set_nack: sda_sync_v, ..d } }
                } else {
                    Eng { shr_n: (sh << u32:1) | (sda_sync_v as uN[8]), ..d }
                }
            } else {
                d
            };
            if end_high {
                let base = Eng { tick_n: uN[16]:0, scl_oe_n: true, ..e1 };
                if ack_bit {
                    if pend {
                        Eng { bit_cnt_n: uN[4]:0, fsm_n: S_BIT_LOW, byte_pend_n: false, byte_rx_n: prx,
                              shr_n: txdata(s), ..base }
                    } else if sa {
                        Eng { bit_cnt_n: uN[4]:0, fsm_n: S_STOP_A, sda_oe_n: true, stop_after_n: false,
                              set_done: true, ..base }
                    } else {
                        Eng { bit_cnt_n: uN[4]:0, fsm_n: S_HOLD, set_done: true, ..base }
                    }
                } else {
                    Eng { fsm_n: S_BIT_LOW, bit_cnt_n: bc + uN[4]:1, ..base }
                }
            } else {
                Eng { tick_n: t + uN[16]:1, ..e1 }
            }
        },
        uN[4]:8 => {   // HOLD: SCL low, SDA released
            let h = Eng { sda_oe_n: false, tick_n: uN[16]:0, ..d };
            if c.start {
                Eng { fsm_n: S_RSTART_A, ..h }
            } else if (c.write | c.read) {
                Eng { fsm_n: S_BIT_LOW, bit_cnt_n: uN[4]:0, byte_rx_n: c.read, ack_cmd_n: c.ack,
                      stop_after_n: c.stop, shr_n: txdata(s), ..h }
            } else if c.stop {
                Eng { fsm_n: S_STOP_A, sda_oe_n: true, ..h }
            } else {
                h
            }
        },
        uN[4]:3 => if end_low {   // RSTART_A: SCL low, SDA released
            Eng { fsm_n: S_RSTART_B, scl_oe_n: false, tick_n: uN[16]:0, ..d }
        } else {
            Eng { tick_n: t + uN[16]:1, ..d }
        },
        uN[4]:4 => {   // RSTART_B: SCL released, high for tSU:STA (counted from the line going high)
            let tn = if scl_sync_v { t + uN[16]:1 } else { uN[16]:0 };
            if (scl_sync_v & end_low) {
                Eng { fsm_n: S_START_A, sda_oe_n: true, tick_n: uN[16]:0, shr_n: addr_byte,
                      bit_cnt_n: uN[4]:0, ..d }
            } else {
                Eng { tick_n: tn, ..d }
            }
        },
        uN[4]:9 => if end_low {   // STOP_A: SCL low, SDA low (tSU:STO)
            Eng { sda_oe_n: true, fsm_n: S_STOP_B, scl_oe_n: false, tick_n: uN[16]:0, ..d }
        } else {
            Eng { sda_oe_n: true, tick_n: t + uN[16]:1, ..d }
        },
        uN[4]:10 => {   // STOP_B: SCL released, SDA still low
            let tn = if scl_sync_v { t + uN[16]:1 } else { uN[16]:0 };
            if (scl_sync_v & end_high) {
                Eng { sda_oe_n: true, fsm_n: S_STOP_C, tick_n: uN[16]:0, ..d }
            } else {
                Eng { sda_oe_n: true, tick_n: tn, ..d }
            }
        },
        uN[4]:11 => if end_low {   // STOP_C: SDA released while SCL high = STOP, then tBUF
            Eng { sda_oe_n: false, scl_oe_n: false, fsm_n: S_IDLE, busy_n: false, set_done: true, ..d }
        } else {
            Eng { sda_oe_n: false, scl_oe_n: false, tick_n: t + uN[16]:1, ..d }
        },
        _ => Eng { fsm_n: S_IDLE, scl_oe_n: false, sda_oe_n: false, busy_n: false, tick_n: uN[16]:0, ..d },
    };

    // a START accepted in IDLE or HOLD latches the byte that may follow it
    let e2 = if (c.start & ((f == S_IDLE) | (f == S_HOLD))) {
        Eng { busy_n: true, byte_pend_n: c.write | c.read, pend_rx_n: c.read, ack_cmd_n: c.ack,
              stop_after_n: c.stop, byte_rx_n: false, ..e }
    } else {
        e
    };
    // CMD.STOP in IDLE cancels a START still waiting for a free bus
    let e3 = if ((f == S_IDLE) & busy(s) & c.stop) { Eng { busy_n: false, ..e2 } } else { e2 };
    // EN = 0 aborts
    if !en(s) {
        Eng { fsm_n: S_IDLE, scl_oe_n: false, sda_oe_n: false, busy_n: false, tick_n: uN[16]:0, ..e3 }
    } else {
        e3
    }
}

// ---- the kernel ------------------------------------------------------------------
fn i2c_next(rst: bool, state: uN[139], scl_i: bool, sda_i: bool, paddr: uN[8], pwdata: uN[32],
            psel: bool, penable: bool, pwrite: bool)
    -> (uN[139], uN[32], bool, bool, bool, bool, bool) {
    // the engine and STATUS use the registered synchroniser outputs (2nd stage)
    let sda_sync_v = sda_sync(state);
    let scl_sync_v = scl_sync(state);

    // ---- APB decode ----
    let apb_wr = psel & penable & pwrite;
    let apb_rd = psel & !penable & !pwrite;
    let wr_ctrl = apb_wr & (paddr == uN[8]:0x00);
    let wr_div = apb_wr & (paddr == uN[8]:0x08) & !busy(state) & (fsm(state) == S_IDLE);
    let wr_addr = apb_wr & (paddr == uN[8]:0x0C);
    let wr_tx = apb_wr & (paddr == uN[8]:0x10);
    let wr_cmd = apb_wr & (paddr == uN[8]:0x18);
    let wr_int = apb_wr & (paddr == uN[8]:0x1C);
    let en_v = en(state);

    let cmd = Cmd {
        start: wr_cmd & (pwdata[0:1] == u1:1) & en_v,
        write: wr_cmd & (pwdata[1:2] == u1:1) & en_v,
        read: wr_cmd & (pwdata[2:3] == u1:1) & en_v & !(pwdata[1:2] == u1:1),   // WRITE wins
        ack: pwdata[3:4] == u1:1,
        stop: wr_cmd & (pwdata[4:5] == u1:1) & en_v,
    };
    let cmd_go = cmd.start | cmd.write | cmd.read | cmd.stop;

    let e = engine(state, scl_sync_v, sda_sync_v, cmd);

    // ---- read multiplexer (latched into prdata at the end of SETUP) ----
    let rd_mux: uN[32] = match paddr {
        uN[8]:0x00 => (ie_err(state) as uN[32]) << u32:3 | (ie_nack(state) as uN[32]) << u32:2
                    | (ie_done(state) as uN[32]) << u32:1 | (en_v as uN[32]),
        uN[8]:0x04 => (en_v as uN[32]) << u32:3 | (sda_sync_v as uN[32]) << u32:2
                    | (scl_sync_v as uN[32]) << u32:1 | (busy(state) as uN[32]),
        uN[8]:0x08 => (div_high(state) as uN[32]) << u32:16 | (div_low(state) as uN[32]),
        uN[8]:0x0C => (rd_nwr(state) as uN[32]) << u32:7 | (addr(state) as uN[32]),
        uN[8]:0x14 => rxdata(state) as uN[32],
        uN[8]:0x1C => (int_err(state) as uN[32]) << u32:2 | (int_nack(state) as uN[32]) << u32:1
                    | (int_done(state) as uN[32]),
        _ => uN[32]:0,
    };
    let prdata_n = if apb_rd { rd_mux } else { prdata_q(state) };

    // ---- next state ----
    let int_done_n = (int_done(state) | e.set_done) & !(wr_int & (pwdata[0:1] == u1:1)) & !cmd_go;
    let int_nack_n = (int_nack(state) | e.set_nack) & !(wr_int & (pwdata[1:2] == u1:1));
    let int_err_n = int_err(state) & !(wr_int & (pwdata[2:3] == u1:1));

    let f_next = pack(
        if wr_ctrl { pwdata[0:1] == u1:1 } else { en_v },
        if wr_ctrl { pwdata[1:2] == u1:1 } else { ie_done(state) },
        if wr_ctrl { pwdata[2:3] == u1:1 } else { ie_nack(state) },
        if wr_ctrl { pwdata[3:4] == u1:1 } else { ie_err(state) },
        if wr_div { pwdata[0:16] } else { div_low(state) },
        if wr_div { pwdata[16:32] } else { div_high(state) },
        if wr_addr { pwdata[0:7] } else { addr(state) },
        if wr_addr { pwdata[7:8] == u1:1 } else { rd_nwr(state) },
        if wr_tx { pwdata[0:8] } else { txdata(state) },
        e.byte_pend_n, e.pend_rx_n, e.byte_rx_n, e.ack_cmd_n, e.stop_after_n,
        e.busy_n, int_done_n, int_nack_n, int_err_n,
        e.rxdata_n, prdata_n,
        e.fsm_n, e.bit_cnt_n, e.shr_n, e.scl_oe_n, e.sda_oe_n, e.tick_n,
        sda_i, sda_meta(state), scl_i, scl_meta(state),
    );
    let next_state = if rst { reset_state() } else { f_next };

    let irq = (int_done(state) & ie_done(state)) | (int_nack(state) & ie_nack(state))
            | (int_err(state) & ie_err(state));
    (next_state, prdata_q(state), true, false, scl_oe_q(state), sda_oe_q(state), irq)
}

#[test]
fn i2c_next_reset_test() {
    let (n, _pr, pready, pslverr, scl_oe, sda_oe, irq) =
        i2c_next(true, uN[139]:0, true, true, uN[8]:0, uN[32]:0, false, false, false);
    assert_eq(n, reset_state());
    assert_eq(pready, true);
    assert_eq(pslverr, false);
    assert_eq(scl_oe, false);
    assert_eq(sda_oe, false);
    assert_eq(irq, false);
    assert_eq(div_low(n), uN[16]:0xFFFF);
    assert_eq(fsm(n), S_IDLE);
}
