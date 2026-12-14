Perform a LINT code review on the `image_rotate` module, addressing the following issues:

- Width mismatches in expressions  
- Unused parameters
- Unused signals
- Overlapping case conditions
- Blocking assignment in sequential logic
- Mixed blocking and non-blocking assignments to same variable

Only provide the Lint-clean RTL in the response.

## 起點檔(repo 內 `src/`;完成品放 `solution/`,檔名自取)
- `src/image_rotate.sv`

## 交付
- RTL 檔放 `solution/*.sv`(module 名 `image_rotate`)— 檔名不拘,toplevel 以參數為準。
- 本題另有官方 lint 判準(`verilator --lint-only -Wall`):交付檔名須與其內的 module 名一致(DECLFILENAME — 上一則「檔名不拘」的例外),且不得有 lint 警告。