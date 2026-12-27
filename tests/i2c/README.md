# I2C Master Controller — spec and verification plan

Status: **darwin green end to end** (2026-12-24): `tools/baseline.sh local` = proven 28 ok / 0 unexpected →
audit PASS → verify **139 / 0 / 0** (the nine new gates are captured in `tools/verify-gates.tsv`) →
regression **66 PASS / 0 FAIL / 2 SKIP** with the new suites `e2e/i2c-sv-gds` (179 s, includes the seven
judge negative controls) and `e2e/i2c-xls-gds` (159 s) → VERDICT GREEN. Linux: pending (shared docker
volume — coordinate with the parallel session before `tools/baseline.sh linux`). Design status **P3 complete** (2026-12-23): both variants pass lint, iverilog, Verilator and cocotb
gates (identical check counts) with negative controls in both; all formal properties are proven on
both kernels (sby, k-induction); `sv ≡ xls` is proven for every state and input
(`formal/equiv.sh`); and both go through ORFS sky130hd to GDS with Magic DRC = 0, netgen LVS
match and WNS = 0.00 at 10 ns (`run_gds.sh`, §8a). This file is the *contract* shared by both front-ends; it is updated whenever
a decision changes (P1 / P2 changes are marked **[P1]** / **[P2]**):

| Variant | Front-end | What is hand-written |
|---|---|---|
| `sv`  | plain Verilog-2001 (`wire` + `assign`, one module per file) | everything |
| `xls` | XLS/DSLX spec → combinational Verilog (the existing mac16 generator) | the DSLX kernel + a register shell |

Both expose the same module ports, pass the same testbenches, are proven equivalent
(§6), and go through the same ORFS sky130hd → GDS signoff (§8).

## 1. Scope (first cut)

- **Master only** (single master; no arbitration, no slave mode). Slave / FIFO / 10-bit /
  stretch-timeout / spike-filter are variants (§7).
- 7-bit addressing. Standard-mode (100 k), Fast-mode (400 k), Fast-mode Plus (1 M) selected by a
  programmable phase divider (§5). Hs-mode is out of scope.
- START, repeated START, STOP; byte write / byte read; ACK / NACK status; slave clock stretching.
- APB3 register interface, zero wait state; level interrupt with write-1-to-clear flags.
- Synchronous active-high reset `rst`.
- **Pad-split bus ports** (no tri-state inside the core): the core only ever *drives low* or
  *releases*. sky130hd has no tri-state cells, so this is also the P&R boundary; the open-drain
  pad / pull-up lives outside.

## 2. Ports (`i2c_master` in both variants — identical)

```
input  wire        clk,            // APB + engine clock (recommend >= 20x SCL)
input  wire        rst,            // synchronous, active high
// APB3 slave, zero wait state
input  wire [7:0]  paddr,          // byte address, [1:0] unused
input  wire [31:0] pwdata,
input  wire        psel,
input  wire        penable,
input  wire        pwrite,
output wire [31:0] prdata,         // registered at end of SETUP (valid during ACCESS)
output wire        pready,         // constant 1
output wire        pslverr,        // constant 0
// I2C bus, pad split: 1 = drive low, 0 = release (open-drain outside)
input  wire        scl_i,
output wire        scl_oe,
input  wire        sda_i,
output wire        sda_oe,
output wire        irq
```

Simulation wrapper only: `assign scl = scl_oe ? 1'b0 : 1'bz;` (+ same for SDA) in a `tb`-side
module, never in the core. The testbenches resolve the bus as a wired-AND instead
(`scl_pin = ~(scl_oe | slave_scl_low)`), so no simulator ever sees a tri-state.

## 3. Register map (32-bit, word aligned; `paddr[7:2]`)

