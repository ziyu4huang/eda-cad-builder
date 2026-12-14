The module `elevator_control_system` is an FSM-based elevator control system that manages multiple floors, prioritizes call requests, and handles emergency stops. It operates across six states: `IDLE`, `MOVING_UP`, `MOVING_DOWN`, `EMERGENCY_HALT`, `DOOR_OPEN`, and `OVERLOAD_HALT`, ensuring smooth and safe elevator operation.

Perform a LINT code review on the `elevator_control_system` module, addressing all the following issues:

- Incomplete case statement coverage  
- Blocking assignment used in a sequential process  
- Conflicting blocking and non-blocking assignments to the same variable
- Delayed assignment inside a combinational block

## 起點檔(repo 內 `src/`;完成品放 `solution/`,檔名自取)
- `src/elevator_control_system.sv`

## 固定依賴檔(`deps/`;不需修改、不要複製進 `solution/` — verifier 自動一併編譯)
- `deps/Binary2BCD.sv`
- `deps/floor_to_seven_segment.sv`

## 交付
- RTL 檔放 `solution/*.sv`(module 名 `elevator_control_system`)— 檔名不拘,toplevel 以參數為準。
- 本題另有官方 lint 判準(`verilator --lint-only -Wall`):交付檔名須與其內的 module 名一致(DECLFILENAME — 上一則「檔名不拘」的例外),且不得有 lint 警告。