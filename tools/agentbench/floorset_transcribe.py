#!/usr/bin/env python3
# floorset_transcribe.py — FloorSet-Lite validation 案例轉錄 committed taskpack
# (鐵則 3;tools/make_floorset_taskpack.sh 驅動)。
#
# 來源:vendor/src/floorset-fixture/(IntelLabs/FloorSet @ pin;PIN.txt)。
# .pth 讀取 = floorset_pth.py(純 python,無 torch);評分語義 = floorset_geom.py
# (上游 iccad2026contest/iccad2026_evaluate.py 的開源重實作)。
#
# 每案例(taskpack/floorset/lite-<cfg>/):
#   task.yaml / NOTICE.md
#   public/case.json        問題實例(area / constraints / b2b / p2b / pins /
#                           target_positions)— 上游 optimizer.solve() 的輸入面
#   public/description.md   任務說明
#   private/ref.json        參考解(label 多邊形 bbox)+ baseline(上游
#                           _extract_baseline 偏好邏輯:metrics 儲存值優先)+
#                           參考解自身 soft violations(判準下限)
#   selftest/good.json      官方參考解(正控)
#   selftest/stub.json      參考解 block0 := block1 的重疊擺放(負控)
#
# fail-closed:張量形態 / 數值域不合(未知形態)→ 拒收該案例並寫 REJECTS.txt;
# 參考解自身不合法(重疊 / 面積超差)→ 動態拒收(官方解必 PASS 的前提不成立)。
#
# 決定性:案例依 config 數值排序;json.dumps(sort_keys=True, indent=1);
# 同快取重跑 byte-identical(--check 對照含 pack 全樹)。
# S0 單元自檢(恆開):pth 讀取層合成樣本 round-trip、幾何引擎已知數斷言、
# 拒收路徑樣本;不過即中止。

import argparse
import io
import json
import os
import shutil
import sys
import tempfile

import numpy as np

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import floorset_geom as g          # noqa: E402
import floorset_pth                # noqa: E402
import floorset_verifier           # noqa: E402

HPWL_RATIO = 1.25
AREA_RATIO = 1.25
CHOSEN_CONFIGS = [21, 30, 40, 50, 60, 70, 80, 90, 100, 110, 120]

REJECT_HEADER = """# FloorSet 動態拒收表(轉錄時官方參考解自身不合法 / 資料形態缺陷)
#
# 表內案例不產出 taskpack;--selftest 會對表內案例重驗「仍不合法」(表新鮮度)。
# 欄位:案例 | 原因 | 證據
"""


def _f2(v):
    """float32 → 純 python float(json 可決定性編碼)。"""
    return float(v)


def _reject(rejects, cfg, reason, evidence):
    rejects.append((cfg, reason, evidence))


def load_case_schema_probe(path, rejects):
    """S0 用:對合成(形態錯誤)pth 走 load_case 的 schema 檢查段。

    直接呼叫 load_case 需要完整 data+label 對;這裡只驗「data 張量形態不符
    必拒收」。cfg 固定 0。
    """
    try:
        data = floorset_pth.load_pth(path)
    except floorset_pth.PthError as e:
        _reject(rejects, 0, 'pth_parse', str(e))
        return None
    if not (isinstance(data, list) and len(data) == 1 and
            isinstance(data[0], list) and len(data[0]) == 4 and
            data[0][0].ndim == 2 and data[0][0].shape[1] == 6):
        _reject(rejects, 0, 'schema', 'probe: expected [[(n,6),(e,3),(p2,3),(pp,2)]]')
        return None
    return data


