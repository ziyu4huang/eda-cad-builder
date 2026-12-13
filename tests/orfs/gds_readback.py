#!/usr/bin/env python3
# gds_readback.py — klayout.db 讀回 ORFS e2e 的 GDS 產物
# 用法:python3 gds_readback.py <gds> <expect_top> [min_cells] [min_layers]
import sys

import klayout.db as db


def main() -> int:
    if len(sys.argv) < 3:
        print(__doc__)
        return 2
    gds, expect_top = sys.argv[1], sys.argv[2]
    min_cells = int(sys.argv[3]) if len(sys.argv) > 3 else 50
    min_layers = int(sys.argv[4]) if len(sys.argv) > 4 else 10

    ly = db.Layout()
    ly.read(gds)
    top = ly.top_cell()
    cells = sum(1 for _ in ly.each_cell())
    layers = ly.layers()  # klayout.db 的 layers() 直接回傳層數(int)
    assert top.name == expect_top, f"top cell = {top.name}(預期 {expect_top})"
    assert cells >= min_cells, f"cells = {cells} < {min_cells}"
    assert layers >= min_layers, f"layers = {layers} < {min_layers}"
    print(f"GDS-READ-OK top={top.name} cells={cells} layers={layers} bbox={top.bbox().to_s()}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
