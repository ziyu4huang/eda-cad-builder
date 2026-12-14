The module `Bitstream` performs the conversion of an 8-bit byte stream into a bit stream, controlled by a finite state machine (FSM) with states `IDLE`, `WaitR`, and `Ready`. It manages data flow through input signals `rempty_in` and `rinc_in`, and outputs bits sequentially using the `o_bit` signal. The module uses internal registers to buffer incoming bytesand tracks the bit position to extract and transmit individual bits.

Perform a LINT code review on the `Bitstream` module, addressing all the following issues:

- Bit range assigned in reverse order
- Truncation of bits when assigning values
- Case conditions overlap in FSM
- Unused signal bits
- Width mismatch in the `case` expression
- Signal inferred as a latch

## 起點檔(repo 內 `src/`;完成品放 `solution/`,檔名自取)
- `src/Bitstream.sv`

## 交付
- RTL 檔放 `solution/*.sv`(module 名 `Bitstream`)— 檔名不拘,toplevel 以參數為準。
- 本題另有官方 lint 判準(`verilator --lint-only -Wall`):交付檔名須與其內的 module 名一致(DECLFILENAME — 上一則「檔名不拘」的例外),且不得有 lint 警告。