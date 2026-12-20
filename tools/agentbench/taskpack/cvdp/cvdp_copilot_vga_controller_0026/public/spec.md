The module `vga_controller.sv` contains sequential logic. Perform an **area optimization** by focusing on modifying the sequential logic components. Ensure that:
- The optimized design retains full functional equivalence with the original module.
- The design latency remains unchanged (1 cycle).
- The modifications result in a measurable reduction in area, specifically in the number of cells and wires.
- The minimum improvement thresholds to be considered are 49% reduction in cells or 52% reduction in wires compared to the original implementation.

## 起點檔(repo 內 `src/`;完成品放 `solution/`,檔名自取)
- `src/vga_controller.sv`

## 交付
- RTL 檔放 `solution/*.sv`(module 名 `vga_controller`)— 檔名不拘,toplevel 以參數為準。