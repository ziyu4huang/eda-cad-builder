The `caesar_cipher` module implements a character-shift cipher for 8-bit ASCII characters using a 4-bit shift key (`key`). It handles uppercase and lowercase alphabetical characters within the ASCII range.

Perform a **LINT code review** on the `caesar_cipher` module, focusing on the following issues:

- **Bit-width mismatches**
- **Potential truncation or expansion of intermediate expressions**

## 起點檔(repo 內 `src/`;完成品放 `solution/`,檔名自取)
- `src/caesar_cipher.sv`

## 交付
- RTL 檔放 `solution/*.sv`(module 名 `caesar_cipher`)— 檔名不拘,toplevel 以參數為準。
- 本題另有官方 lint 判準(`verilator --lint-only -Wall`):交付檔名須與其內的 module 名一致(DECLFILENAME — 上一則「檔名不拘」的例外),且不得有 lint 警告。