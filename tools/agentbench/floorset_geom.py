#!/usr/bin/env python3
# floorset_geom.py — FloorSet taskpack 的評分引擎(純 python/numpy,離線、無 torch
# / shapely 依賴)。語義 = 上游 iccad2026contest/iccad2026_evaluate.py 的
# evaluate_solution()(來源快取 vendor/src/floorset-fixture/iccad2026contest/,
# pin 見該目錄 PIN.txt),輸入輸出改用 JSON list;Lite 面的 block 全為矩形
# ([x, y, w, h]),上游以 shapely box() 建形,矩形幾何以顯式算術重實作:
#
#   - overlap          = check_overlap():面積交集 > 1e-6 記 1(貼邊不算)
#   - area tolerance   = check_area_tolerance():|w*h - a|/a > 1%(軟塊;fixed /
#                        preplaced 排除,由 dimension 檢查接管)
#   - dimension        = check_dimension_hard_constraints():fixed (w,h)、
#                        preplaced (x,y,w,h) 對參考解誤差 > 1e-4 記違規
#   - boundary         = 解自己的 bbox 邊緣 bitmask(1=left 2=right 4=top 8=bottom,
#                        角 = 和);eps 1e-6
#   - grouping         = shapely unary_union 的連通分量數:兩矩形「共用正長度邊段
#                        或面積交集」才算連通(僅角落相觸 = 不連通 — GEOS 對
#                        point-touch 回 MultiPolygon;Lite 資料無角落相觸案例,
#                        已記差異見 NOTICE)
#   - mib              = 組內 distinct (w,h)(round 4)數 − 1
#   - cost             = compute_cost():infeasible = 10.0;
#                        (1 + 0.5*(hpwl_gap+area_gap)) * exp(2*v_rel) * runtime(=1)
# runtime 不計(本 verifier 的判定是決定性純函數,與上游 contest 的 runtime
# normalization 不同 — 已記差異見 NOTICE)。
#
# 本檔被 floorset_transcribe.py(參考解合法性/違規預計算)與
# floorset_verifier.py(機判)共用 — 兩端同引擎,判定可重算。

import math

ALPHA = 0.5
BETA = 2.0
M_PENALTY = 10.0
AREA_TOLERANCE = 0.01
EPS = 1e-6
DIM_TOL = 1e-4


def _f(v):
    return float(v)


def hpwl_b2b(positions, b2b):
    total = 0.0
    for e in b2b:
        i, j, w = int(e[0]), int(e[1]), _f(e[2])
        a, b = positions[i], positions[j]
        x1, y1 = a[0] + a[2] / 2.0, a[1] + a[3] / 2.0
        x2, y2 = b[0] + b[2] / 2.0, b[1] + b[3] / 2.0
        total += w * (abs(x2 - x1) + abs(y2 - y1))
    return total


def hpwl_p2b(positions, p2b, pins):
    total = 0.0
    for e in p2b:
        pin, blk, w = int(e[0]), int(e[1]), _f(e[2])
        px, py = _f(pins[pin][0]), _f(pins[pin][1])
        b = positions[blk]
        bx, by = b[0] + b[2] / 2.0, b[1] + b[3] / 2.0
        total += w * (abs(px - bx) + abs(py - by))
    return total


def bbox_area(positions):
    if not positions:
        return 0.0
    x0 = min(p[0] for p in positions)
    y0 = min(p[1] for p in positions)
    x1 = max(p[0] + p[2] for p in positions)
    y1 = max(p[1] + p[3] for p in positions)
    return (x1 - x0) * (y1 - y0)


def overlap_violations(positions):
    n = len(positions)
    viol = 0
    for i in range(n):
        a = positions[i]
        for j in range(i + 1, n):
            b = positions[j]
            ox = min(a[0] + a[2], b[0] + b[2]) - max(a[0], b[0])
            oy = min(a[1] + a[3], b[1] + b[3]) - max(a[1], b[1])
            if ox > EPS and oy > EPS:
                viol += 1
    return viol


