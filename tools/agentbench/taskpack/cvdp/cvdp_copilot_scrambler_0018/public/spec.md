The `inter_block` module instantiates the `intra_block` module, which should be excluded from consideration during the review. In addition to this instantiation, the `inter_block` module contains internal logic that will be the focus of the review. Perform a LINT code review on the `inter_block` module, addressing the two following issues:

- Unused signals.  
- Mixing blocking and non-blocking assignments.

## 起點檔(repo 內 `src/`;完成品放 `solution/`,檔名自取)
- `src/inter_block.sv`

## 固定依賴檔(`deps/`;不需修改、不要複製進 `solution/` — verifier 自動一併編譯)
- `deps/intra_block.sv`

## 交付
- RTL 檔放 `solution/*.sv`(module 名 `inter_block`)— 檔名不拘,toplevel 以參數為準。
- 本題另有官方 lint 判準(`verilator --lint-only -Wall`):交付檔名須與其內的 module 名一致(DECLFILENAME — 上一則「檔名不拘」的例外),且不得有 lint 警告。