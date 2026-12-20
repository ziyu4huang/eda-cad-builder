The module `sync_serial_communication_tx_rx` contains both sequential and combinational logic. The goal is to perform area optimization by modifying both the sequential and combinational logic components while retaining functional equivalence with the original module.

Perform an area and timing optimization while ensuring that:

-  The optimized design retains functional equivalence with the original module.
-  The number of always blocks is minimized to improve synthesis efficiency.
-  Minimize combinational logic wherever necessary to improve timing and area efficiency.
-  The overall rolling behavior is preserved, ensuring correctness in dice value updates and latching.
-  Maintain one clock cycle latency for all operations, ensuring immediate updates on valid transitions.


### Requirements:
**Latency Increase:** Increase latency by 3 cycles to allow for area savings while maintaining performance.
 **Area Reduction:** The modifications should lead to a measurable reduction in area, specifically in wires and cells count.
**Improvement Threshold:** The minimum reduction in area should be at least 9% to be considered an improvement.

## 起點檔(repo 內 `src/`;完成品放 `solution/`,檔名自取)
- `src/sync_serial_communication_top.sv`

## 交付
- RTL 檔放 `solution/*.sv`(module 名 `sync_serial_communication_tx_rx`)— 檔名不拘,toplevel 以參數為準。