def area_violations(positions, area_targets, skip=()):
    viol = 0
    for i, p in enumerate(positions):
        if i in skip:
            continue
        if i >= len(area_targets):
            continue
        a = _f(area_targets[i])
        if a > 0:
            diff = abs(p[2] * p[3] - a) / a
            if diff > AREA_TOLERANCE:
                viol += 1
    return viol


def dimension_violations(positions, target_positions, constraints):
    viol = 0
    for i in range(min(len(positions), len(target_positions),
                       len(constraints))):
        c = constraints[i]
        is_fixed = len(c) > 0 and _f(c[0]) != 0
        is_preplaced = len(c) > 1 and _f(c[1]) != 0
        if not (is_fixed or is_preplaced):
            continue
        p = positions[i]
        t = target_positions[i]
        if abs(p[2] - t[2]) > DIM_TOL or abs(p[3] - t[3]) > DIM_TOL:
            viol += 1
            continue
        if is_preplaced:
            if abs(p[0] - t[0]) > DIM_TOL or abs(p[1] - t[1]) > DIM_TOL:
                viol += 1
    return viol


def boundary_violations(positions, constraints):
    """上游 evaluate_solution 的實作:W/H = 解自己的 bbox;bitmask 1/2/4/8。"""
    viol = 0
    if not positions:
        return viol
    x0 = min(p[0] for p in positions)
    y0 = min(p[1] for p in positions)
    x1 = max(p[0] + p[2] for p in positions)
    y1 = max(p[1] + p[3] for p in positions)
    for i, p in enumerate(positions):
        if i >= len(constraints):
            continue
        code = int(_f(constraints[i][4])) if len(constraints[i]) > 4 else 0
        if code == 0:
            continue
        bx, by, bw, bh = p[0], p[1], p[2], p[3]
        touches = {
            1: abs(bx - x0) < EPS,
            2: abs(bx + bw - x1) < EPS,
            4: abs(by + bh - y1) < EPS,
            8: abs(by - y0) < EPS,
        }
        if not all(touches[bit] for bit in (1, 2, 4, 8) if code & bit):
            viol += 1
    return viol


def _connected(a, b):
    """矩形 a、b 是否併入同一個 union polygon:面積交集,或共用正長度邊段。
    (僅角落相觸 = 不連通;見檔頭註解)"""
    ox = min(a[0] + a[2], b[0] + b[2]) - max(a[0], b[0])
    oy = min(a[1] + a[3], b[1] + b[3]) - max(a[1], b[1])
    if ox > EPS and oy > EPS:
        return True
    if oy > EPS and (abs(a[0] + a[2] - b[0]) <= EPS or abs(b[0] + b[2] - a[0]) <= EPS):
        return True
    if ox > EPS and (abs(a[1] + a[3] - b[1]) <= EPS or abs(b[1] + b[3] - a[1]) <= EPS):
        return True
    return False


def grouping_violations(positions, constraints):
    """Σ(連通分量數 − 1) per cluster 組。"""
    viol = 0
    groups = {}
    for i, c in enumerate(constraints):
        g = int(_f(c[3])) if len(c) > 3 else 0
        if g:
            groups.setdefault(g, []).append(i)
    for g, idxs in groups.items():
        parent = list(range(len(idxs)))

        def find(x):
            while parent[x] != x:
                parent[x] = parent[parent[x]]
                x = parent[x]
            return x

        for ai in range(len(idxs)):
            for bi in range(ai + 1, len(idxs)):
                if _connected(positions[idxs[ai]], positions[idxs[bi]]):
                    ra, rb = find(ai), find(bi)
                    if ra != rb:
                        parent[ra] = rb
        comps = len({find(x) for x in range(len(idxs))})
        viol += comps - 1
    return viol


def mib_violations(positions, constraints):
    viol = 0
    groups = {}
    for i, c in enumerate(constraints):
        g = int(_f(c[2])) if len(c) > 2 else 0
        if g:
            groups.setdefault(g, []).append(i)
    for g, idxs in groups.items():
        shapes = set()
        for i in idxs:
            shapes.add((round(positions[i][2], 4), round(positions[i][3], 4)))
        viol += len(shapes) - 1
    return viol


