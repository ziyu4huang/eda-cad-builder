# XLS HLS 前端 fixture(Phase 5)

mac16 = 16-bit MAC(wrap-around),spec → GDS 全鏈的驗證載體。

## 檔案

- `spec/mac.x` — DSLX spec(`fn mac16(a,b,c) -> u16 { a*b+c }`;含 #[test])
- `mac_tb.v` — self-checking TB:黃金值 =(a*b+c) mod 2^16,38 vectors
- `pnr_comb_flow.tcl` — OpenROAD 組合邏輯 P&R(無 clock → 無 CTS/SDC;
  env:WORK_DIR/REPO_ROOT/NETLIST/TOP/DRC_RPT/DEF_OUT)

## 一鍵全鏈

```bash
tools/xls2gds.sh tests/xls/spec/mac.x mac16 /tmp/mac-work tests/xls/mac_tb.v
# → mac16.ir / .opt.ir / .v / mac16_synth.v / mac16_out.def / mac16.gds
```

驗收 = tools/verify.sh 的「XLS HLS 前端(Phase 5)」5 gates:
HLS 前端(工具鏈)、行為驗證(TB)、asap7 綜合、P&R(routed DEF + 零 DRC)、
GDSII 產出(頭尾記錄 sanity)。
