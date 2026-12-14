The module fan_controller.sv contains both sequential and  combinational logic. Perform an area optimization by focusing on modifying the combinational logic components. Ensure that:

 - The optimized design retains functional equivalence with the original module.
 - The interface module should remain the same. 
 - The modifications lead to a measurable reduction in area, evaluated using wires and cells
 - The minimum reduction threshold must be 5% for wires or 3% for cells to be considered an improvement.

## 起點檔(repo 內 `src/`;完成品放 `solution/`,檔名自取)
- `src/fan_controller.sv`

## 交付
- RTL 檔放 `solution/*.sv`(module 名 `fan_controller`)— 檔名不拘,toplevel 以參數為準。