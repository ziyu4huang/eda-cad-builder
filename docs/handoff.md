# 交接文件 — 2026-12-17(ADB 計分面補完輪:FFTW + 平台閘)

> 給下一位接手的人 / agent。先讀這份,再讀 [AGENTS.md](../AGENTS.md) 與
> [docs/todo.md](todo.md) §G。這裡的每個數字都標了權威出處;文件與程式碼衝突時以程式碼與
> `git log` 為準。本檔每次交接整份覆寫(不累積歷史版)。

## 1. 一句話現況

ADB 全量 **50/50** 收錄(47 題跨平台 + 3 題 `platforms: [linux]` 只在 Linux 計分);ngspice 的
`fft` 改走 vendored FFTW 3.3.11(對齊官方 verifier image 的組態);harness 新增平台閘;
verify 從 100 項增到 **102 項**,兩平台全綠。主體 commit = `cfdcba8da`;兩份 baseline doc、
帳本列與本檔在其後一個 commit。

## 2. 本輪交付

| 項目 | 結果 | 關鍵檔案 |
|---|---|---|
| FFTW vendoring | 3.3.11 release tarball(34 MB / 4885 檔;**GPL-2.0-or-later**);不可 slim — `AC_CONFIG_FILES` 列了 `tests/` `doc/` `mpi/`,刪了 make 會炸 | `vendor/src/fftw/`、`tools/vendor.sh`、`vendor/MANIFEST.txt` |
| fftw builder | 靜態庫 → `_libs/fftw`;建後檢查 `fftw3.h`、`libfftw3.a` 與 4 個入口符號 | `builder/fftw.sh`、`builder/components.tsv`(fftw = libs / unit A;ngspice deps 加 fftw)|
| ngspice 組態 | `--with-fftw3`(上游預設 yes)+ `CPPFLAGS/LDFLAGS` 指 `_libs/fftw` + `LIBS=-lm`;建後兩道檢查(`config.h` 的 `HAVE_LIBFFTW3`、binary 的 `fftw_execute` 符號) | `builder/ngspice.sh` |
| 平台閘 | `task.yaml` 可選 `platforms:`;非支援平台的 verify / run / sweep → SKIP(class `platform`、rc 3),verifier 與 agent 都不跑、不計分;report / diff / feedback 同步處理;`--allow-platform`(或 `AB_ALLOW_PLATFORM=1`)強制照常評分 | `tools/agentbench/ab.py` |
| ADB 50/50 | gilbert-cell-mixer 回收(官方解 7/7,確定性檢查與官方 reference 逐位數相同);3 題平台數值敏感題改標 `platforms: [linux]`(`PLATFORM_ONLY` 表載證據);`DYNAMIC_REJECT` 清空 | `tools/agentbench/adb_transcribe.py`、`tools/make_adb_taskpack.sh`、`tools/agentbench/taskpack/adb/` |
| 產生器自檢(平台限定題) | 本機非支援平台:預設必 SKIP、`--allow-platform` 後正控必仍 FAIL(還過 = 限定過期 → 除名並 exit 1)、負控必 FAIL;本機為支援平台:走一般雙向自檢 | `tools/make_adb_taskpack.sh --selftest` |
| verify gate ×2 | 「ngspice fft 走 FFTW」對拍(1 V 正弦:峰值 0.99–1.01、10–100 MHz 洩漏 < 2e-4);「task.yaml 平台閘」(預設 SKIP rc 3、強制評分 → 正控 FAIL) | `tools/verify.sh` |
| build.sh | 選擇橫幅改印**實際會跑**的組件數(舊版印總數,看起來像 `ONLY=` 被忽略);空選擇 → die | `tools/build.sh` |
| 文件 / skill | pitfalls +4;skill 補「平台限定題」「選配驗證」兩種模式與兩種表的去處 | `docs/pitfalls.md`、`.agents/skills/eda-bench-collect/SKILL.md` |

## 3. 驗證證據(皆對最終程式碼與最終 ngspice binary;log 在 `_builds/`,gitignored 但恆存)

