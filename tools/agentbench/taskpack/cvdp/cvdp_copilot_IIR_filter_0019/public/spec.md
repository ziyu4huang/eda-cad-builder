The `iir_filter` module is a sequential module implementing an IIR filter with 16-bit signed arithmetic. It maintains historical input and output values to compute the next filter output. However, the module contains several lint issues that may impact synthesis or simulation. 

---
Perform a **LINT code review** on the `iir_filter` module, addressing the following issues:

- **Unused parameter**  
- **Width mismatch**  
- **Latch inference**  
- **Undriven signal**  
- **Combinational logic in sequential block**  
- **Uninitialized register**  

---
Only provide the **Lint-clean RTL code** in the response.

## 起點檔(repo 內 `src/`;完成品放 `solution/`,檔名自取)
- `src/iir_filter.sv`

## 交付
- RTL 檔放 `solution/*.sv`(module 名 `iir_filter`)— 檔名不拘,toplevel 以參數為準。
- 本題另有官方 lint 判準(`verilator --lint-only -Wall`):交付檔名須與其內的 module 名一致(DECLFILENAME — 上一則「檔名不拘」的例外),且不得有 lint 警告。