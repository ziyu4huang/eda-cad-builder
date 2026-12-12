#!/usr/bin/env python3
"""def2gds.py — routed DEF → GDSII(MVP tape-out)。

OpenROAD 26Q4 無 write_gds 指令、Python binding 也未編(-Python)→ 以本腳本
解析 write_def 產出的 routed DEF(含 DIEAREA / PINS / NETS routing),直接
輸出 GDSII binary(stdlib-only;stage python3 可跑)。

MVP 邊界(如實宣告):
- 含 die boundary、繞線金屬段(線寬取自 tech LEF 的 LAYER WIDTH)、I/O pin
  形狀與 TEXT 標籤。
- 不含 standard cell 內部幾何(fixture 只有 LEF abstract,無 cell GDS)與
  via 切割層 — 業界流程這些來自 std-cell GDS merge(P&R 後的另一道工序)。
- 圖層映射:M<n> → GDS layer 100+n;pin 名以 TEXT 帶在原圖層上。

用法:def2gds.py <tech.lef> <routed.def> <out.gds> [--cell-name TOP]
"""
import math
import re
import struct
import sys

DBU_PER_MICRON = 1000  # asap7 tech LEF:DATABASE MICRONS 1000


# ---------------- tech LEF:層寬 ----------------------------------------------
def parse_lef_widths(path):
    widths = {}
    cur = None
    with open(path) as f:
        for line in f:
            t = line.split()
            if not t:
                continue
            if t[0] == 'LAYER' and len(t) == 2:
                cur = t[1]
            elif t[0] == 'TYPE' and cur:
                if t[1] not in ('ROUTING',):
                    cur = None
            elif t[0] == 'WIDTH' and cur:
                widths[cur] = int(round(float(t[1]) * DBU_PER_MICRON))
            elif t[0] == 'END' and cur and len(t) > 1 and t[1] == cur:
                cur = None
    return widths


# ---------------- DEF:die / pins / routes ------------------------------------
def parse_def(path):
    """die/pins/routing segments(regex 掃;MVP 針對 write_def 的輸出形狀)。"""
    die = None
    pins = []      # (name, layer, x1, y1, x2, y2)  @placed
    segs = []      # (layer, x1, y1, x2, y2)      常寬矩形中心線段
    with open(path) as f:
        text = f.read()
    m = re.search(r'DIEAREA\s*\(\s*(-?\d+)\s+(-?\d+)\s*\)\s*'
                  r'\(\s*(-?\d+)\s+(-?\d+)\s*\)', text)
    if m:
        die = tuple(int(g) for g in m.groups())
    # PINS:名 + LAYER 矩形 + PLACED/FIXED 原點(MVP 只做平移,不處理 90° 旋轉;
    # 區段跨行 → re.S)
    for pm in re.finditer(
            r'-\s+(\S+)\s+\+\s+NET\s+\S+.*?\+\s+LAYER\s+(\S+)\s+'
            r'\(\s*(-?\d+)\s+(-?\d+)\s*\)\s*\(\s*(-?\d+)\s+(-?\d+)\s*\)'
            r'\s*\+\s+(?:PLACED|FIXED)\s*\(\s*(-?\d+)\s+(-?\d+)\s*\)',
            text, re.S):
        name, layer, x1, y1, x2, y2, px, py = pm.groups()
        x1, y1, x2, y2, px, py = map(int, (x1, y1, x2, y2, px, py))
        pins.append((name, layer, x1 + px, y1 + py, x2 + px, y2 + py))
    # NETS routing:ROUTED/NEW <layer> ( x y ) ( x|* y|* )(不含 via 的純段)
    for rm in re.finditer(
            r'(?:\+\s+)?(?:ROUTED|NEW)\s+([A-Za-z]\w*)\s+'
            r'\(\s*(-?\d+)\s+(-?\d+)\s*\)\s*'
            r'\(\s*(-?\d+|\*)\s+(-?\d+|\*)\s*\)', text):
        layer, x1, y1, x2, y2 = rm.groups()
        x1, y1 = int(x1), int(y1)
        x2 = x1 if x2 == '*' else int(x2)
        y2 = y1 if y2 == '*' else int(y2)
        if (x1, y1) != (x2, y2):
            segs.append((layer, x1, y1, x2, y2))
    return die, pins, segs