| Addr | Name | R/W | Reset | Bits |
|---|---|---|---|---|
| 0x00 | CTRL | RW | 0x0000_0000 | [0] EN · [1] IE_DONE · [2] IE_NACK · [3] IE_ERR |
| 0x04 | STATUS | RO | — | [0] BUSY · [1] SCL (`scl_i` filtered) · [2] SDA (`sda_i` filtered) · [3] EN |
| 0x08 | DIVIDER | RW | 0xFFFF_FFFF | [15:0] DIV_LOW · [31:16] DIV_HIGH (§5) |
| 0x0C | ADDR | RW | 0x0000_0000 | [6:0] SLV_ADDR · [7] RD_NWR (1 = read) |
| 0x10 | TXDATA | W | — | [7:0]; reads as 0 |
| 0x14 | RXDATA | RO | 0x0000_0000 | [7:0] last received byte |
| 0x18 | CMD | W | — | strobe, self-clearing; reads as 0 (§4) |
| 0x1C | INT_STAT | RW1C | 0x0000_0000 | [0] DONE · [1] NACK · [2] ERR |

- Writes to RO bits are ignored; reads of write-only registers return 0; `pslverr` is never set.
- Registers are decoded on the full byte address **[P1]**: a misaligned or unmapped access selects
  nothing (reads 0, writes are ignored).
- **DIVIDER is only writable while the engine is idle** (BUSY = 0 and no phase running) **[P1]** —
  the phase timers count against it; a write during a transaction is ignored.
- **Writing CMD clears DONE** **[P1]**: DONE always means "the last command's unit finished".
- `irq = (INT_STAT.DONE & IE_DONE) | (INT_STAT.NACK & IE_NACK) | (INT_STAT.ERR & IE_ERR)`
  (level; drops when the software clears the flag or masks it).
- EN = 0: commands are ignored, the engine stays idle, flags can still be cleared.

## 4. Command semantics (`CMD` write strobe, only when `CTRL.EN = 1`)

| Bit | Name | Meaning |
|---|---|---|
| 0 | START | issue START (from idle) or repeated START (while BUSY); uses ADDR |
| 1 | WRITE | send `TXDATA` (after START this is the first data byte) |
| 2 | READ | receive one byte into `RXDATA` |
| 3 | ACK | for READ: 1 = drive ACK, 0 = drive NACK (ignored for WRITE) |
| 4 | STOP | release the bus after the current byte (or immediately if no byte) |

| Sequence | Effect |
|---|---|
| `START\|WRITE\|STOP` | address + one data byte + STOP (single-byte write) |
| `START\|WRITE` … `WRITE\|STOP` | burst write, bus held between bytes |
| `START\|READ\|ACK` … `READ\|STOP` (ACK=0) | burst read; last byte NACKed before STOP |
| `START` while BUSY | repeated START with the current ADDR |
| `STOP` while BUSY, no byte bit | end the transaction now |
| `START` while the bus is not free | BUSY = 1 and the engine waits in IDLE until both lines read high; `STOP` cancels the pending START (and wins if both are written in the same cycle) **[P1]** |
| WRITE and READ both set | WRITE wins (documented, not an error) |
| WRITE / READ / STOP without START while not BUSY | ignored |

Flags **[P1]**: DONE is set when the engine becomes ready for the next command — after a *data*
byte (bus held in HOLD, or heading to STOP), after an address-only START, and when a STOP
completes; the address byte of `START|WRITE` / `START|READ` does not raise DONE by itself. NACK is
set at the ACK bit of the address or of a written byte that the slave did not ACK (the master keeps
the bus held; software decides to STOP or continue). ERR is reserved for the stretch-timeout
variant (§7). `STATUS.BUSY` = 1 from the START command until STOP completes, the engine aborts or
reset. Between bytes the engine sits in HOLD (SCL driven low, SDA released) until the next command.
EN = 0 aborts immediately: engine to IDLE, BUSY cleared, no flags; if SDA was being driven it is
released in the same clock as SCL (software should prefer `CMD.STOP`).

## 5. Bus timing model (all phases counted in `clk` cycles, T = clk period)