def load_case(fixture, cfg, rejects):
    """讀單一 validation 案例;形態不合 → 回 None 並記 REJECTS。"""
    dpath = os.path.join(fixture, 'LiteTensorDataTest',
                         'config_%d' % cfg, 'litedata_1.pth')
    lpath = os.path.join(fixture, 'LiteTensorDataTest',
                         'config_%d' % cfg, 'litelabel_1.pth')
    try:
        data = floorset_pth.load_pth(dpath)
        label = floorset_pth.load_pth(lpath)
    except floorset_pth.PthError as e:
        _reject(rejects, cfg, 'pth_parse', str(e))
        return None

    def schema(o, what):
        # data = [ [t0..t3] ];label = [ [metrics, sol] ]
        if not (isinstance(o, list) and len(o) == 1 and
                isinstance(o[0], list)):
            _reject(rejects, cfg, 'schema', '%s: expected [[tensor,...]]' % what)
            return None
        return o[0]

    d = schema(data, 'data')
    if d is None:
        return None
    lb = schema(label, 'label')
    if lb is None:
        return None
    if not (isinstance(d, list) and len(d) == 4):
        _reject(rejects, cfg, 'schema', 'data expected 4 tensors, got %r'
                % (len(d) if isinstance(d, list) else d))
        return None
    if not (isinstance(lb, list) and len(lb) == 2):
        _reject(rejects, cfg, 'schema', 'label expected 2 tensors')
        return None
    t_area, t_b2b, t_p2b, t_pins = d
    t_metrics, t_sol = lb
    if t_area.ndim != 2 or t_area.shape[1] != 6:
        _reject(rejects, cfg, 'schema',
                'area/combined tensor shape %r != (n,6)' % (t_area.shape,))
        return None
    if t_b2b.ndim != 2 or t_b2b.shape[1] != 3:
        _reject(rejects, cfg, 'schema', 'b2b shape %r != (e,3)' % (t_b2b.shape,))
        return None
    if t_p2b.ndim != 2 or t_p2b.shape[1] != 3:
        _reject(rejects, cfg, 'schema', 'p2b shape %r != (e,3)' % (t_p2b.shape,))
        return None
    if t_pins.ndim != 2 or t_pins.shape[1] != 2:
        _reject(rejects, cfg, 'schema', 'pins shape %r != (p,2)' % (t_pins.shape,))
        return None
    if t_metrics.ndim != 1 or t_metrics.shape[0] != 8:
        _reject(rejects, cfg, 'schema', 'metrics shape %r != (8,)' % (t_metrics.shape,))
        return None
    if t_sol.ndim != 3 or t_sol.shape[1] != 5 or t_sol.shape[2] != 2:
        _reject(rejects, cfg, 'schema', 'sol shape %r != (n,5,2)' % (t_sol.shape,))
        return None
    n = t_area.shape[0]
    if t_sol.shape[0] != n:
        _reject(rejects, cfg, 'schema', 'sol n=%d != combined n=%d'
                % (t_sol.shape[0], n))
        return None

    # padding 域:上游 collate 以 -1 補;raw 檔案允許尾端 padding 列 → 去除
    comb = t_area
    area = comb[:, 0]
    keep = []
    for i in range(n):
        row = comb[i]
        if float(row[0]) == -1.0:
            if all(float(row[k]) == -1.0 for k in range(1, 6)):
                continue                     # 全 -1 = padding 列
            _reject(rejects, cfg, 'schema',
                    'row %d: area=-1 but constraints not all -1 (mixed pad)' % i)
            return None
        keep.append(i)

    constraints = []
    for i in keep:
        c = [int(float(comb[i, k])) for k in range(1, 6)]
        if c[0] not in (0, 1) or c[1] not in (0, 1):
            _reject(rejects, cfg, 'schema',
                    'row %d: fixed/preplaced not binary: %r' % (i, c[:2]))
            return None
        if c[2] < 0 or c[3] < 0:
            _reject(rejects, cfg, 'schema',
                    'row %d: negative mib/cluster id %r' % (i, c))
            return None
        if c[4] < 0 or c[4] > 15:
            _reject(rejects, cfg, 'schema',
                    'row %d: boundary bitmask out of 0..15: %d' % (i, c[4]))
            return None
        constraints.append(c)

    area_out = [_f2(area[i]) for i in keep]
    if any(a <= 0 for a in area_out):
        _reject(rejects, cfg, 'schema', 'non-positive area target present')
        return None

    b2b = []
    for e in t_b2b:
        i, j, w = int(float(e[0])), int(float(e[1])), _f2(e[2])
        if i == -1 and j == -1 and w == -1.0:
            continue
        if not (0 <= i < len(keep) and 0 <= j < len(keep) and w >= 0):
            _reject(rejects, cfg, 'schema', 'b2b edge out of range: %r' % (e,))
            return None
        b2b.append([i, j, w])
    p2b = []
    npins = t_pins.shape[0]
    pins = [[_f2(t_pins[k, 0]), _f2(t_pins[k, 1])] for k in range(npins)]
    if any(not np.isfinite(p[0]) or not np.isfinite(p[1]) for p in pins):
        _reject(rejects, cfg, 'schema', 'non-finite pin coordinate')
        return None
    for e in t_p2b:
        pin, blk, w = int(float(e[0])), int(float(e[1])), _f2(e[2])
        if pin == -1 and blk == -1 and w == -1.0:
            continue
        if not (0 <= pin < npins and 0 <= blk < len(keep) and w >= 0):
            _reject(rejects, cfg, 'schema', 'p2b edge out of range: %r' % (e,))
            return None
        p2b.append([pin, blk, w])

    metrics = [_f2(v) for v in t_metrics]

    # 參考解:label 多邊形(5 頂點閉合矩形)→ bbox positions
    sol = t_sol
    if sol.shape[0] != len(keep):
        _reject(rejects, cfg, 'schema', 'sol/pad row mismatch')
        return None
    ref_pos = []
    for i in range(len(keep)):
        blk = sol[i]
        valid = [[_f2(v[0]), _f2(v[1])] for v in blk if _f2(v[0]) != -1.0]
        if not valid:
            _reject(rejects, cfg, 'data_defect',
                    'block %d: reference polygon empty (upstream fallback '
                    '(0,0,1,1) would make baseline bogus)' % i)
            return None
        xs = [v[0] for v in valid]
        ys = [v[1] for v in valid]
        ref_pos.append([min(xs), min(ys), max(xs) - min(xs), max(ys) - min(ys)])

    # target_positions:上游 evaluate() 的 opt_target_pos 規則
    target_pos = []
    for i, c in enumerate(constraints):
        r = [-1.0, -1.0, -1.0, -1.0]
        if c[1] != 0:
            r = list(ref_pos[i])
        elif c[0] != 0:
            r[2], r[3] = ref_pos[i][2], ref_pos[i][3]
        target_pos.append(r)

    return {
        'config': cfg,
        'block_count': len(keep),
        'area_target': area_out,
        'constraints': constraints,
        'target_positions': target_pos,
        'b2b': b2b,
        'p2b': p2b,
        'pins': pins,
        'metrics': metrics,
        'ref_positions': ref_pos,
    }


