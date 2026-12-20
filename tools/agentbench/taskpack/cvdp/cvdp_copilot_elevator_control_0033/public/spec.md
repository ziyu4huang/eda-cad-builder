The module `elevator_control_system` implements an FSM-based elevator control system capable of managing multiple floors, handling call requests, and responding to emergency stops. The system transitions between five states: `IDLE`, `MOVING_UP`, `MOVING_DOWN`, `EMERGENCY_HALT`, `DOOR_OPEN` and `OVERLOAD_HALT`. It prioritizes floor requests based on direction, moving to the highest or lowest requested floor accordingly. The `elevator_control_system` module instantiates the `floor_to_seven_segment` module, which should be excluded from consideration during the review

Perform a LINT code review on the `elevator_control_system` module, addressing all the following issues:

- Truncation of bits when assigning values  
- Width mismatch in assignments  
- Unused signal bits  
- Incomplete `case` statement coverage  
- Blocking assignment used in a sequential process  
- Conflicting blocked and non-blocking assignments

## 起點檔(repo 內 `src/`;完成品放 `solution/`,檔名自取)
- `src/elevator_control_system.sv`

## 固定依賴檔(`deps/`;不需修改、不要複製進 `solution/` — verifier 自動一併編譯)
- `deps/Binary2BCD.sv`
- `deps/floor_to_seven_segment.sv`

## 交付
- RTL 檔放 `solution/*.sv`(module 名 `elevator_control_system`)— 檔名不拘,toplevel 以參數為準。
- 本題另有官方 lint 判準(`verilator --lint-only -Wall`):交付檔名須與其內的 module 名一致(DECLFILENAME — 上一則「檔名不拘」的例外),且不得有 lint 警告。