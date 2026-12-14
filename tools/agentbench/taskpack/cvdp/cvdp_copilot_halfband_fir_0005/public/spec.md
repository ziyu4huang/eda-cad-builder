The `halfband_fir` module contains internal logic that will be the focus of the review. Perform a LINT code review on the `halfband_fir` module, addressing the four following issues:

- Unused parameter
- Mixing blocking and non-blocking assignments

Only give the Lint clean RTL in the response

## 起點檔(repo 內 `src/`;完成品放 `solution/`,檔名自取)
- `src/halfband_fir.sv`

## 交付
- RTL 檔放 `solution/*.sv`(module 名 `halfband_fir`)— 檔名不拘,toplevel 以參數為準。
- 本題另有官方 lint 判準(`verilator --lint-only -Wall`):交付檔名須與其內的 module 名一致(DECLFILENAME — 上一則「檔名不拘」的例外),且不得有 lint 警告。