| Phase | Driven | Duration | Spec parameter it covers |
|---|---|---|---|
| START_A | SDA low, SCL released | DIV_LOW+1 | tHD:STA (SDA low before SCL falls); then SCL falls and the first bit follows like any bit **[P1]** |
| BIT_LOW | SCL low; SDA takes the bit value after 1 cycle | DIV_LOW+1 | tHD:DAT (>= 1 T, > 0), tSU:DAT (>= DIV_LOW·T) |
| BIT_RISE | SCL released; wait until `scl_i` = 1 (stretch), min 1 cycle | — | tR |
| BIT_HIGH | SCL released; SDA sampled at cycle DIV_HIGH/2 | DIV_HIGH+1 | tHIGH (measured from `scl_i` high), data valid |
| ACK bit | same as BIT with bit index 8 | — | master releases (WRITE / address) or drives ACK/NACK (READ) |
| RSTART_A | SCL low, SDA released | DIV_LOW+1 | tLOW between the last ACK and the SCL rise |
| RSTART_B | SCL released; wait `scl_i` = 1 (stretch) | DIV_LOW+1 | tSU:STA (SCL high before SDA falls) |
| STOP_A | SCL low, SDA low | DIV_LOW+1 | tSU:STO (SDA low before SCL rises) |
| STOP_B | SCL released; wait `scl_i` = 1 (stretch) | DIV_HIGH+1 | SCL high setup |
| STOP_C | SDA released (STOP), SCL released | DIV_LOW+1 | tBUF before the bus can be retaken |

Software rule: pick `DIV_LOW+1 ≥ tLOW(min)` and `DIV_HIGH+1 ≥ tHIGH(min)`; every other minimum
then holds by construction because tHD:STA, tSU:STO, tBUF and tSU:STA are ≤ tLOW(min) and
tSU:DAT(min) ≤ (DIV_LOW)·T in all three modes.

Hardware guarantees **[P1]** (proven formally, see `formal/props_wrapper.v`): the low phase is never
shorter than 2 cycles (`DIV_LOW < 2` is clamped, so SDA always moves one cycle after SCL falls and
SCL is released at least one cycle later); phase-end compares are monotone, so no phase can ever
stall; SDA changes only while the master drives SCL low, except for the START and STOP conditions
themselves; a START is only issued when both lines read high; the bus is released in IDLE and one
clock after EN is cleared; DIVIDER cannot change while BUSY.

Minimums the TB asserts on the *pins* (UM10204 Table 10 / 12 / 13; values to be cross-checked
against the PDF before P1 sign-off):

| Mode | tHD:STA | tLOW | tHIGH | tSU:DAT | tHD:DAT | tSU:STO | tBUF | tSP |
|---|---|---|---|---|---|---|---|---|
| Standard | 4.0 µs | 4.7 µs | 4.0 µs | 250 ns | 0 – 3.45 µs | 4.0 µs | 4.7 µs | 0 – 50 ns |
| Fast | 0.6 µs | 1.3 µs | 0.6 µs | 100 ns | 0 – 0.9 µs | 0.6 µs | 1.3 µs | 0 – 50 ns |
| Fast-Plus | 0.26 µs | 0.5 µs | 0.26 µs | 50 ns | 0 – 0.26 µs | 0.26 µs | 0.5 µs | 0 – 50 ns |

