The `async_filo` module implements an asynchronous First-In-Last-Out (FILO) buffer with independent read and write clocks. It manages data storage using Gray-coded read and write pointers to handle clock domain crossings. 

Perform a LINT code review on the `async_filo` module, addressing the following issues to provide clean, synthesizable RTL code:

  - Multi-Driven Signal Issues
    Identify and resolve signals that are driven from multiple always blocks or continuous assignments, which can lead to unpredictable behavior.
  - Unused Signals
    Identify and remove signals that are declared but never used, which may indicate redundant logic or an incomplete design.
  - Incorrect Procedural Assignment
    Avoid using both procedural (always block) and continuous (assign) assignments for the same signal.
  - Improper Reset Handling
    Check for improper or inconsistent reset behavior in w_rst and r_rst, ensuring that all necessary registers reset properly.
  - Unnecessary Initial Block on Constant Parameters
    Remove initial blocks that check constant parameters at runtime, as they are not synthesizable and may cause unexpected behavior in hardware.
  - Dead Code
    Identify and remove unreachable case statements or conditions that will never be executed.

## 起點檔(repo 內 `src/`;完成品放 `solution/`,檔名自取)
- `src/async_filo.sv`

## 交付
- RTL 檔放 `solution/*.sv`(module 名 `async_filo`)— 檔名不拘,toplevel 以參數為準。
- 本題另有官方 lint 判準(`verilator --lint-only -Wall`):交付檔名須與其內的 module 名一致(DECLFILENAME — 上一則「檔名不拘」的例外),且不得有 lint 警告。