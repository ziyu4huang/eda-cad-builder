# 開源 PDK(virtual foundry)評估

> 目的:為本 suite 評估加入開源 PDK(即「virtual foundry」— 不依賴 real fab NDA 的
> 開源製程設計套件),支援真實製程的 OpenROAD P&R / 未來 DRC-LVS 流程。
> 評估日:2026-12-11;體積數據為當時 GitHub API / volare release assets 實測。

## 現況

本 suite 目前唯一的 PDK 資料是 in-tree 測試 fixture:

| 位置 | 內容 | 大小 |
|---|---|---|
| `tests/sta/` | asap7 trimmed liberty(3 cells)+ reg1 設計 | 72 KB gz |
| `tests/pnr/` | asap7 trimmed liberty(14+2 cells)+ tech/cell LEF + P&R flow | ~600 KB |

asap7 = Arizona State University 的 7nm **predictive PDK**(ASAP7),OpenROAD 官方
測試鏈即用;非可製造製程,但對「驗證工具鏈」而言等價且體積極小(上面兩行)。

## 開源 PDK 體積實測

| PDK | 節點/用途 | 取得方式 | 下載量(壓縮) | 解壓後磁碟 |
|---|---|---|---|---|
| **asap7** | 7nm predictive(學術) | GitHub(LFS)| 只取 LEF/lib 子集 ~5–20 MB | <100 MB |
| **sky130**(SkyWater 130nm) | 130nm,**可投片**(MPW)| volare 預建 tarball | **~330 MB**(子集,見下) | **~1–1.5 GB** |
| sky130 完整 open_pdks 自建 | 同上 | 原始碼建置 | 建置暫存 **40–50 GB**(Hammer docs)| 安裝後數 GB → 排除 |
| **gf180mcu**(GlobalFoundries)| 180nm BCD/CMOS,可投片 | volare 同機制 | 數百 MB | ~1–2 GB(社群數字)|
| **IHP SG13G2** | 130nm SiGe BiCMOS,可投片(RF)| git clone | **~515 MB**(repo size)| ~1 GB |

sky130 volare 子集細項(chipfoundry/volare release assets 實測,.tar.zst):
`common 16.6MB + fd_pr 14MB + fd_io 50.7MB + fd_sc_hd 166.7MB + fd_sc_hvl 54.2MB
+ sram 30.3MB ≈ 330 MB`(hd = std-cell 主力庫;其他 corner/family 再加量)。

## 授權

| PDK | 授權 | 可 vendor 進 repo? |
|---|---|---|
| asap7 | BSD-3-Clause(ASU) | ✓(現行 fixture 即如此,授權聲明記於 fixture 產生器註解)|
| sky130 | Apache-2.0 | ✓ |
| gf180mcu | Apache-2.0 | ✓ |
| IHP SG13G2 | 開源(IHP 條款) | ✓ |

## 建議

1. **P&R e2e 主線維持 asap7**(現行 `tests/pnr/`):零額外 vendor、OpenROAD 官方
   測試鏈即用、兩分鐘內跑完 — 工具鏈驗證目的已完全達成。
2. **sky130 hd 子集為第一個真實 PDK 候選**(~330 MB 下載 / ~1.5 GB 磁碟):
   - vendoring 方案:照 `tools/vendor.sh` 契約,以 `fetch_tar` 直拉 volare 的
     `.tar.zst`(MANIFEST pin commit hash;實體不進 git,`.gitignore vendor/`),
     `builder/sky130-pdk.sh` 只做「解包到 stage share/pdk」(資料性 component,無編譯)
   - 第二條 OpenROAD e2e(sky130 LEF/lib):驗證「真實可製造 PDK」的 flow 相容性
   - 需 zstd 解包工具:macOS 內建 `tar --zstd` 尚未普及,建議以 python `zstandard`
     或系統 zstd;離線機若無 zstd,可在 vendor 期先轉成 .tar.gz(約 +15% 體積)
3. gf180mcu / IHP 為第二梯隊(體積更大、生態較小);IHP 對 RF/類比興趣才值得。
4. **不做** open_pdks 原始碼自建(40–50 GB 暫存,離線機不可行)。

## 對工具鏈的影響

- OpenROAD:sky130 需讀多 corner liberty(建置已支援,無變更)
- Magic / netgen(未 vendor):sky130 的 DRC/LVS 規則檔以其為 consumer — 若 Phase 4
  要補物理驗證,sky130 + Magic + netgen 才是完整組合(見 MVP.md 放棄清單的 Phase 3 candidates)
- KLayout(未 vendor):GDS 檢視;體積評估同上,建置成本高(Qt)