Example DIVIDER settings at clk = 100 MHz (software's responsibility; the TB uses these):

| Mode | DIV_LOW | DIV_HIGH | SCL | Checks |
|---|---|---|---|---|
| Standard | 499 | 499 | 100 kHz | tLOW/tHIGH 5.0 µs |
| Fast | 149 | 99 | 400 kHz | tLOW 1.5 µs, tHIGH 1.0 µs |
| Fast-Plus | 59 | 39 | 1 MHz | tLOW 0.6 µs, tHIGH 0.4 µs |

Inputs: `sda_i` / `scl_i` pass through a 2-flop synchronizer (the filtered `STATUS` bits and the
engine both use the synchronized value); the TB therefore expects every measured minimum to hold
with the synchronizer delay already included (the phase table above is engine-internal).

## 6. State contract (what makes `sv ≡ xls` provable)

Both variants are **a state register plus one combinational next-state function**:

```
state  : 139 flops, flat vector, layout below
kernel : next_state = rst ? RESET : f(state, inputs);  outputs = g(state)
shell  : always @(posedge clk) state <= next_state;      (sv and xls alike; reset lives in the kernel)
```

| Group | Elements (name : width) |
|---|---|
| config | en:1 · ie_done, ie_nack, ie_err:1 each · div_low:16 · div_high:16 · addr:7 · rd_nwr:1 · txdata:8 |
| engine latched | byte_pend:1 (a byte command is queued behind the address) · pend_rx:1 (direction of the queued byte) · byte_rx:1 (0 = address / write byte, 1 = read byte) · ack_cmd:1 (ACK bit for the current READ) · stop_after:1 |
| status | busy:1 · int_done, int_nack, int_err:1 each · rxdata:8 · prdata_q:32 |
| engine | fsm:4 (IDLE, START_A, RSTART_A, RSTART_B, BIT_LOW, BIT_RISE, BIT_HIGH, HOLD, STOP_A, STOP_B, STOP_C — 11 states) · bit_cnt:4 (0–7 data, 8 = ACK; it advances at the *end* of a bit) · shr:8 · scl_oe_q:1 · sda_oe_q:1 · tick:16 · sda_meta, sda_sync, scl_meta, scl_sync:1 each |

- `sv`: `rtl/i2c_next.v` (hand-written kernel, the single source of truth for the layout) +
  `rtl/i2c_master.v` (shell).
- `xls`: `xls/spec/i2c_next.x` (DSLX kernel working directly on the `u139` vector — this XLS pin
  has no struct→bits cast, so fields are packed explicitly LSB-first in `pack()`, which makes the
  layout identical by construction) + `xls/shell/i2c_master.v` (shell, same module name; unpacks the
  generator's single packed output `out[175:0]` = {next_state, prdata, pready, pslverr, scl_oe,
  sda_oe, irq}). The generated kernel (`xls/gen.sh`) is a build product and never committed.
  **[P2]** Why a combinational kernel + register shell rather than a DSLX `proc`: the pin's
  pipeline codegen of a proc with I/O channels fails with `INTERNAL … state_to_register_io_lowering`
  (and its SDC scheduler needs the GLOP solver that the offline build lacks), while the
  combinational generator is the already-proven mac16 path. DSLX notes for this pin: slices are
  half-open `x[lo:lo+width]`, slice indices are `s32`, wide types are `uN[W]`, `iverilog` needs
  `-g2012` for the generated `automatic logic` functions, Verilator's DECLFILENAME / UNUSEDSIGNAL
  on the generated file are the only lint exemptions.
- **Equivalence**: `formal/equiv_miter.v` drives both kernels with the same free `state` and inputs
  and asserts equal outputs → `sby prove` (pure combinational; `formal/equiv.sh`). This proof is
  also the layout check: a mismatched field order cannot pass. **[P2]** Proven; a mutated spec
  (NACK polarity, SDA glitch) breaks it with a counterexample.
- The formal properties (`formal/props_wrapper.v`) instantiate the kernel and reproduce the shell's
  single register, because yosys cannot read hierarchical references such as `dut.state` (it turns
  them into `undef` silently — the first formal runs were vacuous until this was found).
- No `` `define `` macros, no `` `include `` (safe against any hidden testbench).

## 7. Variants

