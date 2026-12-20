The given design consists of three modules:
- **top_manchester:** A container module that instantiates two submodules.
- **manchester_encoder:** Implements Manchester encoding.
- **manchester_decoder:** Implements Manchester decoding.

For this lint code review, **exclude** the instantiation details in the `top_manchester` module from consideration. Focus your review on the internal logic of the `manchester_encoder` and `manchester_decoder` modules. Specifically, address the following issues:

1. **Unused Signals:**  
   Identify and remove any signals that are declared but never used in the design.

2. **Mixing Blocking and Non-Blocking Assignments:**  
   Review each always_ff block to ensure that only non-blocking assignments are used for sequential logic. Correct any instances where blocking assignments are mixed with non-blocking assignments within the same clocked process.

## 起點檔(repo 內 `src/`;完成品放 `solution/`,檔名自取)
- `src/top_manchester.sv`

## 交付
- RTL 檔放 `solution/*.sv`(module 名 `top_manchester`)— 檔名不拘,toplevel 以參數為準。
- 本題另有官方 lint 判準(`verilator --lint-only -Wall`):交付檔名須與其內的 module 名一致(DECLFILENAME — 上一則「檔名不拘」的例外),且不得有 lint 警告。