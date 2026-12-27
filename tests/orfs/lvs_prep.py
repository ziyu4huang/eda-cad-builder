#!/usr/bin/env python3
# lvs_prep.py — ORFS sky130hd GDS 的 netgen gate 級 LVS 前置
#
# 用法:python3 lvs_prep.py <top.spice> <6_final.cdl> <pdk_cell.cdl> <outdir> [top]
#   top = 頂層電路名(預設 gcd;I2C = i2c_master)— 版圖端輸出檔名 <top>_bb.spice,gcd 時即 gcd_bb.spice
#   gcd.spice  = Magic 對 ORFS merged GDS 的 ext2spice 萃取(ext2spice lvs 模式)
#   6_final.cdl = OpenROAD write_cdl 的 gate 級頂層網表(ORFS e2e 產物)
#   pdk_cell.cdl = volare sky130A 的 libs.ref/sky130_fd_sc_hd/cdl(官方 cell 定義)
#
# 產出(寫入 outdir):
#   gcd_bb.spice — 版圖端:頂層 gcd 保留內文;std cell 砍到空 subckt(blackbox)
#                  + 頂層 VDD/VSS port 剝除(magic sky130 tech 的電源命名;CDL 端為隱式 net)
#   gate_nb.cdl  — 網表端:6_final.cdl + 空 cell 定義(blackbox)
#                  − tapvpwrvgnd 實例(physical-only;ORFS REMOVE_CELLS_FOR_LEC 同款排除)
#
# 為何 gate 級(blackbox):magic 的裝置級抽取對「共用擴散的串疊電晶體」用合併多腳
# 裝置表示,與 CDL 的獨立裝置表示需 OpenLane 特調 setup 才能全比 — gate 級比對的是
# 「繞線連線正確性 + cell pin 對應」(P&R signoff 的 LVS 語意);cell 內部一致性由
# PDK 自己的 GDS/CDL 同源保證。cell 內裝置級比對 = 已知限制,見 docs/todo.md B 段。
# 經驗:此配方在 netgen 判 "Netlists match uniquely"(2026-12-13 實證)。
import re
import sys


def strip_cells_to_blackbox(path: str, keep_top: str) -> list[str]:
    """只留 subckt 標頭與 .ENDS;keep_top指定的頂層保留完整內文。"""
    out: list[str] = []
    keep_body = False
    with open(path) as f:
        for line in f:
            s = line.strip().lower()
            if s.startswith(".subckt"):
                is_top = s.startswith(".subckt " + keep_top.lower() + " ")
                keep_body = is_top
                out.append(line)
            elif s.startswith(".ends"):
                out.append(line)
                keep_body = False
            elif keep_body:
                out.append(line)
    return out


def main() -> int:
    if len(sys.argv) not in (5, 6):
        print(__doc__)
        return 2
    gcd_spice, final_cdl, pdk_cdl, outdir = sys.argv[1:5]
    top = sys.argv[5] if len(sys.argv) == 6 else "gcd"

    # --- 版圖端 ---
    lines = strip_cells_to_blackbox(gcd_spice, top)
    # 剝頂層電源 port:.subckt top VDD VSS clk ... → .subckt top clk ...
    fixed = []
    for line in lines:
        if re.match(rf"^\.subckt\s+{re.escape(top)}\s+", line, re.I):
            line = re.sub(rf"^(\.subckt\s+{re.escape(top)}\s+)VDD\s+VSS\s+", r"\1", line, flags=re.I)
        fixed.append(line)
    with open(f"{outdir}/{top}_bb.spice", "w") as f:
        f.writelines(fixed)

    # --- 網表端:頂層完整 + 空 cell 定義,濾掉 tapvpwrvgnd 實例 ---
    gate = [l for l in open(final_cdl) if "tapvpwrvgnd" not in l]
    gate += strip_cells_to_blackbox(pdk_cdl, "__none__")
    with open(f"{outdir}/gate_nb.cdl", "w") as f:
        f.writelines(gate)
    print(f"lvs_prep: {top}_bb.spice + gate_nb.cdl 已產出")
    return 0


if __name__ == "__main__":
    sys.exit(main())