| Axis | Options | Default | Phase |
|---|---|---|---|
| Front-end | `sv` · `xls` | both | P1 / P2 |
| FIFO | none (holding registers) · 8-deep TX/RX | none | P4 |
| 10-bit address | off · on | off | P4 |
| Stretch timeout | off (unlimited) · `TIMEOUT` cycles → ERR | off | P4 |
| Spike filter | off · `FILTER_CYCLES` on `sda_i`/`scl_i` | off | P4 |
| Slave mode / multi-master arbitration | — | — | P4 (stretch) |
| Hs-mode | — | — | out of scope |
| I3C Basic SDR master | sibling IP (not a variant of this core) | — | later |

## 8. Verification ladder (every gate has a negative control)

| Tier | Gate | Pass criterion | Negative control |
|---|---|---|---|
| smoke | Verilator `--lint-only -Wall` on the core and on the TB (`run_sim.sh`) | 0 warnings | — (lint) |
| smoke | iverilog self-checking TB `tb/tb_i2c_master.v` (directed + 24 seeded random transactions, pin timing), both variants | `PASS checks=N errors=0` (139751 checks) | `tb/negctl.sh`: ACK polarity / no STOP / half tLOW / SDA glitch → red in iverilog **and** cocotb |
| smoke | Verilator `--binary --timing` of the same TB | `PASS checks=N errors=0` | same mutations |
| smoke | cocotb `tb/cocotb/test_i2c_master.py` (T1–T12, Python slave model + pin monitor), both variants | `TESTS=12 PASS=12 FAIL=0` | same mutations |
| smoke | sby `prove` of `formal/props.sby` (P1–P8) | `successful proof by k-induction` | `formal/negctl.sh`: SDA glitch / no 2-cycle minimum / SCL stuck / DIVIDER writable → FAIL |
| smoke | sby `prove` of `formal/equiv_miter.v` (`sv ≡ xls`), `formal/equiv.sh` | `successful proof by k-induction` | mutated spec (NACK polarity / SDA glitch) → FAIL **[P2 done]** |
| smoke | `tests/i2c/formal/props.sh <work> xls` — the same properties on the generated kernel | PROVEN | — (covered by the equivalence) |
| smoke | `tests/i2c/xls/negctl.sh <work>` — the four faults injected in the DSLX spec | all red in iverilog and cocotb | — |
| smoke | `tests/i2c/run_sim.sh <variant> <work>` = the four sim gates in one call | exit 0 | — |
| regression | `tests/i2c/run_gds.sh <sv\|xls>` (suites `e2e/i2c-sv-gds`, `e2e/i2c-xls-gds`): ORFS sky130hd `make … all gds`, GDS non-empty | GATE flow PASS | missing Verilog file → make fails **[P3 done]** |
| regression | KLayout readback of each `6_final.gds` | `GDS-READ-OK top=i2c_master cells ≥ 50 layers ≥ 10` | — |
| regression | Magic DRC on each `6_final.gds` | `DRC-VIOLATIONS: 0` | `run_gds_negctl.sh`: counted / missing line → red **[P3 done]** |
| regression | netgen LVS (gate level) each | `Netlists match uniquely` (port errors accepted) | one instance deleted → `Netlists do not match` while netgen rc is still 0 **[P3 done]** |
| regression | `6_finish.rpt` WNS each | 3rd column numeric and ≥ 0 | `wns max -0.05` / non-numeric → red **[P3 done]** |
| regression | QoR line (`QOR <variant> stdcells= area_um2= wns=`), sv vs xls | recorded below | — |

### 8a. GDS results (2026-12-23, darwin arm64, ORFS sky130hd, 10 ns clock, CORE_UTILIZATION 40)

| variant | flow | GDS readback | Magic DRC | netgen LVS | WNS / TNS | std cells | std-cell area |
|---|---|---|---|---|---|---|---|
| `sv`  | PASS | top=i2c_master, 76 cells, 39 layers | **0 violations** | match uniquely | **0.00 / 0.00** | 1276 | 9218 µm² |
| `xls` | PASS | top=i2c_master, 78 cells, 39 layers | **0 violations** | match uniquely | **0.00 / 0.00** | 1213 | 8995 µm² |