def n_soft_max(constraints):
    """上游:N_soft = |B_boundary| + Σ(|M_q|-1) + Σ(|G_p|-1)。"""
    n = 0
    mib, clust = {}, {}
    for c in constraints:
        if len(c) > 4 and _f(c[4]) != 0:
            n += 1
        g = int(_f(c[2])) if len(c) > 2 else 0
        if g:
            mib.setdefault(g, []).append(c)
        g = int(_f(c[3])) if len(c) > 3 else 0
        if g:
            clust.setdefault(g, []).append(c)
    for g in mib.values():
        n += max(0, len(g) - 1)
    for g in clust.values():
        n += max(0, len(g) - 1)
    return n


def compute_cost(hpwl_gap, area_gap, violations_relative, is_feasible):
    if not is_feasible:
        return M_PENALTY
    quality = 1 + ALPHA * (max(0.0, hpwl_gap) + max(0.0, area_gap))
    vf = math.exp(BETA * violations_relative)
    return min(quality * vf, M_PENALTY - 1e-6)


def evaluate(case, positions, baseline, ref_positions=None):
    """case:private/case.json 載入的 dict;positions:[ [x,y,w,h] ... ];
    baseline:{'hpwl_baseline','area_baseline'};ref_positions:dimension 檢查的
    對照(上游 evaluate() 傳 _extract_baseline 的參考 positions)。

    回傳 metrics dict(欄位對齊上游 SolutionMetrics 的判定面)。
    """
    constraints = case['constraints']
    area_targets = case['area_target']
    b2b, p2b, pins = case['b2b'], case['p2b'], case['pins']
    n = len(positions)
    hb = hpwl_b2b(positions, b2b)
    hp = hpwl_p2b(positions, p2b, pins)
    hpwl_total = hb + hp
    hpwl_base = _f(baseline['hpwl_baseline'])
    area_base = _f(baseline['area_baseline'])
    hpwl_gap = (hpwl_total - hpwl_base) / max(hpwl_base, 1e-6)
    area = bbox_area(positions)
    area_gap = (area - area_base) / max(area_base, 1e-6)

    fixed_or_pre = set()
    for i in range(n):
        c = constraints[i] if i < len(constraints) else []
        if (len(c) > 0 and _f(c[0]) != 0) or (len(c) > 1 and _f(c[1]) != 0):
            fixed_or_pre.add(i)

    ov = overlap_violations(positions)
    av = area_violations(positions, area_targets, skip=fixed_or_pre)
    dv = dimension_violations(positions, ref_positions or [], constraints)
    feasible = ov == 0 and av == 0 and dv == 0

    bv = boundary_violations(positions, constraints)
    gv = grouping_violations(positions, constraints)
    mv = mib_violations(positions, constraints)
    total_soft = bv + gv + mv
    nsoft = n_soft_max(constraints)
    vrel = total_soft / max(nsoft, 1)

    cost = compute_cost(hpwl_gap, area_gap, vrel, feasible)
    return {
        'is_feasible': feasible,
        'overlap_violations': ov,
        'area_violations': av,
        'dimension_violations': dv,
        'hpwl_b2b': hb,
        'hpwl_p2b': hp,
        'hpwl_total': hpwl_total,
        'hpwl_baseline': hpwl_base,
        'hpwl_gap': hpwl_gap,
        'bbox_area': area,
        'area_baseline': area_base,
        'area_gap': area_gap,
        'boundary_violations': bv,
        'grouping_violations': gv,
        'mib_violations': mv,
        'total_soft_violations': total_soft,
        'n_soft': nsoft,
        'violations_relative': vrel,
        'cost': cost,
    }


def ref_positions_from_sol(sol, n):
    """上游 _extract_baseline:label 多邊形 → 每 block 取 valid 頂點 bbox;
    空多邊形 = (0,0,1,1)(上游原樣;出現即由轉錄端 fail-closed 拒收)。"""
    out = []
    for i in range(n):
        blk = sol[i]
        valid = [v for v in blk if float(v[0]) != -1.0]
        if not valid:
            out.append((0.0, 0.0, 1.0, 1.0))
            continue
        xs = [float(v[0]) for v in valid]
        ys = [float(v[1]) for v in valid]
        out.append((min(xs), min(ys), max(xs) - min(xs), max(ys) - min(ys)))
    return out