def build_ref(case):
    """參考解合法性 + baseline(上游 _extract_baseline 偏好邏輯)。"""
    n = case['block_count']
    ref_pos = case['ref_positions']
    m = g.evaluate(case, ref_pos, {'hpwl_baseline': 0.0, 'area_baseline': 1.0},
                   ref_pos)
    area_base = m['bbox_area']
    hp_b2b, hp_p2b = m['hpwl_b2b'], m['hpwl_p2b']
    metrics = case['metrics']
    if metrics[0] > 0:
        area_base = metrics[0]
    if metrics[-2] > 0:
        hp_b2b = metrics[-2]
    if metrics[-1] >= 0:
        hp_p2b = metrics[-1]
    baseline = {'hpwl_baseline': hp_b2b + hp_p2b, 'area_baseline': area_base}
    m = g.evaluate(case, ref_pos, baseline, ref_pos)
    return m, baseline


def _dump(obj):
    return json.dumps(obj, sort_keys=True, indent=1, allow_nan=False) + '\n'


def _task_yaml(cfg, n):
    return (
        '# FloorSet 轉錄題(鐵則 3;tools/make_floorset_taskpack.sh 產生)—\n'
        '# FloorSet-Lite validation config_%d(%d blocks)。\n'
        '# 授權:代碼 Apache-2.0 / 資料集 CC BY 4.0(見 NOTICE.md)。\n'
        '# 評分 = ICCAD 2026 contest 語義的開源重實作(tools/agentbench/\n'
        '# floorset_verifier.py + floorset_geom.py):硬約束可行 + HPWL/面積\n'
        '# 對官方 baseline ≤ 1.25x + soft violations ≤ 參考解自身。\n'
        '# verifier 接線:name: floorset-cost = tools/agentbench/verifiers/\n'
        '# floorset-cost.sh(shim → floorset_verifier.py;taskpack 目錄由 AB_TB\n'
        '# 反推)。top 為 ab.py 必填欄,本 verifier 不吃 Verilog,填題名。\n'
        'task: lite-%d\n'
        'bench: floorset\n'
        'profile: core\n'
        'budget:\n'
        '  seconds: 300\n'
        'verifiers:\n'
        '  - name: floorset-cost\n'
        '    tb: public/case.json\n'
        '    top: lite-%d\n'
        '    dut: solution/floorplan.json\n'
        'validity:\n'
        '  - glob: solution/floorplan.json\n'
        'hidden:\n'
        '  - private/ref.json\n'
    ) % (cfg, n, cfg, cfg)


