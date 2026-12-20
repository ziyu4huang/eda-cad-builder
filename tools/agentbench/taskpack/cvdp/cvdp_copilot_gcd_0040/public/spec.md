The `lcm_3_ip` module calculates the Least Common Multiple (LCM) of three WIDTH-bit inputs using the gcd_3_ip module instantiations that calculate the Greatest Common Divisor (GCD)  of three WIDTH-bit inputs.

Perform a **LINT code review** on the `lcm_3_ip` module and all submodules, addressing the following issues:

- **Unused signals**
- **Incorrect signal widths**
- **Assigning to input/const variable**

## 起點檔(repo 內 `src/`;完成品放 `solution/`,檔名自取)
- `src/gcd_top.sv`

## 交付
- RTL 檔放 `solution/*.sv`(module 名 `lcm_3_ip`)— 檔名不拘,toplevel 以參數為準。
- 本題另有官方 lint 判準(`verilator --lint-only -Wall`):交付檔名須與其內的 module 名一致(DECLFILENAME — 上一則「檔名不拘」的例外),且不得有 lint 警告。