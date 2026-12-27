#!/usr/bin/env bash
# builder/pdk-sky130.sh — sky130 PDK(external repo 的 volare 預建包;純資料解壓)
#
# 來源:vendor/external/pdk-sky130(mirror;網路機以 tools/fetch-external.sh 取得,
# 離線機以 tar/bundle 搬入)。內容兩類(docs/external-repos.md §3/§5):
#   1. volare sky130-c6d73a35 的 HD 家族libraries(common/fd_pr/fd_sc_hd/…)→
#      share/pdk/sky130/{sky130A,sky130B}(Magic/netgen/ngspice 等的 PDK 消費者;
#      PDK_ROOT 對位)
#   2. ORFS 26Q4 的 flow/platforms/sky130hd → share/orfs/flow/platforms/sky130hd
#      (ORFS 以 $(FLOW_HOME)/platforms/<name> 尋址;tech LEF / liberty / cell GDS /
#       CDL / klayout DRC+LVS decks / OpenRCX rules 全自含,不依賴上面的 volare 樹)
#
# 鏡像缺漏行為(B6 決策):die 帶補救指引 — 全量/GROUP 建置選了本組件就代表
# 套件要帶 PDK,靜默跳過會做出「少一塊的套件」;audit-offline.sh 對 mirror 缺失
# 獨立記 SKIP(帶理由),verify.sh 對未建組件的 gate 以 marker 守衛轉 SKIP。
set -euo pipefail

EXT="$REPO_ROOT/vendor/external/pdk-sky130"
if [ ! -d "$EXT/tarballs" ]; then
    die "缺 vendor/external/pdk-sky130 mirror — 網路機跑 tools/fetch-external.sh 後,
    初始化 submodule(submodule update --init vendor/external/pdk-sky130)或以 tar/bundle 搬入(契約見 docs/external-repos.md §2)"
fi

# mirror 完整性(全檔 sha256;失敗即停)
(cd "$EXT" && shasum -a 256 -c --quiet MANIFEST.sha256 2>/dev/null) \
    || (cd "$EXT" && shasum -a 256 -c MANIFEST.sha256 >/dev/null)

# 1) volare libraries → share/pdk/sky130(分片合併 = cat part-* | tar -xz)
pdk_dest="$OUTPUT_DIR/share/pdk/sky130"
mkdir -p "$pdk_dest"
for pkg in "$EXT"/tarballs/*.tar.gz.part-*; do
    case "$pkg" in
        *.part-00) lib="$(basename "${pkg%.part-00}")"
            log "[pdk-sky130] 解 $lib"
            cat "${pkg%.part-00}".part-* | tar -xz -C "$pdk_dest" ;;
        *) ;;  # 分片續檔(part-01…)由 part-00 的迴圈一次合併
    esac
done
[ -d "$pdk_dest/sky130A" ] || die "sky130A 未解出(volare 封包佈局改變?)"
# 2) ORFS sky130hd platform → share/orfs/flow/platforms/(orfs 組件先行已佈 flow 樹)
[ -d "$OUTPUT_DIR/share/orfs/flow" ] || die "share/orfs/flow 不存在 — orfs 組件應先建"
mkdir -p "$OUTPUT_DIR/share/orfs/flow/platforms"
# --exclude='._*':mirror 內的 tarball 在 macOS 以 bsdtar 打包,帶 AppleDouble(._*)成員;
# macOS 解開時 bsdtar 悄悄併回 xattr、Linux GNU tar 則長出 29 個 ._* 檔進 stage(會多匹配 glob)
# — 2026-12-21 Linux 冷建置由 tree-snapshot.sh verify-volume 抓到。
tar -xzf "$EXT/tarballs/orfs-platform-sky130hd.tar.gz" --exclude='._*' \
    -C "$OUTPUT_DIR/share/orfs/flow/platforms/"
find "$OUTPUT_DIR/share/orfs/flow/platforms" -name '._*' -delete   # 舊 tar / 舊 bsdtar 的保險
[ -f "$OUTPUT_DIR/share/orfs/flow/platforms/sky130hd/config.mk" ] \
    || die "sky130hd platform 未解出"

# --- smoke:platform 結構 + ORFS make 解析層乾跑(不執行步驟、不產結果檔)---
# ⚠️ 只 -n 到 do-1_synth / do-gds 這種 .phony 進入點 — ORFS 的 SDC 鏈(1_2_yosys.sdc、
# 2_1_floorplan.sdc)是步驟的 byproduct(無獨立 rule),make -n 不執行就沒有檔案,
# 整條 `all` 的依賴圖評估必在 floorplan 斷鏈(2026-12-13 實證)。真正的端到端驗證
# 在 verify.sh 的 ORFS gate。
plat="$OUTPUT_DIR/share/orfs/flow/platforms/sky130hd"
for p in config.mk lef/sky130_fd_sc_hd.tlef lef/sky130_fd_sc_hd_merged.lef \
         lib/sky130_fd_sc_hd__tt_025C_1v80.lib gds/sky130_fd_sc_hd.gds \
         cdl/sky130hd.cdl drc/sky130hd.lydrc lvs/sky130hd.lylvs \
         rcx_patterns.rules sky130hd.lyt sky130hd.lyp; do
    [ -e "$plat/$p" ] || die "sky130hd platform 缺 $p"
done
export PATH="$STAGE_ROOT/bin:$PATH"
FLOW="$OUTPUT_DIR/share/orfs/flow"
make_out="$BUILD_DIR/orfs-dryrun.log"
( cd "$FLOW" && make -n \
    DESIGN_CONFIG=designs/sky130hd/gcd/config.mk \
    OPENROAD_EXE="$STAGE_ROOT/bin/openroad" \
    YOSYS_EXE="$STAGE_ROOT/bin/yosys" \
    OPENSTA_EXE="$STAGE_ROOT/bin/sta" \
    do-1_synth do-gds ) > "$make_out" 2>&1 \
    || { tail -30 "$make_out" >&2; die "ORFS make -n 乾跑失敗"; }
grep -q "flow.sh 1_synth" "$make_out" || die "ORFS 乾跑未見 synth 步驟進入點"
grep -q "do-gds-merged" "$make_out" || die "ORFS 乾跑未見 GDS merge 步驟進入點"
step "pdk-sky130 完成(share/pdk/sky130 + share/orfs/flow/platforms/sky130hd;smoke 通過)"