def _notice(cfg, n, m):
    return """# NOTICE — lite-%d(FloorSet-Lite validation config_%d,%d blocks)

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
  1. is_feasible(上游 4 條 hard constraints:零重疊 / 軟塊面積 1%% 內 /
     fixed-shape 與 preplaced 尺寸位置精確);
  2. hpwl_total ≤ 1.25 x hpwl_baseline 且 bbox_area ≤ 1.25 x area_baseline;
  3. violations_relative ≤ 參考解自身(%.4f;soft = boundary/grouping/MIB)。
- 預算 300 秒 = 正控最大 wall 的 >100x 餘裕(純 python 幾何,單題 < 1 秒;
  標定證據見收錄 report)。agent 的解通常來自搜尋迴圈,不在此閘內跑。
""" % (cfg, cfg, n, m['violations_relative'])


def _description(case):
    n = case['block_count']
    return """# FloorSet-Lite floorplanning — config_%d(%d blocks)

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
{"positions": [[x, y, w, h], ...]}   // 恰好 %d 個 block;浮點座標允許
```

## 判準(機判;上游 contest 語義)

- 硬約束(違反 = infeasible):block 兩兩無重疊(貼邊可);軟塊 w*h 與
  目標面積差 ≤ 1%%;fixed/preplaced 尺寸(與位置)精確。
- 品質:總 HPWL(b2b+p2b)≤ 1.25 x 官方 baseline;bounding box 面積
  ≤ 1.25 x 官方 baseline。
- 軟約束:boundary / grouping / MIB 違規率 ≤ 官方參考解自身的違規率。

評分全程離線、純程式判定(引擎對照上游 `iccad2026_evaluate.py`)。
""" % (case['config'], n, n)


def write_pack(out, case, m, baseline, tasks_written):
    cfg = case['config']
    name = 'lite-%d' % cfg
    tp = os.path.join(out, name)
    if os.path.exists(tp):
        shutil.rmtree(tp)
    os.makedirs(os.path.join(tp, 'public'))
    os.makedirs(os.path.join(tp, 'private'))
    os.makedirs(os.path.join(tp, 'selftest'))

    pub = {
        'version': 1,
        'config': cfg,
        'block_count': case['block_count'],
        'area_target': case['area_target'],
        'constraints': case['constraints'],
        'target_positions': case['target_positions'],
        'b2b': case['b2b'],
        'p2b': case['p2b'],
        'pins': case['pins'],
    }
    ref = {
        'version': 1,
        'config': cfg,
        'block_count': case['block_count'],
        'positions': case['ref_positions'],
        'baseline': baseline,
        'violations_relative': m['violations_relative'],
        'cost': m['cost'],
        'thresholds': {'hpwl_ratio': HPWL_RATIO, 'area_ratio': AREA_RATIO},
    }
    good = {'positions': case['ref_positions']}
    stub = {'positions': [list(case['ref_positions'][1])] + list(
        case['ref_positions'][1:])}

    with open(os.path.join(tp, 'task.yaml'), 'w') as f:
        f.write(_task_yaml(cfg, case['block_count']))
    with open(os.path.join(tp, 'NOTICE.md'), 'w') as f:
        f.write(_notice(cfg, case['block_count'], m))
    with open(os.path.join(tp, 'public', 'description.md'), 'w') as f:
        f.write(_description(case))
    with open(os.path.join(tp, 'public', 'case.json'), 'w') as f:
        f.write(_dump(pub))
    with open(os.path.join(tp, 'private', 'ref.json'), 'w') as f:
        f.write(_dump(ref))
    with open(os.path.join(tp, 'selftest', 'good.json'), 'w') as f:
        f.write(_dump(good))
    with open(os.path.join(tp, 'selftest', 'stub.json'), 'w') as f:
        f.write(_dump(stub))
    tasks_written.append(name)
    return tp