The generated kernel is 2.4 % smaller than the hand-written one at identical timing (XLS's
one-hot priority selectors vs. the hand-written `always @*` case). Worst slack 3.41 ns at the
10 ns period — the constraint is the testbench's 100 MHz, not a timing push. Judges live in
`gds_judge.sh` (single source of truth); `run_gds_negctl.sh` shows all seven red on corrupted
artefacts of a real run. `tests/orfs/lvs_prep.py` gained an optional top-name argument
(default `gcd`, unchanged for the existing gate). The XLS kernel for `i2c-xls` is generated at
run time into the work dir and passed to ORFS through `I2C_XLS_DIR` (fail-closed if unset).

cocotb tests: T1 reset releases the bus · T2 single write + STOP with all timing minimums measured
on the pins · T3 burst write · T4 write → repeated START → read → NACK → STOP · T5 address NACK →
INT.NACK, bus held, then STOP · T6 clock stretching in a data bit and in the ACK bit · T7 random
transactions (seeded) against the reference byte log · T8 the three mode settings of §5 · T9
commands ignored when EN=0 or idle without START · T10 reset mid-transaction · T11 W1C + irq
level · T12 RO/WO register behaviour.

## 9. Layout

```
tests/i2c/README.md            this spec
tests/i2c/rtl/                 i2c_master.v (shell), i2c_next.v (sv kernel)        [P1 done]
tests/i2c/xls/spec/            i2c_next.x (DSLX kernel)                            [P2 done]
tests/i2c/xls/shell/           i2c_master.v (shell), i2c_next_named.v (named-port adapter)   [P2 done]
tests/i2c/xls/gen.sh           DSLX → <work>/<module>.v (default module i2c_next; SPEC= for negctl)   [P2 done]
tests/i2c/xls/negctl.sh        four DSLX-spec faults → iverilog + cocotb red      [P2 done]
tests/i2c/tb/                  tb_i2c_master.v, i2c_slave_bfm.v, run_sim.sh, negctl.sh   [P1 done]
tests/i2c/tb/cocotb/           tb_i2c_cocotb.v, i2c_bus.py, test_i2c_master.py     [P1 done]
tests/i2c/formal/              props_wrapper.v, props.sby, props.sh, negctl.sh,
                               equiv_miter.v, equiv.sby, equiv.sh                [P1/P2 done]
tests/orfs/i2c-sv/, i2c-xls/   config.mk, constraint.sdc (materialized like ibex)   [P3 done]
tests/i2c/run_gds.sh           ORFS → GDS → readback → DRC → LVS → WNS, QOR line     [P3 done]
tests/i2c/gds_judge.sh         the four signoff judges (sourced by gate and negctl)  [P3 done]
tests/i2c/run_gds_negctl.sh    7 judge negative controls on corrupted artefacts    [P3 done]
docs/                          pitfalls / lessons / handoff / coverage              [P5]
```

## 10. Assumptions and open items

1. Single master. A START while the bus is not free (`scl_i` or `sda_i` low) waits in IDLE until
   both are high; there is no stuck-bus recovery or timeout in the first cut. `CMD.STOP` cancels
   such a pending START.
2. Clock stretching is unlimited; the timeout variant (§7) adds ERR.
3. `clk >= 20x SCL` is assumed (2-flop sync + mid-high sampling). The examples assume 100 MHz.
4. DIVIDER writes during BUSY are ignored (the engine is counting against it) **[P1]**; ADDR /
   RD_NWR are sampled when a START actually begins; CTRL.EN = 0 aborts; TXDATA is latched at the
   start of a WRITE byte, so pre-loading the next byte during the current one is safe.
5. The TB asserts minimums on the pins with the synchronizer delay included; a reading that is
   short by the synchronizer delay is a real failure, not a tolerance.
6. Timing-table values are from memory of UM10204 rev.6 — to be confirmed against the PDF if one
   is supplied (add it to OpenViking and I will cite clause numbers).
