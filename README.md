# eda-cad-builder(Offline OSS CAD Suite Reproduction)

以 [yosyshq/oss-cad-suite-build](https://github.com/yosyshq/oss-cad-suite-build) 為藍本,
重現一套開源 EDA 工具鏈(**綜合 → 布局繞線 → 模擬 → 燒錄**),但:

- **所有依賴原始碼就地化**:全部 vendor 進本 repo(`vendor/`),離線機器可完整重建。
- **native build**:不用 docker cross-image;支援 Linux x64/arm64 與 macOS arm64。
- **MVP 聚焦主要組件**;Python 系工具全數放棄(見 [docs/MVP.md](docs/MVP.md))。

## 快速使用

```bash
# 1) (僅在有網路的機器)抓取並就地化所有依賴原始碼
tools/vendor.sh

# 2) 離線建置(需:cc/c++, make, cmake, python3, perl, bash, tar, xz)
tools/build.sh                # 全量
# START=boost tools/build.sh  # 從某組件續建
# ONLY=yosys tools/build.sh   # 只重跑單組件

# 3) 打包可搬遷 tarball
tools/pack.sh

# 4) 驗證(端到端 ICE40 流程 + 模擬器煙囪測試)
tools/verify.sh

# 輔助
tools/audit-offline.sh        # 離線性稽核(零網路 + vendor 完整/純淨)
tools/test-linux-docker.sh    # (可選)docker 斷網驗證 Linux 建置
```

## 產出

`output/oss-eda-suite-<os>-<arch>.tar.xz` — 解壓後:

```bash
tar -xf oss-eda-suite-*.tar.xz
source oss-eda-suite/environment
yosys --version && nextpnr-ice40 --version && ...
```

## 文件

- [docs/MVP.md](docs/MVP.md) — MVP 範圍、放棄清單、成功判準
- [docs/upstream-notes.md](docs/upstream-notes.md) — 上游架構學習筆記與取捨
- [docs/offline-rebuild.md](docs/offline-rebuild.md) — 離線重建手冊
- [vendor/MANIFEST.txt](vendor/MANIFEST.txt) — 每個 vendored 來源的 URL 與版本 pin