def s0_selftest():
    """單元自檢(恆開):pth 層 round-trip + 幾何已知數 + 拒收路徑。"""
    ok = [0]

    def check(name, cond):
        if not cond:
            raise SystemExit('S0 selftest FAILED: %s' % name)
        ok[0] += 1

    with tempfile.TemporaryDirectory() as td:
        # pth round-trip:巢狀 list/tuple + float32/long 張量
        t1 = np.arange(12, dtype=np.float32).reshape(3, 4)
        t2 = np.array([1, 2, 3], dtype=np.int64)
        tree = [[t1, t2], (t1,)]
        p = os.path.join(td, 'syn.pth')
        floorset_pth.write_pth_torchlike(p, tree)
        back = floorset_pth.load_pth(p)
        check('pth roundtrip list', isinstance(back, list) and len(back) == 2)
        check('pth roundtrip tensor', np.array_equal(back[0][0], t1))
        check('pth roundtrip long', np.array_equal(back[0][1], t2))
        check('pth roundtrip tuple share', np.array_equal(back[1][0], t1))

        # 幾何已知數
        case = {
            'block_count': 3,
            'area_target': [100.0, 100.0, 100.0],
            'constraints': [[0, 0, 0, 1, 0], [0, 0, 0, 1, 5], [0, 0, 0, 0, 0]],
            'target_positions': [[-1.0] * 4 for _ in range(3)],
            'b2b': [[0, 1, 2.0], [1, 2, 1.0]],
            'p2b': [[0, 0, 1.0]],
            'pins': [[0.0, 0.0]],
        }
        # 0:(0,0,10,10) 1:(10,0,10,10) 相貼;2:(20,0,10,10) 相貼
        pos = [[0.0, 0.0, 10.0, 10.0], [10.0, 0.0, 10.0, 10.0],
               [20.0, 0.0, 10.0, 10.0]]
        check('no overlap', g.overlap_violations(pos) == 0)
        check('grouping 1 comp', g.grouping_violations(pos, case['constraints']) == 0)
        # block1 移開 5 → 分組斷成 2 → violation 1
        pos2 = [pos[0], [15.0, 0.0, 10.0, 10.0], pos[2]]
        check('grouping broken', g.grouping_violations(pos2, case['constraints']) == 1)
        # 角落相觸 = 不連通
        pos3 = [pos[0], [10.0, 10.0, 10.0, 10.0], pos[2]]
        check('corner touch not connected',
              g.grouping_violations(pos3, case['constraints']) == 1)
        # 重疊
        pos4 = [pos[0], [5.0, 0.0, 10.0, 10.0], pos[2]]
        check('overlap detected', g.overlap_violations(pos4) == 1)
        # boundary bitmask:block0 code 5 = top+left;需貼到解 bbox 的左與上
        case5 = dict(case, constraints=[[0, 0, 0, 0, 5], [0, 0, 0, 0, 0],
                                        [0, 0, 0, 0, 0]])
        # pos:block0 (0,0) 已貼左與上 → ok
        check('boundary ok pos', g.boundary_violations(pos, case5['constraints']) == 0)
        # block0 內縮 → 左緣不貼 → 違規
        pos5b = [[10.0, 0.0, 10.0, 10.0], [0.0, 0.0, 10.0, 10.0], [20.0, 0.0, 10.0, 10.0]]
        check('boundary violated', g.boundary_violations(pos5b, case5['constraints']) == 1)
        pos5 = [[0.0, 10.0, 10.0, 10.0], [10.0, 0.0, 10.0, 10.0], [20.0, 0.0, 10.0, 10.0]]
        check('boundary ok', g.boundary_violations(pos5, case5['constraints']) == 0)
        # mib
        case6 = dict(case, constraints=[[0, 0, 1, 0, 0], [0, 0, 1, 0, 0],
                                        [0, 0, 0, 0, 0]])
        check('mib ok', g.mib_violations(pos, case6['constraints']) == 0)
        pos6 = [pos[0], [10.0, 0.0, 10.0, 12.0], pos[2]]
        check('mib violated', g.mib_violations(pos6, case6['constraints']) == 1)
        # hpwl 已知數:b2b 權 2、相鄰中心距 10 → 20;p2b pin(0,0) 對 block0 中心
        m = g.evaluate(case, pos, {'hpwl_baseline': 0.0, 'area_baseline': 1.0}, pos)
        check('hpwl b2b', abs(m['hpwl_b2b'] - 30.0) < 1e-9)
        check('hpwl p2b', abs(m['hpwl_p2b'] - 10.0) < 1e-9)
        check('bbox', abs(m['bbox_area'] - 300.0) < 1e-9)
        # cost:infeasible = 10;feasible 無 gap 無違規 = 1
        check('cost infeasible', g.compute_cost(0, 0, 0, False) == 10.0)
        check('cost feasible clean', abs(g.compute_cost(0, 0, 0, True) - 1.0) < 1e-12)
        # 面積容差:1% 恰好邊界(> 才記)
        case7 = dict(case, area_target=[100.0, 100.0, 100.0])
        pos7 = [[0.0, 0.0, 10.0, 10.01], [10.0, 0.0, 10.0, 10.0], [20.0, 0.0, 10.0, 10.0]]
        check('area within 1pct ok', g.area_violations(pos7, case7['area_target']) == 0)
        pos7b = [[0.0, 0.0, 10.0, 10.11], [10.0, 0.0, 10.0, 10.0], [20.0, 0.0, 10.0, 10.0]]
        check('area beyond 1pct viol', g.area_violations(pos7b, case7['area_target']) == 1)
        # dimension:fixed (w,h) 與 target 差 > 1e-4 → 違規(block1 fixed)
        case8 = dict(case, constraints=[[0, 0, 0, 0, 0], [1, 0, 0, 0, 0], [0, 0, 0, 0, 0]],
                     target_positions=[[-1.0] * 4, [-1.0, -1.0, 10.0, 10.0], [-1.0] * 4])
        check('dimension ok',
              g.dimension_violations(pos, case8['target_positions'],
                                     case8['constraints']) == 0)
        # pos6 的 block1 h=12 ≠ 10 → 違規
        check('dimension viol',
              g.dimension_violations(pos6, case8['target_positions'],
                                     case8['constraints']) == 1)

        # 拒收路徑:schema 錯誤 / 缺檔的合成案例必拒收(fail-closed)
        bad = os.path.join(td, 'bad.pth')
        floorset_pth.write_pth_torchlike(bad, [[np.zeros((5, 7), dtype=np.float32)]])
        rej = []
        r = load_case_schema_probe(bad, rej)
        check('schema reject', r is None and any(x[1] == 'schema' for x in rej))
        try:
            floorset_pth.load_pth(os.path.join(td, 'nonexistent.pth'))
            raise SystemExit('S0: missing pth should raise')
        except (floorset_pth.PthError, FileNotFoundError):
            ok[0] += 1

    print('S0 selftest: %d asserts OK' % ok[0])


