# NOTICE — lite-100(FloorSet-Lite validation config_100,100 blocks)

- 來源:IntelLabs/FloorSet,commit 62734a5c14fc50c963dfb994a02e6d4a67695aa1
  (快取 `vendor/src/floorset-fixture/`,PIN.txt 有 URL/抓取日/挑選與排除規則)。
- 授權:**代碼 Apache-2.0**(上游 repo 根 LICENSE);**資料集 CC BY 4.0**
  (資料集本體在 Hugging Face `IntelLabs/FloorSet`;本題 case.json 的問題實例與
  private/ref.json 的參考擺放屬資料集內容 — 商用部署面請依 CC BY 4.0 評估,
  授權歸屬與使用限制見上游說明)。資料為 Intel 合成生成(synthetic),無第三方元素。
- 任務形態:ICCAD 2026 FloorSet Challenge(上游 `iccad2026contest/`,PDF v10)—
  給定模組面積 / 連接 / pin / 約束,agent 產出擺放(矩形 [x,y,w,h]),
  官方 `evaluate_solution()` 以程式判定;本 pack = 同語義的開源重實作
  (`tools/agentbench/floorset_geom.py`,上游 evaluate/cost/utils 對照)。
- 評分與上游差異(已記差異):
  1. runtime 不計 — 官方 contest cost 含 runtime factor(指標層比較不同機器
     不可重現);本 pack 的閘 = 決定性純函數。
  2. 分組連通以矩形算術重實作 shapely `unary_union`:面積交集或共用正長度
     邊段 = 連通;僅角落相觸 = 不連通(GEOS 對 point-touch 回 MultiPolygon;
     本資料 11 案例的參考解無角落相觸分組案例,語義差異無實測對照)。
  3. baseline 採上游 `_extract_baseline` 偏好邏輯(metrics 儲存值優先於重算)。
- 判準(三條全過 = PASS;`tools/agentbench/floorset_verifier.py` 檔頭註解):
  1. is_feasible(上游 4 條 hard constraints:零重疊 / 軟塊面積 1% 內 /
     fixed-shape 與 preplaced 尺寸位置精確);
  2. hpwl_total ≤ 1.25 x hpwl_baseline 且 bbox_area ≤ 1.25 x area_baseline;
  3. violations_relative ≤ 參考解自身(0.0545;soft = boundary/grouping/MIB)。
- 預算 300 秒 = 正控最大 wall 的 >100x 餘裕(純 python 幾何,單題 < 1 秒;
  標定證據見收錄 report)。agent 的解通常來自搜尋迴圈,不在此閘內跑。
