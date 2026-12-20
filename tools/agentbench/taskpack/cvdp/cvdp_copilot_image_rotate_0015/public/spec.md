The module **image_rotate** contains only **sequential logic**. Perform an **area and latency optimization** by focusing on modifying the **sequential logic components** while ensuring that:  

- The optimized design **retains functional equivalence** with the original module.  
- The **interface module must remain unchanged** (i.e., input/output ports should be preserved).  
- The modifications must lead to a **measurable reduction in area**, specifically by **reducing the number of cells used** for logic operations.  
- The **minimum reduction threshold** to be considered an improvement is:  
  - **Cells: Minimum 25% reduction**  
- The **output latency must be reduced by 3 cycles** as part of the optimization.

## 起點檔(repo 內 `src/`;完成品放 `solution/`,檔名自取)
- `src/image_rotate.sv`

## 交付
- RTL 檔放 `solution/*.sv`(module 名 `image_rotate`)— 檔名不拘,toplevel 以參數為準。