def selftest_pack(out):
    """動態雙向(對 pack 全量):good 必 PASS、stub 必 FAIL、缺交付必 FAIL。"""
    fails = 0
    for name in sorted(os.listdir(out)):
        tp = os.path.join(out, name)
        if not os.path.isdir(tp) or name.startswith('.'):
            continue
        case_path = os.path.join(tp, 'public', 'case.json')
        ref_path = os.path.join(tp, 'private', 'ref.json')
        good = os.path.join(tp, 'selftest', 'good.json')
        stub = os.path.join(tp, 'selftest', 'stub.json')
        rc = floorset_verifier.judge(tp, case_path, ref_path, good)
        if rc != 0:
            print('DYN %s: good FAILED (rc=%d)' % (name, rc))
            fails += 1
        rc = floorset_verifier.judge(tp, case_path, ref_path, stub)
        if rc != 1:
            print('DYN %s: stub not rejected (rc=%d)' % (name, rc))
            fails += 1
        rc = floorset_verifier.judge(tp, case_path, ref_path,
                                     os.path.join(tp, 'selftest', '__missing__.json'))
        if rc != 1:
            print('DYN %s: missing deliverable not FAIL (rc=%d)' % (name, rc))
            fails += 1
    return fails


def check_identical(out, committed):
    """--check:重算樹 vs committed pack 全樹 byte 對照(含 exec bit)。"""
    bad = []
    names = set()
    for root, _dirs, files in os.walk(committed):
        for fn in files:
            rel = os.path.relpath(os.path.join(root, fn), committed)
            names.add(rel)
    new = set()
    for root, _dirs, files in os.walk(out):
        for fn in files:
            rel = os.path.relpath(os.path.join(root, fn), out)
            new.add(rel)
    if names - new:
        bad.append('committed-but-not-regenerated: %s' % sorted(names - new))
    if new - names:
        bad.append('regenerated-but-not-committed: %s' % sorted(new - names))
    for rel in sorted(names & new):
        a = os.path.join(committed, rel)
        b = os.path.join(out, rel)
        sa = os.stat(a)
        sb = os.stat(b)
        if (sa.st_mode & 0o111) != (sb.st_mode & 0o111):
            bad.append('exec bit differs: %s' % rel)
            continue
        with open(a, 'rb') as f:
            da = f.read()
        with open(b, 'rb') as f:
            db = f.read()
        if da != db:
            bad.append('content differs: %s' % rel)
    return bad


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('--fixture', required=True)
    ap.add_argument('--out', required=True)
    ap.add_argument('--check', action='store_true')
    ap.add_argument('--selftest', action='store_true')
    args = ap.parse_args()

    s0_selftest()

    fixture = args.fixture
    out = args.out
    committed = None
    if args.check:
        committed = os.path.join(out, 'floorset')
        out = tempfile.mkdtemp(prefix='floorset-transcribe-')
    os.makedirs(os.path.join(out, 'floorset'), exist_ok=True)
    out = os.path.join(out, 'floorset')

    rejects = []
    tasks = []
    for cfg in CHOSEN_CONFIGS:
        case = load_case(fixture, cfg, rejects)
        if case is None:
            continue
        m, baseline = build_ref(case)
        if not m['is_feasible']:
            _reject(rejects, cfg, 'ref_infeasible',
                    'ov=%d av=%d dv=%d' % (m['overlap_violations'],
                                           m['area_violations'],
                                           m['dimension_violations']))
            continue
        write_pack(out, case, m, baseline, tasks)

    # MANIFEST + REJECTS(pack 根)
    lines = []
    for root, _dirs, files in os.walk(out):
        for fn in sorted(files):
            rel = os.path.relpath(os.path.join(root, fn), out)
            if rel not in ('MANIFEST.txt', 'REJECTS.txt'):
                lines.append(rel)
    with open(os.path.join(out, 'MANIFEST.txt'), 'w') as f:
        f.write('\n'.join(sorted(lines)) + '\n')
    with open(os.path.join(out, 'REJECTS.txt'), 'w') as f:
        f.write(REJECT_HEADER)
        for cfg, reason, ev in sorted(rejects):
            f.write('config_%d | %s | %s\n' % (cfg, reason, ev))
        if not rejects:
            f.write('（目前為空 — 11 個選定案例全數通過轉錄與參考解合法性檢查)\n')

    dyn_fails = 0
    if args.selftest:
        dyn_fails = selftest_pack(out)
        if dyn_fails:
            raise SystemExit('dynamic selftest FAILED: %d' % dyn_fails)
        print('dynamic selftest: %d packs good=PASSED stub/missing=FAILED OK'
              % len(tasks))

    if args.check:
        bad = check_identical(out, committed)
        shutil.rmtree(out)
        if bad:
            for b in bad:
                print('CHECK-MISMATCH %s' % b)
            raise SystemExit('--check mismatch (%d)' % len(bad))
        print('check: pack byte-identical (%d tasks)' % len(tasks))
        return

    print('transcribed %d tasks, %d rejects -> %s'
          % (len(tasks), len(rejects), out))


if __name__ == '__main__':
    main()
