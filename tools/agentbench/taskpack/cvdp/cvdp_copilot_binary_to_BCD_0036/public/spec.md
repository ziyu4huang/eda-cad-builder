The `binary_to_bcd` module is designed to convert an 8-bit binary input into a 12-bit BCD (Binary-Coded Decimal) output using the Double Dabble algorithm. The module processes the binary input bit by bit, shifting and adjusting BCD digits to ensure correct decimal representation.

Perform a LINT code review on the `binary_to_bcd` module, addressing the following issues:

  - Width Mismatch
    Identify and correct instances where signal assignments or operations involve mismatched bit-widths.
  - Unused Signals
    Identify and remove any signals that are declared but never used in the design

Provide clean RTL without Lint errors in the response.

## 起點檔(repo 內 `src/`;完成品放 `solution/`,檔名自取)
- `src/binary_to_bcd.sv`

## 交付
- RTL 檔放 `solution/*.sv`(module 名 `binary_to_bcd`)— 檔名不拘,toplevel 以參數為準。
- 本題另有官方 lint 判準(`verilator --lint-only -Wall`):交付檔名須與其內的 module 名一致(DECLFILENAME — 上一則「檔名不拘」的例外),且不得有 lint 警告。