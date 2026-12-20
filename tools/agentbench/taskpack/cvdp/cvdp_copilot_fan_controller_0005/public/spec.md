Perform a LINT code review on the `fan_controller` module, addressing the two following issues:

RHS width is less than LHS width in signal assignment.
LHS width is less than RHS width in signal assignment.

## 起點檔(repo 內 `src/`;完成品放 `solution/`,檔名自取)
- `src/fan_controller.sv`

## 交付
- RTL 檔放 `solution/*.sv`(module 名 `fan_controller`)— 檔名不拘,toplevel 以參數為準。
- 本題另有官方 lint 判準(`verilator --lint-only -Wall`):交付檔名須與其內的 module 名一致(DECLFILENAME — 上一則「檔名不拘」的例外),且不得有 lint 警告。