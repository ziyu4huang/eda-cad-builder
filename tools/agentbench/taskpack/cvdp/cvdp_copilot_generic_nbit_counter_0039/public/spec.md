The module **generic_counter.sv** implements a parameterized counter with multiple counting modes (BINARY_UP, BINARY_DOWN, MODULO_N, JOHNSON, GRAY, and RING) using both sequential logic for counting operations and combinational logic for output selection. Perform an **area optimization** by focusing on modifications that reduce the utilization of both **cells** and **wires**. Ensure that:

- The optimized design retains **functional equivalence** with the original module.
  - The number of always blocks is minimized.
  - Minimize combinational logic wherever necessary.
  - The overall behavior for each counting mode is preserved.
  - Maintain one clock cycle **Latency**
- The modifications lead to a measurable **reduction in area**, with improvements targeted for both **cells** and **wires**.
  - The minimum reduction threshold must be **16%** for wires and **20%** for cells to be considered an improvement.

## 起點檔(repo 內 `src/`;完成品放 `solution/`,檔名自取)
- `src/generic_counter.sv`

## 交付
- RTL 檔放 `solution/*.sv`(module 名 `generic_counter`)— 檔名不拘,toplevel 以參數為準。