The module `car_parking_system` is an FSM-based parking management system that tracks vehicle entries, exits, parking fees, and warning alerts. It dynamically adjusts fees based on time-of-day constraints and supports alerts for overstayed vehicles. The system operates in four states: `IDLE`, `ENTRY_PROCESSING`, `EXIT_PROCESSING`, and `FULL`, managing vehicle movement and parking availability.

Perform a LINT code review on the `car_parking_system` module, addressing all the following issues:

- Unused signal declarations  
- Non-blocking assignments in combinational processes  
- Incorrect delay handling in simulation timing

## 起點檔(repo 內 `src/`;完成品放 `solution/`,檔名自取)
- `src/car_parking_system.sv`

## 交付
- RTL 檔放 `solution/*.sv`(module 名 `car_parking_system`)— 檔名不拘,toplevel 以參數為準。
- 本題另有官方 lint 判準(`verilator --lint-only -Wall`):交付檔名須與其內的 module 名一致(DECLFILENAME — 上一則「檔名不拘」的例外),且不得有 lint 警告。