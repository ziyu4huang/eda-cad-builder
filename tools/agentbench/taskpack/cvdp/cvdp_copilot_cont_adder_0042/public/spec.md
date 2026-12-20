The `cont_adder` module performs continuous accumulation of weighted input data, computes an average over a configurable window, and generates threshold flags based on the accumulated sum. It supports different accumulation modes via the `ACCUM_MODE` parameter.

Perform a **LINT code review** on the `cont_adder` module, addressing the following issues:

- **Width Expansion and Truncation Warnings**  
- **Width Mismatch**  
- **Unused Parameter**  

Ensure that the updated RTL code maintains its original functionality while resolving all lint warnings and errors.

## 起點檔(repo 內 `src/`;完成品放 `solution/`,檔名自取)
- `src/cont_adder.sv`

## 交付
- RTL 檔放 `solution/*.sv`(module 名 `cont_adder`)— 檔名不拘,toplevel 以參數為準。
- 本題另有官方 lint 判準(`verilator --lint-only -Wall`):交付檔名須與其內的 module 名一致(DECLFILENAME — 上一則「檔名不拘」的例外),且不得有 lint 警告。