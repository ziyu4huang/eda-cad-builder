# 上游 oss-cad-suite-build 學習筆記

(基於 2026-12 時點的 master;上游已從舊版 `builder/*.sh` bash 架構遷移到 Python 引擎)

## 上游架構

```
builder.py          # click CLI: build / clean / source / ci
src/base.py         # 引擎核心 (~850 行)
  ├─ SourceLocation(name, vcs, location, revision)   # 去哪抓原始碼
  ├─ Target(name, sources, dependencies, patches, arch, ...)
  ├─ pullCode()     # libvcs clone/update 到 _sources/
  ├─ buildCode()    # 拓撲排序依賴 → 逐 target 執行
  └─ executeBuild() # 【關鍵】每個 target 丟進 docker image
                    #   yosyshq/cross-<arch>:4.0 執行 default/scripts/<name>.sh
default/
  ├─ rules/*.py     # 宣告 SourceLocation 與 Target(含依賴圖)
  ├─ scripts/*.sh   # 每個 target 的實際建置腳本
  └─ patches/       # patch + 最終套件的 `environment` 啟動腳本
scripts/package-*.sh # 收尾打包(darwin 版大量依賴 dylibbundler)
```

## 傳遞給建置腳本的環境變數(我們照抄介面)

`BUILD_OS WORK_DIR BUILD_DIR OUTPUT_DIR SRC_DIR PATCHES_DIR ARCH ARCH_BASE NPROC
SHARED_EXT INSTALL_PREFIX`(見 `src/base.py::executeBuild`)。

## 上游關鍵做法(與本 repo 的取捨)

| 上游做法 | 為何 | 本 repo 取捨 |
|---|---|---|
| 所有建置進 docker(`yosyshq/cross-<arch>`) | 跨平台交叉編譯、CI 可重現 | **native build**,離線機直接用自己的編譯器;工具鏈(bison/flex/autoconf)從 vendor 自建 |
| 建置時 clone `origin/main` | 追新 | **vendor pin tag/commit**,離線可重現 |
| nextpnr 連結套件內 libpython3 | pyconsole/腳本 | `BUILD_PYTHON=OFF`(MVP 捨 python) |
| nextpnr chipdb:bba 兩段式 — `icestorm-bba`(nextpnr export 模式產 `.bba`)→ `bbasm`(`nextpnr-bba` target)→ 正式建置 `IMPORT_BBA_FILES` | chipdb 太大,用文字 bba 中介格式 | 照抄此三段管線(ice40) |
| darwin 打包用 dylibbundler + bin/ 放 shim script | 重定位 | 我們**全靜態連結**第三方庫(boost/zlib/readline/libusb/libftdi),僅 libvvp.dylib 需 install_name_tool;不需 dylibbundler |
| `patches/environment` 啟動腳本(source 型) | PATH 重定位 | 照抄精簡版 |
| iverilog darwin 需 `-Wno-implicit-function-declaration` | 新 clang 視隱式宣告為錯 | 保留 |
| verilator 裝完 sed 修 `verilated.mk` 的絕對路徑 | 重定位 | 保留(改 sed 掉本機路徑) |

## 上游值得學的設計

1. **依賴即資料**:Target/SourceLocation 宣告式,依賴圖自動拓撲排序;`build_native` 標記
   (如 nextpnr-bba)讓部分 target 用「建置機原生」而非「目標平台」工具鏈。
2. **bba 中介格式**:chipdb 以可 diff 的文字 `.bba` 存放,建置時 bbasm 轉二進位,
   讓 repo 內不存放巨大二進位。
3. **每 target 一個 hash**(source rev + script + patches 雜湊)決定要不要重建 — 增量建置。
4. `environment` 啟動腳本的 deactivate 模式(仿 virtualenv)乾淨進出 PATH。

## 套件重定位機制(兩種路線)

- 上游 darwin:`dylibbundler` 把 dylib 收進 `lib/`,binary 搬 `libexec/`,`bin/` 放
  bash shim(計算 topdir 絕對路徑)+ `@executable_path/../lib` rpath。
- 本 repo 路線(更簡,因為無 GUI/無 python/全靜態連結):
  - 第三方庫全部 static → binary 只依賴系統庫;
  - macOS 上動態庫僅剩 iverilog 的 `libvvp.dylib`(以 `@loader_path` 相對 id 修正);
  - `bin/environment` source 後設 `PATH`;`VERILATOR_ROOT` 由環境腳本提供。
