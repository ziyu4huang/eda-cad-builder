# cid007-synth demo — 任務規格(自含小題;CVDP cid007 synth 面的形)

`demo_area` 是先暫存再選擇的資料路徑:請做面積最佳化 — 在埠面(`clk / rst_n / a / b /
sel / y / y_mirror`)不變的前提下,減少 `cells` 與 `wires`(以官方同形 synth.tcl 綜合後,
相對起點設計任一項下降 ≥ 10% 即算改善;`y_mirror` 只須等於 `y`)。

- 起點檔:`src/demo_area.sv`
- 交付:RTL 放 `solution/*.sv`(module 名 `demo_area`);本 demo 無 sim 判準,只比 synth stats。
