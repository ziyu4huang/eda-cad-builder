The `binary_to_gray` module is designed to convert an N-bit binary input into its N-bit Gray code equivalent using combinational logic. The module applies the XOR transformation to generate the Gray code output, ensuring that only one bit changes between consecutive values.

Perform a LINT code review on the `binary_to_gray` module, addressing the following issues to provide clean synthesizable RTL code.

  - Multi-Driven Signal Issues.
    Identify and resolve any signals driven from multiple sources, which can lead to unpredictable behavior.
  - Unused Signal.
    Identify and remove signals that are declared but never used in the design.
  - Incorrect Procedural Assignment.
    Avoid using procedural and continuous assignments for the same signal.
  - Mismatched Signal Types
    Ensure that signal types are correctly defined to match their usage in the design.

## 起點檔(repo 內 `src/`;完成品放 `solution/`,檔名自取)
- `src/binary_to_gray.sv`

## 交付
- RTL 檔放 `solution/*.sv`(module 名 `binary_to_gray`)— 檔名不拘,toplevel 以參數為準。
- 本題另有官方 lint 判準(`verilator --lint-only -Wall`):交付檔名須與其內的 module 名一致(DECLFILENAME — 上一則「檔名不拘」的例外),且不得有 lint 警告。