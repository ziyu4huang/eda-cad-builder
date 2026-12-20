# 環境對照(本 taskpack ↔ 官方容器)

官方 `instruction.md` 與 starter 檔案寫的是容器內的絕對路徑;在本 harness 的對應如下
(工作目錄 = 你收到這份 `public/` 的目錄):

| 官方容器路徑 | 本 harness |
|---|---|
| `/app/circuit.spi`(起始網表)| `starter/circuit.spi` |
| `/app/testbench/…`(公開開發用 testbench)| `starter/testbench/…` |
| `/app/…` 其餘 starter 檔 | `starter/…` |
| `/opt/analog-arena/SKY130_NETLIST_GUIDE.md` | `opt-analog-arena/SKY130_NETLIST_GUIDE.md` |
| `/opt/analog-arena/check_circuit.py`(+ `sky130_pdk_subcircuits.txt`)| `opt-analog-arena/…`(可自行執行:`python3 opt-analog-arena/check_circuit.py <網表> [--allow-ideal R C …]`)|
| 交付物 `/app/circuit.spi` | **`solution/circuit.spi`**(相對於工作目錄)|
| `/opt/sky130/pdk/sky130A/…`(SKY130 PDK)| 套件的 sky130A PDK(ngspice 模型;路徑見執行環境)|

模擬器 = `ngspice`(PATH 上)。交付時只需要 `solution/circuit.spi`;評分在隔離的
verifier 進行,你不會看到隱藏的評分 testbench。
