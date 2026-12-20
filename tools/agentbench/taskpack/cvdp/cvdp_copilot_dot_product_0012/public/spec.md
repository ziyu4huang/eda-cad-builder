The given design consists of a single module:
- **`dot_product`:** The module computes the dot product of two input vectors using FSM computational flow, which supports integer values only, where the length of the vectors is specified dynamically using `dot_length_in` input. It processes the inputs based on their validity signals, accumulates the results, and outputs the final dot product along with a valid signal.

For this lint code review, focus on the internal logic of the `dot_product` module. Specifically, address the following issues:
- **Unused Signals**  
Identify and remove any signals that are declared but never used in the design.

- **Multi-Driven Signals**  
Identify and resolve any signals driven from multiple sources, which can lead to unpredictable behavior.

## 起點檔(repo 內 `src/`;完成品放 `solution/`,檔名自取)
- `src/dot_product.sv`

## 交付
- RTL 檔放 `solution/*.sv`(module 名 `dot_product`)— 檔名不拘,toplevel 以參數為準。
- 本題另有官方 lint 判準(`verilator --lint-only -Wall`):交付檔名須與其內的 module 名一致(DECLFILENAME — 上一則「檔名不拘」的例外),且不得有 lint 警告。