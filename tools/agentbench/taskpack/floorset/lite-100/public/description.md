# FloorSet-Lite floorplanning — config_100(100 blocks)

## 任務

給定一個合成 VLSI floorplanning 實例(ICCAD 2026 FloorSet Challenge 語義):

- `area_target[i]`:每個 block 的目標面積
- `constraints[i]` = [fixed, preplaced, mib_id, cluster_id, boundary_code]:
  - `fixed=1`:該 block 必須使用 target_positions 給定的精確 (w, h)
  - `preplaced=1`:必須使用精確 (x, y, w, h)
  - `mib_id`:同組 block 的 (w,h) 必須一致(multi-instantiation)
  - `cluster_id`:同組 block 應互相貼合(連通分量數 − 1 記違規)
  - `boundary_code`:bitmask(1=left 2=right 4=top 8=bottom;角 = 和),
    該 block 須貼到解自身 bounding box 的對應邊
- `b2b` / `p2b`:block-to-block 與 pin-to-block 加權連接
- `pins`:pin 座標
- `target_positions`:fixed/preplaced 的規格值(自由 block 為 -1)

## 交付

寫 `solution/floorplan.json`:

```json
{"positions": [[x, y, w, h], ...]}   // 恰好 100 個 block;浮點座標允許
```

## 判準(機判;上游 contest 語義)

- 硬約束(違反 = infeasible):block 兩兩無重疊(貼邊可);軟塊 w*h 與
  目標面積差 ≤ 1%;fixed/preplaced 尺寸(與位置)精確。
- 品質:總 HPWL(b2b+p2b)≤ 1.25 x 官方 baseline;bounding box 面積
  ≤ 1.25 x 官方 baseline。
- 軟約束:boundary / grouping / MIB 違規率 ≤ 官方參考解自身的違規率。

評分全程離線、純程式判定(引擎對照上游 `iccad2026_evaluate.py`)。
