**The `hill_cipher` module** is designed to encrypt a 15-bit plaintext (composed of three 5-bit letters) using a 45-bit key (interpreted as a 3×3 matrix of 5-bit elements). The module operates in a finite state machine, transitioning through `IDLE`, `COMPUTE`, `COMPUTE_MOD`, and `DONE` states, and outputs a 15-bit ciphertext alongside a `done` signal.

Perform a **LINT code review** on the `hill_cipher` module, addressing the following issues:

- **Bit truncation warnings**  
- **Modulo operation width mismatches**  
- **Mismatch between declared signal widths and assigned constants**  
- **Signal initialization**

## 起點檔(repo 內 `src/`;完成品放 `solution/`,檔名自取)
- `src/hill_cipher.sv`

## 交付
- RTL 檔放 `solution/*.sv`(module 名 `hill_cipher`)— 檔名不拘,toplevel 以參數為準。
- 本題另有官方 lint 判準(`verilator --lint-only -Wall`):交付檔名須與其內的 module 名一致(DECLFILENAME — 上一則「檔名不拘」的例外),且不得有 lint 警告。