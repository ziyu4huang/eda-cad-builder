A 32-bit direct-mapped cache `ddm_cache` asynchronously resets all entries when rst_n is low. On each clock edge, it returns cached data on a hit or fetches and caches data on a miss, while writes update the cache or directly access memory when uncached.

Perform a LINT code review on the `ddm_cache` module, addressing the following issues:

- Mismatch in constant size used in expression
- Mixing of blocking and non-blocking assignments

Only give the Lint clean RTL code in the response

## 起點檔(repo 內 `src/`;完成品放 `solution/`,檔名自取)
- `src/ddm_cache.sv`

## 交付
- RTL 檔放 `solution/*.sv`(module 名 `ddm_cache`)— 檔名不拘,toplevel 以參數為準。
- 本題另有官方 lint 判準(`verilator --lint-only -Wall`):交付檔名須與其內的 module 名一致(DECLFILENAME — 上一則「檔名不拘」的例外),且不得有 lint 警告。