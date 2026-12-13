# rvasm fixtures(D1:RISC-V R0 組譯器)

`tools/rvasm.py` = repo 內 RV32I/RV32E(+Zicsr)組譯器,純 python stdlib、離線。
定位:GCC cross(D3)前的最小組譯路徑 — SERV(RV32E)能執行組合語言程式,
不用 binutils/GCC。verify 的 4 個 gate(77→81)吃本目錄 fixture。

## Gate 對應

| fixture | gate | 驗什麼 |
|---|---|---|
| `enc-base.S` / `.hex` | (1) | RV32I 全格式編碼 vs 手推 spec 金值 |
| `expand.S` / `.hex` | (2) | 偽指令展開(lui+addi/負數/ABI 名)、指示詞、稀疏 `.org`(`@` 斷點) |
| `err-*.S` ×4 | (3) | 必敗:rv32e 超暫存器面 / 未知指令 / branch 超範 / 未定義符號 |
| `serv_run.S` / `.hex` + `serv_run_tb.v` | (4) | **SERV 真機實跑組譯產出**(icarus;迴圈求和 1..5 + lui → dbus 寫出 0x100F @ 0)|

`smoke.S` / `.hex` = SERV 煙囪程式組語版(`tests/serv/serv_smoke_tb.v` inline 5 條
的真機金值),作為文件性錨點(gate 1 的 enc-base 已含同值前 4 條)。

## 金值方法(為什麼可信)

1. **手推 spec 值先行**:`.hex` 金值先逐位元由 RISCV spec 欄位定義手推(commit 在前),
   工具輸出再 diff — 任何差異兩邊都要重查,不是「工具生金值」的自我確認。
   過程實績:手推錯 9 處、工具錯 3 處(B-type imm[4:1] 欄位、imm[12] 漏 bit31、
   pass1 多 word 展開位址預算),全數消解後兩邊一致。
2. **真機錨點**:enc-base 前 4 條 + smoke 5 條 = `serv_smoke_tb.v` 已在真 SERV RTL
   跑過的編碼;`ret` = 00008067 慣用值。
3. **e2e 終審**:`serv_run.hex` 由真 SERV RTL 執行 — 分支取/不取、負立即、lui、
   往返跳躍、store 任一編碼錯都會讓 dbus 寫出的 0x100F 對不上。

## rvasm 契約備忘(詳見 tools/rvasm.py 檔頭)

- branch/jal 的**數字運算元 = 相對偏移、符號 = 絕對位址**(GAS 慣例)。
- `li/la` 對**符號**恆展開 lui+addi 兩條(lo=0 也照加)— pass1 定址需要確定性
  大小;數字面面值 12-bit 內 = 單條 addi。`call/tail` 恆 2 條。
- hex 輸出 = `$readmemh` 相容:子字資料(.byte/.half/.ascii)攤進所屬 word,
  位址斷點插 `@word-index` 行;`bin` = 從 0 舖到 max_end 的 little-endian 裸位元組。
- R0 限制:字串內不可含 `#`;無 numeric local labels(1f/1b)、無 ELF、無
  section/linker(單一平坦位址空間)。M/C extension 未含(Ibex 跑 RV32I 程式 OK)。
