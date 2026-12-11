# eda-cad-builder(Offline OSS CAD Suite Reproduction)

以 [yosyshq/oss-cad-suite-build](https://github.com/yosyshq/oss-cad-suite-build) 為藍本,
重現一套開源 EDA 工具鏈(**綜合 → 形式驗證 → STA → 布局繞線 → 模擬 → 燒錄**),但:

- **所有依賴原始碼就地化**:全部 vendor 進本 repo(`vendor/`),離線機器可完整重建。
- **native build**:不用 docker cross-image;支援 Linux x64/arm64 與 macOS arm64。
- **套件自含 CPython runtime(Phase 2)**:離線機**不需要 python3** — 建置期
  (meson/pytrellis/chipdb)與執行期(sby/eqy/mcy/icebox/amaranth/migen)全部用套件內
  `bin/python3`(見 [docs/MVP.md](docs/MVP.md))。
- **STA 引擎單一建置**:[OpenSTA](https://github.com/The-OpenROAD-Project/OpenSTA)
  只編一次 — standalone `sta` binary 與
  [OpenROAD](https://github.com/The-OpenROAD-Project/OpenROAD)(`USE_SYSTEM_OPENSTA=ON`)
  共用同一份 `libOpenSTA.a`。

工具清單:yosys(TCL/plugins)、nextpnr-ice40、**nextpnr-ecp5**、icestorm(+icebox 群)、
iverilog、verilator、openFPGALoader、**sta(OpenSTA)**、
**openroad(26Q4,佈局/時脈/繞線/時序簽核)**、
**sby / eqy / mcy(形式驗證/等價檢查/突變覆蓋)**、
**z3 / yices / boolector(+btormc)/ bitwuzla(SMT solvers)**、
**ecppack / ecpunpack / ecppll(ECP5 位元流)**、
**amaranth / migen(python HDL)**。

## 快速使用

```bash
# 1) (僅在有網路的機器)抓取並就地化所有依賴原始碼
tools/vendor.sh

# 2) 離線建置(需:cc/c++, make, cmake, perl, bash, tar, xz — 不再需要 python3)
tools/build.sh                # 全量
# START=boost tools/build.sh  # 從某組件續建
# ONLY=yosys tools/build.sh   # 只重跑單組件

# 3) 打包可搬遷 tarball
tools/pack.sh

# 4) 驗證(ICE40/ECP5 端到端 + STA + 模擬 + sby/smtbmc + icebox + python HDL 煙囪)
tools/verify.sh

# 5) 各工具上游回歸測試 → baseline 摘要(docs/regression-baseline.md)
tools/regression.sh

# 輔助
tools/audit-offline.sh        # 離線性稽核(零網路 + vendor 完整/純淨)
tools/test-linux-docker.sh    # (可選)docker 斷網驗證 Linux 建置
```

## 產出

`output/oss-eda-suite-<os>-<arch>.tar.xz` — 解壓後:

```bash
tar -xf oss-eda-suite-*.tar.xz
source oss-eda-suite/environment
yosys --version && nextpnr-ice40 --version && nextpnr-ecp5 --version \
  && sby --version && z3 --version && sta -version && openroad -version && python3 -V
# python3 = 套件自含的 CPython(sby/eqy/mcy/icebox/amaranth/migen 全用它)
```

## 文件

- [docs/MVP.md](docs/MVP.md) — MVP 範圍(Phase 1/2)、放棄清單、成功判準
- [docs/upstream-notes.md](docs/upstream-notes.md) — 上游架構學習筆記與取捨
- [docs/offline-rebuild.md](docs/offline-rebuild.md) — 離線重建手冊(各組件建置法)
- [docs/pitfalls.md](docs/pitfalls.md) — 已踩過的坑與修法(新增/升級組件前先掃)
- [docs/regression-baseline.md](docs/regression-baseline.md) — 回歸測試 baseline(`tools/regression.sh` 產出)
- [vendor/MANIFEST.txt](vendor/MANIFEST.txt) — 每個 vendored 來源的 URL 與版本 pin
