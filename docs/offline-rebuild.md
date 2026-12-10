# 離線重建手冊

## 前提:離線機需要什麼

| 類別 | 需求 | 說明 |
|---|---|---|
| 編譯器 | `cc` / `c++`(clang 或 gcc) | 唯一假設的外部工具鏈 |
| 建置 | GNU make、cmake ≥ 3.16、bash、tar、xz | — |
| 腳本 | python3、perl | **建置期**使用(chipdb.py、autoconf 等);不進套件 |
| 磁碟 | ~3 GB(repo + 中間產物) | `_builds` 可隨時刪 |

其餘一切 — m4、autoconf、bison、flex、gperf、pkg-config、zlib、readline、boost、
eigen、libusb、libftdi、yosys(+ABC)、nextpnr、icestorm、iverilog、verilator、
openFPGALoader — 的原始碼都在 `vendor/`,由 `tools/build.sh` 從零建出。

## 打包與重建

```bash
# 有網路的機器:確認 vendor 完整(可重跑覆蓋)
tools/vendor.sh
git commit -am "vendor refresh"

# 打包整個 repo(排除 build 中間物)
git archive --format=tar.gz -o eda-cad-builder.tar.gz HEAD
# 或直接複製工作樹(注意 .gitignore 過濾 _builds/_libs/output)

# 離線機器:
tar -xf eda-cad-builder.tar.gz && cd eda-cad-builder
tools/build.sh          # 全量建置(零網路)
tools/verify.sh         # 驗證
tools/pack.sh           # 產出 output/oss-eda-suite-<os>-<arch>.tar.xz
```

## 離線保證(稽核方式)

`tools/build.sh` 與 `builder/*.sh` 不含任何網路操作(fetch/curl/wget/git clone)。
來源全部來自 `vendor/src/`(見 `vendor/MANIFEST.txt` 的 pin 清單)。
稽核指令:

```bash
grep -rEn "curl |wget |git clone|git fetch|git pull|https?://" tools/build.sh builder/ \
  | grep -v '^\s*#' | grep -v '\.md:' && echo "發現網路操作!" || echo "OK: 零網路"
```

## 各組件建置法一覽

| 組件 | 建置系統 | 備註 |
|---|---|---|
| m4/autoconf/bison/flex/gperf/pkg-config | autotools(自帶 configure) | 裝進 `_toolchain/`,僅建置期 |
| zlib/readline/libusb | autotools | release tarball 自帶 configure |
| libftdi | cmake | 需要 `CMAKE_POLICY_VERSION_MINIMUM=3.5`(cmake 4) |
| eigen | cmake(header-only) | 同上 |
| boost | b2 | vendored 已 slim(去 doc/tests);static libs |
| icestorm | make | 只裝 icepack/iceunpack + chipdb txt |
| nextpnr-ice40 | cmake | 兩段式:`icestorm-bba`(chipdb.py 產 .bba)→ import(bbasm embed) |
| yosys(0.44) | Makefile | `config-clang`/`config-gcc`;樹內 ABC 一併建 |
| iverilog | autoconf | git tree 需要 `autoconf.sh`(gperf + autoconf) |
| verilator | autoconf | git tree 需要 `autoconf` |
| openFPGALoader | cmake | 經 pkg-config 找 vendored libusb/libftdi/zlib |

## 已知平台備註

- **macOS**:內建 bison 2.3 / m4 1.4.6 太舊 → `_toolchain` 覆蓋;clang 21 需
  `-Wno-implicit-function-declaration`(iverilog);strip 保留(符號影響小)。
- **Linux**:libusb configure 加 `--disable-udev`(離線機通常無 libudev dev)。
- **cmake 4**:拒絕舊 `cmake_minimum_required` → `cmake_old_ok()` 帶
  `-DCMAKE_POLICY_VERSION_MINIMUM=3.5`。