| 檢查 | darwin arm64 | linux arm64(斷網容器,`BUILD_NPROC=9` 全量乾淨建置) | log |
|---|---|---|---|
| `tools/verify.sh` | 102 / 0 / 0 | 102 / 0 / 0 | `baseline-work/verify.out`、`baseline-linux-cfdcba8da.log` |
| `tools/regression.sh` | 64 PASS / 0 FAIL / 2 SKIP;與 commit 版零差 | 66 PASS / 0 FAIL / 0 SKIP;與 commit 版零差 | `baseline-work/regression.out`、`baseline-linux-cfdcba8da.log` |
| `tools/audit-offline.sh` | PASS | PASS | `baseline-work/audit.log`、`baseline-linux-cfdcba8da.log` |
| ADB 雙向自檢(50 題) | 一般題正控 **47/47**、負控 **47/47**;平台限定題 3 = 預設 SKIP、強制評分正控仍 FAIL、負控 FAIL | 一般題正控 **50/50**、負控 **50/50**(3 題平台限定題在 Linux 正常計分;平台略過 0) | `adb-selftest-darwin-cfdcba8da.log`、`adb-linux-all-cfdcba8da.log` |
| `agentbench.sh selftest` | 十七斷言 PASS(verify gate 內) | 同(verify gate 內) | `baseline-work/verify.out` |
| `ab.py check`(私有識別字不得進 skill) | 864 pack / 708 識別字零外洩 | — | — |
| 產生器 `--check`(byte-identical) | ADB 0 mismatch | — | — |
| build / audit / `--check-units` | PASS(59 組件;101 來源雙向一致) | PASS | `audit-precommit.log` |

## 4. 接手前一定要知道的六件事

1. **ngspice binary 現在帶 GPL 面。** fftw 是 GPL-2.0-or-later,靜態連進
   `output/stage/bin/ngspice` → 這個 binary(以及 `pack.sh` 打出來的 stage tarball)以 GPL 面
   發佈;ngspice 本身是 BSD / GPL 雙授權。內部使用沒問題;對外散佈產物時要意識到。要拿掉 GPL 面 =
   `builder/components.tsv` 去掉 ngspice 的 `fftw` dep + `builder/ngspice.sh` 拿掉 fftw 相關行 —
   但頻譜題會重新變成不可比,verify gate「ngspice fft 走 FFTW」會紅、mixer 題要回到拒收表。
2. **平台限定題的計分語義。** macOS 上 `ab.py verify/run/sweep` 對那 3 題回 SKIP(rc 3),
   report 印「另 3 題平台略過,不計分」;分數檔必須寫明平台與計分題數(macOS 47 / Linux 50)。
   **不要拿 `--allow-platform` 的結果當分數** — macOS 上官方參考解自己都過不了邊際檢查。
   什麼時候該除名:非支援平台強制評分開始 PASS → 自檢印「平台限定過期」並 exit 1,把題目從
   `PLATFORM_ONLY` 拿掉。
3. **選配要驗「真的開了」。** configure 偵測不到選配函式庫時**靜默退回內建實作**,建置全綠、
   指令能跑,只有數字差(內建 FFT 對 1 V 正弦峰值低估 8%)。三道檢查:組態結果檔 → binary 符號
   → verify gate 對拍已知數字。兩個附帶事實:macOS `nm` 的符號帶前導底線;Linux 上靜態連
   `libfftw3.a` 必須帶 `-lm`(`undefined reference to log`,2026-12-17 容器內實測),所以
   ngspice 的 configure 要給 `LIBS=-lm`,否則 `AC_CHECK_LIB` 失敗 → 又是靜默退回。
4. **ADB 內容授權 = CC-BY-NC-4.0**(商業使用需書面許可;代碼 Apache-2.0)。每個 pack 的
   `NOTICE.md` 都載明。這個 family 不進商用部署面。
5. **verifier / 判定層 / 工具鏈 binary 一改,先前的自檢結果作廢。** 本輪 ngspice 重連 FFTW 之後,
   兩平台 50 題全部重掃(§3),沒有沿用上一輪的 46/46。
6. **產物不得含本機絕對路徑。** push 前 `git grep -n '/Users/' origin/main..HEAD`。
   (`vendor/src/*` 的上游產物與被追蹤的 `results.xml` 仍有舊的絕對路徑,屬既有狀態,未處理。)

## 5. 待辦(建議順序)與待決策

