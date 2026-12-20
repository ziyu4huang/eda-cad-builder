# cid007-lint demo — 任務規格(自含小題;CVDP cid007 lint 面的形)

對 `demo_lint`(8-bit 致能計數器)做 lint code review:交付的 RTL 須通過
`verilator --lint-only -Wall -Wno-EOFNEWLINE <lint_config.vlt>`(rc = 0)。埠面
(`clk / rst_n / en / count`)不變;本 demo 無 sim 判準。

- 起點檔:`src/demo_lint.sv`
- 交付:RTL 放 `solution/*.sv`(module 名 `demo_lint`;檔名須與 module 名一致 —
  DECLFILENAME 在 -Wall 內)。