# ---------------- GDSII 記錄層 --------------------------------------------------
# (record_type, data_type)— GDSII 記錄頭兩位元組
HEADER_R = (0x00, 0x02)
BGNLIB, LIBNAME, UNITS, BGNSTR = (0x01, 0x02), (0x02, 0x06), (0x03, 0x05), (0x05, 0x02)
STRNAME, BOUNDARY, LAYER, DATATYPE = (0x06, 0x06), (0x08, 0x00), (0x0D, 0x02), (0x0E, 0x02)
XY, ENDEL, TEXT, TEXTTYPE = (0x10, 0x03), (0x11, 0x00), (0x0C, 0x00), (0x16, 0x02)
PRESENTATION, STRANS = (0x17, 0x01), (0x1A, 0x01)
MAG, STRING, ENDSTR, ENDLIB = (0x1B, 0x05), (0x19, 0x06), (0x12, 0x00), (0x04, 0x00)


def _rec(rtype, payload=b''):
    rectype, dtype = rtype
    size = 4 + len(payload)
    if size % 2:
        payload += b'\0'
        size += 1
    return struct.pack('>HBB', size, rectype, dtype) + payload


def _i16(*vals):
    return struct.pack('>%dh' % len(vals), *vals)


def _i32(*vals):
    return struct.pack('>%di' % len(vals), *vals)


def _real8(v):
    """GDS REAL8:符號1 指數7(底16) 尾數56。"""
    if v == 0:
        return struct.pack('>Q', 0)
    sign = 0x80 if v < 0 else 0
    v = abs(v)
    exp = math.floor(math.log(v, 16)) + 1
    mant = int(v / (16.0 ** exp) * (1 << 56))
    return struct.pack('>Q', (sign | ((exp + 64) << 56)) | mant)


def gds_layer(name):
    """asap7 圖層 → GDS layer no.:M<n> → 100+n;其他 → 200。"""
    m = re.fullmatch(r'M(\d+)', name)
    return 100 + int(m.group(1)) if m else 200


def emit_gds(path, cell, die, shapes, texts):
    import time
    t = _i16(*(time.localtime()[0:5] + (0,)))
    out = bytearray()
    out += _rec(HEADER_R, _i16(600))                 # GDSII v6.0
    out += _rec(BGNLIB, t + t)
    out += _rec(LIBNAME, b'MVP_XLS')
    out += _rec(UNITS, _real8(0.001) + _real8(1e-9))
    out += _rec(BGNSTR, t + t)
    out += _rec(STRNAME, cell.encode())
    for layer, x1, y1, x2, y2 in shapes:
        out += _rec(BOUNDARY)
        out += _rec(LAYER, _i16(layer))
        out += _rec(DATATYPE, _i16(0))
        out += _rec(XY, _i32(x1, y1, x2, y1, x2, y2, x1, y2, x1, y1))
        out += _rec(ENDEL)
    for layer, x, y, s in texts:
        out += _rec(TEXT)
        out += _rec(LAYER, _i16(layer))
        out += _rec(TEXTTYPE, _i16(0))
        out += _rec(PRESENTATION, _i16(0x0005))  # 置中
        out += _rec(STRANS, _i16(0))
        out += _rec(MAG, _real8(0.5))
        out += _rec(XY, _i32(x, y))
        out += _rec(STRING, s.encode())
        out += _rec(ENDEL)
    out += _rec(ENDSTR)
    out += _rec(ENDLIB)
    with open(path, 'wb') as f:
        f.write(bytes(out))


def main():
    args = [a for a in sys.argv[1:] if not a.startswith('--')]
    cell = 'TOP'
    for a in sys.argv[1:]:
        if a.startswith('--cell-name='):
            cell = a.split('=', 1)[1]
    lef, deff, out = args[0], args[1], args[2]
    widths = parse_lef_widths(lef)
    die, pins, segs = parse_def(deff)
    shapes, texts = [], []
    if die:
        shapes.append((0, die[0], die[1], die[2], die[3]))  # die outline(layer 0)
    # pins:矩形 + TEXT
    for name, layer, x1, y1, x2, y2 in pins:
        shapes.append((gds_layer(layer), x1, y1, x2, y2))
        texts.append((gds_layer(layer), (x1 + x2) // 2, (y1 + y2) // 2, name))
    # 繞線段:中心線 + LEF 線寬 → 矩形(僅軸對齊段;asap7 繞線皆 Manhattan)
    for layer, x1, y1, x2, y2 in segs:
        w = widths.get(layer, 64)
        if y1 == y2:  # 水平
            lo, hi = min(x1, x2), max(x1, x2)
            shapes.append((gds_layer(layer), lo, y1 - w // 2, hi, y1 - w // 2 + w))
        elif x1 == x2:
            lo, hi = min(y1, y2), max(y1, y2)
            shapes.append((gds_layer(layer), x1 - w // 2, lo, x1 - w // 2 + w, hi))
    emit_gds(out, cell, die, shapes, texts)
    print(f'def2gds: {out} — die={die}, pins={len(pins)}, segs={len(segs)}, '
          f'shapes={len(shapes)}')


if __name__ == '__main__':
    main()