| # | 項目 | 說明 | 狀態 |
|---|---|---|---|
| 0a | SL5-b ② 已實跑(2026-12-19,未 commit)| toolloop-2:`variant` max → high、並發 ≤ 4,同 14 個 FAIL 題 **4 / 14**、63 題面 **53 / 63**、45 分口徑 1 / 14;token ×9.6、`length` 7 次復發;詳 [agentbench-glm54-probe.md](agentbench-glm54-probe.md) §10、[todo.md](todo.md) §F SL5-b ④ | 已跑完,文件已寫 |
| 1 | ADB agent 面實跑 | 50 題(Linux 全計分;macOS 47 題 + 3 SKIP);官方時限 2h/題,runner 預算另訂 | 未開始 |
| 2 | 全量自檢進週期性流程 | `make_*_taskpack.sh --selftest` 目前各平台手動掛 tmux 跑;Linux 端只有 verify gate 抽樣。候選做法:併進 `tools/baseline.sh` 的 regression 之後,或另立 tmux 腳本 | 未開始 |
| 3 | agent 端 selfcheck 加 `struct` kind | pack 的 `public/opt-analog-arena/` 已有官方 checker,可讓 agent 自跑結構閘 | 未開始 |
| 4 | ④ PlaceReasoner-Bench 16 題 | 需 Nangate45 platform external repo + macro-placement verifier,多日工程 | 只完成前置盤點(`docs/todo.md` §G) |
| 5 | ⑤ AnalogLayoutWorld / ICLayout-Bench | 快取已在 `vendor/src/*-fixture/`;需新建 layout verifier | 只完成前置盤點 |
| 6 | pack / stage 對外散佈前的授權標示 | ngspice binary 帶 GPL 面(§4 第 1 點);`pack.sh` 產物若要外送,先補授權聲明 | 待你決定 |

## 6. 環境狀態與如何重現

- **工作樹**:`git status` 應只剩 ` M results.xml`(cocotb 每次跑會重生,**不 commit**)。
- **背景**:無殘留 tmux session、無殘留 docker 容器。
- **Linux 標準 volume `eda-linux-u22gcc13`**:樹已同步到 `cfdcba8da` 且建置完成。臨時在容器內
  跑 `ab.py` 要帶 `LD_LIBRARY_PATH=/work/output/stage/lib`,否則 stage python 載不起來、看起來像
  全部 0 秒 FAIL。
- **Linux 全測一律帶 `BUILD_NPROC=9`**:標準 `-j18` 會撞 OrbStack VM 的 15.66 GiB 上限
  (`docs/pitfalls.md`);本輪第一次啟動沒帶,兩分鐘內發現重開。

  ```bash
  tmux new-session -d -s eda-baseline-linux "bash -c 'cd <repo> && \
    { BUILD_NPROC=9 tools/baseline.sh linux >> _builds/baseline-linux.log 2>&1; \
      echo \"EXIT=\$?\" >> _builds/baseline-linux.log; }'"
  ```

- **重現 ADB 雙向自檢**(darwin 約 55 分鐘、Linux 約半小時,掛 tmux):

  ```bash
  tmux new-session -d -s eda-adb-self "bash -c 'cd \$(git rev-parse --show-toplevel) && \
    { bash tools/make_adb_taskpack.sh --selftest >> _builds/adb-selftest.log 2>&1; \
      echo \"EXIT=\$?\" >> _builds/adb-selftest.log; }'"
  ```

  Linux 端:`docker run --rm --network none -v eda-linux-u22gcc13:/work -w /work \
  oss-eda-ubuntu-prereq-u22gcc13:1 bash -c 'export PATH=/work/output/stage/bin:$PATH \
  LD_LIBRARY_PATH=/work/output/stage/lib; bash tools/make_adb_taskpack.sh --selftest'`。
- **改了轉錄器 / verifier / 判定層 / ngspice 之後**:`--check`(換一個 cwd 再跑一次)→ `--selftest`
  → 兩平台全量自檢 → 兩平台 `tools/verify.sh`。細節照 AGENTS.md 動線 F 與 skill。
- **長跑一律掛 tmux**(log + `EXIT=` 行),不要用 agent session 的背景 job。

## 7. 檔案導覽(本輪新增或重點)

| 路徑 | 用途 |
|---|---|
| `builder/fftw.sh`、`vendor/src/fftw/` | FFTW 3.3.11 靜態庫(ngspice `fft` 後端) |
| `builder/ngspice.sh` | `--with-fftw3` 組態 + 兩道「真的開了」檢查 |
| `tools/agentbench/ab.py` | 平台閘:`platform_block`、`SKIP_CLASS`、`RC_SKIP`、`--allow-platform` |
| `tools/agentbench/adb_transcribe.py` | `PLATFORM_ONLY` 表(平台限定題 + 證據)、`DYNAMIC_REJECT`(目前空)、36 條 S0 斷言 |
| `tools/make_adb_taskpack.sh` | 產生器驅動;平台限定題的兩模式自檢 |
| `tools/agentbench/verifiers/adb/judge.py` | ADB 判定層;`--selfcheck` 10 條斷言 |
| `tools/verify.sh` | 新閘:「ngspice fft 走 FFTW」、「task.yaml 平台閘」 |
| `.agents/skills/eda-bench-collect/SKILL.md` | 收題動線、三層自檢、踩坑表、回饋邊界、正控失敗鑑別階梯、兩種表的去處 |
