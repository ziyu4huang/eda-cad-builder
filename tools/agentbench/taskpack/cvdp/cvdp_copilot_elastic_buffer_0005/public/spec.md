The `elastic_buffer_pattern_matcher` module takes an input data and multiple predefined input patterns (controlled by `NUM_PATTERNS`) and compares the data with each pattern to output a signal that indicates if the input approximately matches each pattern within a specified error tolerance(controller by `i_error_tolerance`). The input `i_mask` controls which bits have to be ignored in the comparison. The module produces a synchronized output along with a valid signal indicating whether the match criteria are met.
Note: Parameter `WIDTH` represents the width of the input data, a single pattern and a single mask.

Perform a **LINT code review** on the `elastic_buffer_pattern_matcher` module, addressing the following issues:

- **Undriven/unused signals**
- **Incorrect signal widths**
- **Assigning to input/const variable**
- **Signals driven by multiple sources**
- **Mixing blocking and non-blocking assignments**
- **Blocking assignment in sequential logic process**

## 起點檔(repo 內 `src/`;完成品放 `solution/`,檔名自取)
- `src/elastic_buffer_pattern_matcher.sv`

## 交付
- RTL 檔放 `solution/*.sv`(module 名 `elastic_buffer_pattern_matcher`)— 檔名不拘,toplevel 以參數為準。
- 本題另有官方 lint 判準(`verilator --lint-only -Wall`):交付檔名須與其內的 module 名一致(DECLFILENAME — 上一則「檔名不拘」的例外),且不得有 lint 警告。