# 不收 / 拒收(留痕)

## 來源層(授權查證 2026-12-20;Direct 3,565 題的其餘部分)

| 原因 | 題數 | 說明 |
|---|---:|---|
| 授權鏈不清 | 1782 | 四個 LLM 訓練資料集來源(MG-Verilog / RTLPP / AutoVCoder 抓取面 / 來源未解析)— 發佈者自陳無法驗證個別樣本授權;analog-hdl / async_fifo 反查不到原 repo;8 個 OpenCores 專案頁抓不到 |
| copyleft(本輪不收) | 1078 | `pConst/basic_verilog`(無 LICENSE 檔,README 寫 CC BY-SA 4.0;709 題)與 GPL / LGPL / MPL / CC-BY-SA 來源;另含無 LICENSE 的 4 個 repo 與 非商用(deepfloat CC BY-NC) |
| 來源無法解析 | 12 | source_label 空、母題不在 1.1 索引(fail-closed) |
| Icarus 路線 | 1 | 上游把該評分路線硬釘在 Icarus 12.0;本 repo 是 13.0 |

## 動態拒收(雙向自檢不成立:正控不過,或官方負控 / 起始檔未被判定 FAIL;tools/agentbench/rtlbenchls_rejects.json)

- `s1quality.0cd444cd873fda6068e2.d914d62fb13b`:官方負控未被判 FAIL(rc=2):HARNESS rtlbenchls official_status=hold (ValueError: Complete transition theorem or reachable output counterexample remains unproven) Yosys/Slang global-event SEC
- `s1quality.561ef9a1faf7de2e7d9b.d572481c0b1a`:官方負控未被判 FAIL(rc=2):HARNESS rtlbenchls official_status=hold (ValueError: ValueError: Reachable-output search failed without a checked witness) Yosys/Slang global-event SEC
- `s1quality.8c38c63c02c2fae91b80.ab73db096ec9`:官方負控未被判 FAIL(rc=2):HARNESS rtlbenchls official_status=hold (ValueError: ValueError: Reachable-output search failed without a checked witness) Yosys/Slang global-event SEC
- `s1quality.a797a0d82c3ba7984f53.99c93cdfe20d`:官方負控未被判 FAIL(rc=2):HARNESS rtlbenchls official_status=hold (ValueError: Complete transition theorem or reachable output counterexample remains unproven) Yosys/Slang global-event SEC
- `s1quality.bed1fb03cabe705b9757.f59000307bb9`:官方負控未被判 FAIL(rc=2):HARNESS rtlbenchls official_status=hold (ValueError: ValueError: Reachable-output search failed without a checked witness) Yosys/Slang global-event SEC
- `s1quality.dceafa730570ebc5af6b.d52a2ecbde47`:官方負控未被判 FAIL(rc=2):HARNESS rtlbenchls official_status=hold (ValueError: Complete transition theorem or reachable output counterexample remains unproven) Yosys/Slang global-event SEC
- `s1quality.e5d557997d064d72d7a5.8b858b2c7d72`:官方負控未被判 FAIL(rc=2):HARNESS rtlbenchls official_status=hold (ValueError: Complete transition theorem or reachable output counterexample remains unproven) Yosys/Slang global-event SEC
- `t2.1.aer_out.block_6bf434bd18dc444d`:起始檔未被判 FAIL(rc=2):HARNESS rtlbenchls official_status=hold (ValueError: Submission changed the reviewed source state/initialization domain) Yosys/Slang global-event SEC
- `t2.1.review.0220abfc7cca9a27e8fe7c4f`:官方負控未被判 FAIL(rc=2):HARNESS rtlbenchls official_status=hold (ValueError: ValueError: Reachable-output search failed without a checked witness) Yosys/Slang global-event SEC
- `t2.1.review.1a213c08c361c5290938dc9b`:起始檔未被判 FAIL(rc=2):HARNESS rtlbenchls official_status=hold (ValueError: Sequential source lowering did not complete: revised) Yosys/Slang complete-event transition SEC
- `t2.1.review.200fb029b1117950afb66465`:起始檔未被判 FAIL(rc=2):HARNESS rtlbenchls official_status=hold (ValueError: Submission changed the reviewed source state/initialization domain) Yosys/Slang complete-event transition SEC
- `t2.1.review.24f8b2e51a46c5089aa04266`:起始檔未被判 FAIL(rc=2):HARNESS rtlbenchls official_status=hold (ValueError: Submission changed the reviewed source state/initialization domain) Yosys/Slang complete-event transition SEC
- `t2.1.review.2b571df7946398a35705bca9`:官方負控未被判 FAIL(rc=2):HARNESS rtlbenchls official_status=hold (ValueError: ValueError: Reachable-output search failed without a checked witness) Yosys/Slang global-event SEC
- `t2.1.review.30c5003eaa549650917a623e`:起始檔未被判 FAIL(rc=2):HARNESS rtlbenchls official_status=hold (ValueError: Sequential source lowering did not complete: revised) Yosys/Slang complete-event transition SEC
- `t2.1.review.34588a0e2128023578ca27f4`:起始檔未被判 FAIL(rc=2):HARNESS rtlbenchls official_status=hold (ValueError: Complete transition theorem or reachable output counterexample remains unproven) Yosys/Slang global-event SEC
- `t2.1.review.38d4581563f5b70feb2164e9`:起始檔未被判 FAIL(rc=2):HARNESS rtlbenchls official_status=hold (ValueError: Submission changed the reviewed source state/initialization domain) Yosys/Slang complete-event transition SEC
- `t2.1.review.3e21280937320534230a1616`:起始檔未被判 FAIL(rc=2):HARNESS rtlbenchls official_status=hold (ValueError: Submission changed the reviewed source state/initialization domain) Yosys/Slang complete-event transition SEC
- `t2.1.review.402a4a1968158473af14a04f`:官方負控未被判 FAIL(rc=2):HARNESS rtlbenchls official_status=hold (ValueError: ValueError: Reachable-output search failed without a checked witness) Yosys/Slang global-event SEC
- `t2.1.review.43ed580578a88926b657d92d`:起始檔未被判 FAIL(rc=2):HARNESS rtlbenchls official_status=hold (ValueError: Submission changed the reviewed source state/initialization domain) Yosys/Slang global-event SEC
- `t2.1.review.48d850e7dc42e42a5a05c522`:起始檔未被判 FAIL(rc=2):HARNESS rtlbenchls official_status=hold (ValueError: Sequential source lowering did not complete: revised) Yosys/Slang defined-output combinational proof
- `t2.1.review.526ef3e92236df26963f33e1`:起始檔未被判 FAIL(rc=2):HARNESS rtlbenchls official_status=hold (ValueError: Sequential source lowering did not complete: revised) Yosys/Slang complete-event transition SEC
- `t2.1.review.596b83c9f4d60f19eca6a327`:起始檔未被判 FAIL(rc=2):HARNESS rtlbenchls official_status=hold (ValueError: Sequential source lowering did not complete: revised) Yosys/Slang complete-event transition SEC
- `t2.1.review.63362452af6e04096abf3030`:起始檔未被判 FAIL(rc=2):HARNESS rtlbenchls official_status=hold (ValueError: Sequential source lowering did not complete: revised) Yosys/Slang complete-event transition SEC
- `t2.1.review.67c09ea0b59c14bf038c597e`:起始檔未被判 FAIL(rc=2):HARNESS rtlbenchls official_status=hold (ValueError: Sequential source lowering did not complete: revised) Yosys/Slang complete-event transition SEC
- `t2.1.review.67c7aa1ce53cfa449210ad9a`:起始檔未被判 FAIL(rc=2):HARNESS rtlbenchls official_status=hold (ValueError: Sequential source lowering did not complete: revised) Yosys/Slang defined-output combinational proof
- `t2.1.review.6a67825f0a18ee2c9ff531c0`:起始檔未被判 FAIL(rc=2):HARNESS rtlbenchls official_status=hold (ValueError: Submission changed the reviewed source state/initialization domain) Yosys/Slang global-event SEC
- `t2.1.review.7c837ec7fb25d7acde898609`:起始檔未被判 FAIL(rc=2):HARNESS rtlbenchls official_status=hold (ValueError: Sequential source lowering did not complete: revised) Yosys/Slang defined-output combinational proof
- `t2.1.review.8237f783f6b86902a1b590c0`:起始檔未被判 FAIL(rc=2):HARNESS rtlbenchls official_status=hold (ValueError: Submission changed the reviewed source state/initialization domain) Yosys/Slang global-event SEC
- `t2.1.review.88e47d2c80c9edf26cfd37c8`:起始檔未被判 FAIL(rc=2):HARNESS rtlbenchls official_status=hold (ValueError: Sequential source lowering did not complete: revised) Yosys/Slang defined-output combinational proof
- `t2.1.review.9149d632b0a8935fb56d3fe0`:起始檔未被判 FAIL(rc=2):HARNESS rtlbenchls official_status=hold (ValueError: Sequential source lowering did not complete: revised) Yosys/Slang defined-output combinational proof
- `t2.1.review.993382722a714a0a65cffc58`:起始檔未被判 FAIL(rc=2):HARNESS rtlbenchls official_status=hold (ValueError: revised outputs are undefined or their full domain is unproven) Yosys/Slang combinational SAT
- `t2.1.review.997fc7d1c2e0d35640123d1f`:起始檔未被判 FAIL(rc=2):HARNESS rtlbenchls official_status=hold (ValueError: Submission changed the reviewed source state/initialization domain) Yosys/Slang complete-event transition SEC
- `t2.1.review.a2c986df529a665f3b09b7ea`:起始檔未被判 FAIL(rc=2):HARNESS rtlbenchls official_status=hold (ValueError: revised outputs are undefined or their full domain is unproven) Yosys/Slang combinational SAT
- `t2.1.review.a2d440f7677a1cbea522134a`:官方負控未被判 FAIL(rc=2):HARNESS rtlbenchls official_status=hold (ValueError: ValueError: Reachable-output search failed without a checked witness) Yosys/Slang global-event SEC
- `t2.1.review.a5b0805d6943a5982d85bbbe`:起始檔未被判 FAIL(rc=2):HARNESS rtlbenchls official_status=hold (ValueError: Submission changed the reviewed source state/initialization domain) Yosys/Slang global-event SEC
- `t2.1.review.a8667ed3b30c2d5fb7b3f7f1`:起始檔未被判 FAIL(rc=2):HARNESS rtlbenchls official_status=hold (ValueError: Submission changed the reviewed source state/initialization domain) Yosys/Slang global-event SEC
- `t2.1.review.adf216c74aea4388c1313c42`:起始檔未被判 FAIL(rc=2):HARNESS rtlbenchls official_status=hold (ValueError: Submission changed the reviewed source state/initialization domain) Yosys/Slang complete-event transition SEC
- `t2.1.review.b8f386261902c97ad2003779`:官方負控未被判 FAIL(rc=2):HARNESS rtlbenchls official_status=hold (ValueError: ValueError: Reachable-output search failed without a checked witness) Yosys/Slang global-event SEC
- `t2.1.review.ba315c87a6be780cac8980df`:起始檔未被判 FAIL(rc=2):HARNESS rtlbenchls official_status=hold (ValueError: revised outputs are undefined or their full domain is unproven) Yosys/Slang combinational SAT
- `t2.1.review.be1d170815dc5a7b87def7eb`:官方負控未被判 FAIL(rc=2):HARNESS rtlbenchls official_status=hold (ValueError: ValueError: Reachable-output search failed without a checked witness) Yosys/Slang global-event SEC
- `t2.1.review.c00c0568ebcdb1fb93f8e20f`:起始檔未被判 FAIL(rc=2):HARNESS rtlbenchls official_status=hold (ValueError: Sequential source lowering did not complete: revised) Yosys/Slang defined-output combinational proof
- `t2.1.review.c0f6cc3478c5c0ab3ff3609e`:起始檔未被判 FAIL(rc=2):HARNESS rtlbenchls official_status=hold (ValueError: Sequential source lowering did not complete: revised) Yosys/Slang complete-event transition SEC
- `t2.1.review.c1c40791a85d8451d649cba7`:官方負控未被判 FAIL(rc=2):HARNESS rtlbenchls official_status=hold (ValueError: ValueError: Reachable-output search failed without a checked witness) Yosys/Slang global-event SEC
- `t2.1.review.c7d29b96e35180dcc401f66b`:官方負控未被判 FAIL(rc=2):HARNESS rtlbenchls official_status=hold (ValueError: ValueError: Reachable-output search failed without a checked witness) Yosys/Slang global-event SEC
- `t2.1.review.cb34c1ebbb1cfb4288b92f5f`:起始檔未被判 FAIL(rc=2):HARNESS rtlbenchls official_status=hold (ValueError: Sequential source lowering did not complete: revised) Yosys/Slang complete-event transition SEC
- `t2.1.review.cebedc014a61d742f1e2c676`:起始檔未被判 FAIL(rc=2):HARNESS rtlbenchls official_status=hold (ValueError: Sequential source lowering did not complete: revised) Yosys/Slang defined-output combinational proof
- `t2.1.review.d779827432ecc4e265f0ed16`:起始檔未被判 FAIL(rc=2):HARNESS rtlbenchls official_status=hold (ValueError: revised outputs are undefined or their full domain is unproven) Yosys/Slang combinational SAT
- `t2.1.review.d8364c6024126f42c25d1404`:起始檔未被判 FAIL(rc=2):HARNESS rtlbenchls official_status=hold (ValueError: Complete transition theorem or reachable output counterexample remains unproven) Yosys/Slang global-event SEC
- `t2.1.review.e07788bb2ea954bfebd7d87f`:起始檔未被判 FAIL(rc=2):HARNESS rtlbenchls official_status=hold (ValueError: Sequential source lowering did not complete: revised) Yosys/Slang complete-event transition SEC
- `t2.1.review.e0a1f5bb6d610d293ddcd043`:起始檔未被判 FAIL(rc=2):HARNESS rtlbenchls official_status=hold (ValueError: Submission changed the reviewed source state/initialization domain) Yosys/Slang global-event SEC
- `t2.1.review.e23d826bb3682dfc3066cdfd`:起始檔未被判 FAIL(rc=2):HARNESS rtlbenchls official_status=hold (ValueError: Sequential source lowering did not complete: revised) Yosys/Slang defined-output combinational proof
- `t2.1.review.e4c60284e0b3539a6ffbfdc4`:官方負控未被判 FAIL(rc=2):HARNESS rtlbenchls official_status=hold (ValueError: ValueError: Reachable-output search failed without a checked witness) Yosys/Slang global-event SEC
- `t2.1.review.e551b5637416eca1f074ed6d`:起始檔未被判 FAIL(rc=2):HARNESS rtlbenchls official_status=hold (ValueError: Submission changed the reviewed source state/initialization domain) Yosys/Slang global-event SEC
- `t2.1.review.e5f6bf26124d181c7dee7667`:起始檔未被判 FAIL(rc=2):HARNESS rtlbenchls official_status=hold (ValueError: Submission changed the reviewed source state/initialization domain) Yosys/Slang complete-event transition SEC
- `t2.1.review.ec3c848522b6654c436a6b4b`:起始檔未被判 FAIL(rc=2):HARNESS rtlbenchls official_status=hold (ValueError: Sequential source lowering did not complete: revised) Yosys/Slang complete-event transition SEC
- `t2.1.review.fcff972642470e51b656b72f`:起始檔未被判 FAIL(rc=2):HARNESS rtlbenchls official_status=hold (ValueError: revised outputs are undefined or their full domain is unproven) Yosys/Slang defined-output combinational proof
- `t2.1.review.fdab13a3816d5294b07921c1`:起始檔未被判 FAIL(rc=2):HARNESS rtlbenchls official_status=hold (ValueError: Submission changed the reviewed source state/initialization domain) Yosys/Slang complete-event transition SEC
- `t2.1.uart_rx.block_52adb7598f88423b`:起始檔未被判 FAIL(rc=2):HARNESS rtlbenchls official_status=hold (ValueError: Submission changed the reviewed source state/initialization domain) Yosys/Slang global-event SEC
- `t3.1.review.0272b38a9b602a7291040681`:官方負控未被判 FAIL(rc=2):HARNESS rtlbenchls official_status=hold (ValueError: ValueError: Reachable-output search failed without a checked witness) Yosys/Slang global-event SEC
- `t3.1.review.048a8d41b40a4f8cc95fe646`:官方負控未被判 FAIL(rc=2):HARNESS rtlbenchls official_status=hold (ValueError: ValueError: Reachable-output search failed without a checked witness) Yosys/Slang global-event SEC
- `t3.1.review.049b119d412bfcc2992e12e2`:官方負控未被判 FAIL(rc=2):HARNESS rtlbenchls official_status=hold (ValueError: ValueError: Reachable-output search failed without a checked witness) Yosys/Slang global-event SEC
- `t3.1.review.04a153d68ecac50adaf54a20`:官方負控未被判 FAIL(rc=2):HARNESS rtlbenchls official_status=hold (ValueError: ValueError: Reachable-output search failed without a checked witness) Yosys/Slang global-event SEC
- `t3.1.review.072f55f16e2f442d0ec5bb34`:官方負控未被判 FAIL(rc=2):HARNESS rtlbenchls official_status=hold (ValueError: ValueError: Reachable-output search failed without a checked witness) Yosys/Slang global-event SEC
- `t3.1.review.0902ee44632ddb36d9e3c467`:官方負控未被判 FAIL(rc=2):HARNESS rtlbenchls official_status=hold (ValueError: ValueError: Reachable-output search failed without a checked witness) Yosys/Slang global-event SEC
- `t3.1.review.0bbe7cdd60f9b7f6904fc1aa`:官方負控未被判 FAIL(rc=2):HARNESS rtlbenchls official_status=hold (ValueError: ValueError: Reachable-output search failed without a checked witness) Yosys/Slang global-event SEC
- `t3.1.review.0d36b08ba9e88b46e1470a4b`:官方負控未被判 FAIL(rc=2):HARNESS rtlbenchls official_status=hold (ValueError: ValueError: Reachable-output search failed without a checked witness) Yosys/Slang global-event SEC
- `t3.1.review.0dd41197eed4863484adb163`:官方負控未被判 FAIL(rc=2):HARNESS rtlbenchls official_status=hold (ValueError: ValueError: Reachable-output search failed without a checked witness) Yosys/Slang global-event SEC
- `t3.1.review.0ef3e5e9f1e7b5adcf16789a`:官方負控未被判 FAIL(rc=2):HARNESS rtlbenchls official_status=hold (ValueError: ValueError: Reachable-output search failed without a checked witness) Yosys/Slang global-event SEC
- `t3.1.review.1b071509c1bac6f64375f291`:官方負控未被判 FAIL(rc=2):HARNESS rtlbenchls official_status=hold (ValueError: Complete transition theorem or reachable output counterexample remains unproven) Yosys/Slang global-event SEC
- `t3.1.review.20935238b8220401e5156531`:官方負控未被判 FAIL(rc=2):HARNESS rtlbenchls official_status=hold (ValueError: Complete transition theorem or reachable output counterexample remains unproven) Yosys/Slang global-event SEC
- `t3.1.review.279ad1d5e5232adaf9cc9963`:官方負控未被判 FAIL(rc=2):HARNESS rtlbenchls official_status=hold (ValueError: Complete transition theorem or reachable output counterexample remains unproven) Yosys/Slang global-event SEC
- `t3.1.review.335aa2121e1e7a9bd026a15b`:官方負控未被判 FAIL(rc=2):HARNESS rtlbenchls official_status=hold (ValueError: ValueError: Reachable-output search failed without a checked witness) Yosys/Slang global-event SEC
- `t3.1.review.35408a4836ff0a7e6802c54a`:官方負控未被判 FAIL(rc=2):HARNESS rtlbenchls official_status=hold (ValueError: ValueError: Reachable-output search failed without a checked witness) Yosys/Slang global-event SEC
- `t3.1.review.3595728d741b3cba97f5dd5f`:官方負控未被判 FAIL(rc=2):HARNESS rtlbenchls official_status=hold (ValueError: ValueError: Reachable-output search failed without a checked witness) Yosys/Slang global-event SEC
- `t3.1.review.39550014fa8ef220401198be`:官方負控未被判 FAIL(rc=2):HARNESS rtlbenchls official_status=hold (ValueError: Complete transition theorem or reachable output counterexample remains unproven) Yosys/Slang global-event SEC
- `t3.1.review.3f94dea9fd20d6b5d94c965e`:官方負控未被判 FAIL(rc=2):HARNESS rtlbenchls official_status=hold (ValueError: Complete transition theorem or reachable output counterexample remains unproven) Yosys/Slang global-event SEC
- `t3.1.review.5b3b1825a2e02b7c5e87a918`:官方負控未被判 FAIL(rc=2):HARNESS rtlbenchls official_status=hold (ValueError: Complete transition theorem or reachable output counterexample remains unproven) Yosys/Slang complete-event transition SEC
- `t3.1.review.5cb7a176ff3fc3e4ed4049a2`:官方負控未被判 FAIL(rc=2):HARNESS rtlbenchls official_status=hold (ValueError: ValueError: Reachable-output search failed without a checked witness) Yosys/Slang complete-event transition SEC
- `t3.1.review.7488ed09537491f014a6fab8`:官方負控未被判 FAIL(rc=2):HARNESS rtlbenchls official_status=hold (ValueError: ValueError: Reachable-output search failed without a checked witness) Yosys/Slang global-event SEC
- `t3.1.review.752b4e624241cdf7ee966831`:官方負控未被判 FAIL(rc=2):HARNESS rtlbenchls official_status=hold (ValueError: Complete transition theorem or reachable output counterexample remains unproven) Yosys/Slang global-event SEC
- `t3.1.review.789dd8b0401f8c3ea039a338`:官方負控未被判 FAIL(rc=2):HARNESS rtlbenchls official_status=hold (ValueError: ValueError: Reachable-output search failed without a checked witness) Yosys/Slang complete-event transition SEC
- `t3.1.review.7cb2334ccbd69d957567c576`:官方負控未被判 FAIL(rc=2):HARNESS rtlbenchls official_status=hold (ValueError: Complete transition theorem or reachable output counterexample remains unproven) Yosys/Slang global-event SEC
- `t3.1.review.9f2640f53d936517028de6e1`:官方負控未被判 FAIL(rc=2):HARNESS rtlbenchls official_status=hold (ValueError: ValueError: Reachable-output search failed without a checked witness) Yosys/Slang complete-event transition SEC
- `t3.1.review.ae93a077854492d3a1f5ef22`:官方負控未被判 FAIL(rc=2):HARNESS rtlbenchls official_status=hold (ValueError: Complete transition theorem or reachable output counterexample remains unproven) Yosys/Slang complete-event transition SEC
- `t3.1.review.e0c7bb33c66d8ea4df72cf90`:官方負控未被判 FAIL(rc=2):HARNESS rtlbenchls official_status=hold (ValueError: Complete transition theorem or reachable output counterexample remains unproven) Yosys/Slang complete-event transition SEC
- `t3.1.review.ecc98a9fa0ce5e008e114f8e`:官方負控未被判 FAIL(rc=2):HARNESS rtlbenchls official_status=hold (ValueError: Complete transition theorem or reachable output counterexample remains unproven) Yosys/Slang complete-event transition SEC
- `t3.1.review.ee18624fe4203b81ee8444d5`:官方負控未被判 FAIL(rc=2):HARNESS rtlbenchls official_status=hold (ValueError: Complete transition theorem or reachable output counterexample remains unproven) Yosys/Slang complete-event transition SEC
- `t3.1.review.f0089fa73b7c5b198eba0b89`:官方負控未被判 FAIL(rc=2):HARNESS rtlbenchls official_status=hold (ValueError: ValueError: Reachable-output search failed without a checked witness) Yosys/Slang complete-event transition SEC
- `t3.1.review.f5a5ef25334f0fc80e5b2c3d`:官方負控未被判 FAIL(rc=2):HARNESS rtlbenchls official_status=hold (ValueError: Complete transition theorem or reachable output counterexample remains unproven) Yosys/Slang complete-event transition SEC
