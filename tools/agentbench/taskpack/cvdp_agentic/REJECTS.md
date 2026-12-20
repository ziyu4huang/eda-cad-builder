# CVDP agentic / heavy 拒收題留痕

靜態拒收(轉錄時 fail-closed;形態不明、資料缺陷或體積):

### ctx_gap(1 題)
- `cvdp_agentic_digital_stopwatch_0001`:prompt 點名的檔不在起始檔亦不在 patch:docs/digital_stopwatch_spec.md

### bundle_size(1 題)
- `cvdp_agentic_heavy_SoomRV_0002`:bundle 1034.31 MB > 上限 200 MB(體積,不收)

### oversize(1 題)
- `cvdp_agentic_heavy_deepfreeze_0027`:public/ 7.77 MB > 上限 5 MB

### harness_import_gap(1 題)
- `cvdp_agentic_heavy_verilog_axi_0001`:官方 harness 依賴本工具鏈沒有的套件:test_axil_ram.py→cocotbext

### tb_public_upstream(1 題)
- `cvdp_agentic_heavy_verilog_ethernet_0035`:prompt 要求 agent 使用 /code 下的測試檔 harness/35/test_udp_ip_rx.py(官方 agent 看得到該 TB);本 pack 以隱藏 TB 評分,任務條件與官方不符

動態拒收表(DYNAMIC_REJECT;初步驗證確認官方 harness 在本工具鏈跑不動、整題不產出;
表在 tools/agentbench/cvdp_agentic_transcribe.py,證據 = 初步驗證的 run log):

(無)
