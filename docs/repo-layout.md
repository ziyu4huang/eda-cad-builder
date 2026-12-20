# repo-layout — repo 體積、拆分模型與減肥計畫

> 體積數字是 **2026-12-12 快照**(darwin arm64,commit `4cae16466`)。
> 重測指令附於各節;每次 slim/squash 後更新本表。

## 1. 量測基線(2026-12-12)

| 指標 | 數值 |
|---|---|
| commits / in-pack 物件 | 55 / 175,645(B1 後) |
| `.git` 總計 | 552 MiB(pack 519.41 MiB — **歷史 closure 口徑**) |
| HEAD 樹快照 | 171,837 檔(B0+B1 後);樹快照 fresh pack = **352.53 MiB** |
| 同口徑 B1 前 | 494.88 MiB → **B1 真實 packed 收益 −142.35 MiB(−29%)** |
| **squash 收益(現刻)** | 現行 pack ~525 → 樹快照 352.5 = **−172 MiB(−33%)**,已超 G0 門檻 |
| vendor/src 佔比 | packed 99.9%(非 vendor tracked 檔僅 247 個) |
| working tree | vendor 2.6G→2.35G(B1 後);gitignored:`output` 1.4G、`_builds` 14G、`_libs` 716M、`_toolchain` 117M |

⚠️ **量法陷阱**(詳見 pitfalls「repo 佈局/clone 端」):`echo HEAD | git pack-objects
--revs` 走的是**歷史 closure**(所有祖先 commit 的樹都可達)≈ 全史 pack,不是
squash 上限 — 刪掉的 blob 經舊 commit 永遠在集合裡。正確量法:

```bash
git count-objects -vH
git ls-tree -r -t HEAD | awk '{print $3}' | sort -u \
  | git pack-objects --delta-base-offset /tmp/squash-sim   # 樹快照 pack = squash 終點
git rev-list --objects HEAD | git cat-file --batch-check='%(objectname) %(objecttype) %(objectsize:disk) %(rest)' \
  | awk '$2=="blob" && $4 ~ /^vendor\/src\// {split($4,p,"/"); sum[p[3]]+=$3}
         END {for(c in sum) printf "%10.2f MiB  %s\n", sum[c]/1048576, c}' | sort -rn
```

## 2. G0 判決(2026-12-12 修正版):squash 照做,但排在 slim 之後

> 初版判決「squash 只省 0.7%、跳過」係**量法錯誤**(`--revs` 法量到歷史 closure,
> 不是樹快照)—— 已修正;正確數字見 §1。以下為修正後結論。

樹快照口徑:squash(重用 HEAD tree 成單 root)在 B1 後即值 **525 → 352 MiB(−33%)**,
遠超 G0 門檻(省 <150 MiB 或 <15% 即跳過)。歷史重寫只有一次機會,B2/B3 還會再降
HEAD 樹,故順序定為:**B1-B3 slim 兩平台全綠 → 重測樹快照 pack → 執行附錄 A 一次兌現**。

**減肥三槓桿(依收益排序):**

1. **樹 slim(B0-B3)**:B1 已 −142 MiB(樹快照口徑);B2/B3 再降,同時縮工作樹
   (checkout/ archive/index 都變快)。
2. **squash 兌現到 clone**:slim 的 packed 收益被歷史抓著,clone 不變 —
   附錄 A 一次性兌現(⑤ 已授權;force-push 前有使用者確認閘)。
3. **clone 端**:partial clone(`git clone --filter=blob:none`)+ sparse-checkout —
   歷史不動、零風險(§3);squash 後此槓桿照樣疊加。
4. **PDK 外置原則**:真實 PDK(sky130/gf180 級,數百 MB 起)實體不進 core git;
   以 `data` 類別 pin URL+sha256,由 `tools/` 產生器取回(見 docs/pdk-evaluation.md)。

## 3. clone 端減肥:partial clone + sparse-checkout

歷史不重寫的前提下,clone 端用 GitHub 原生機制壓首次下載(packed 口徑,現樹估計;
slim 落地後這些數字會跟著降):

| profile | 首次下載(估) |
|---|---|
| synth(共用底) | ~159 MiB |
| fpga | ~175 MiB |
| sim | ~195 MiB |
| formal | ~214 MiB |
| asic | ~359 MiB |
| hls | ~438 MiB |
| (全量,= 現況 clone) | ~521 MiB |

```bash
git clone --filter=blob:none --no-checkout git@github.com:ziyu4huang/eda-cad-builder.git
cd eda-cad-builder
git sparse-checkout init --cone
git sparse-checkout set tools builder patches tests docs \
    vendor/src/yosys vendor/src/icestorm vendor/src/nextpnr   # 依 profile 挑
git checkout main
git count-objects -vH   # 看實際下載量
```

各 profile 該 checkout 哪些 `vendor/src/<name>`,以 `tools/build.sh --list-sources
GROUP=<g>` 的輸出為準(P3a 落地後接線產生完整食譜表)。

**sparse 樹的行為差異**(詳見 pitfalls「repo 佈局/clone 端」):
`tools/baseline.sh local` 直接拒跑;`tools/audit-offline.sh` 對未 checkout 來源記
SKIP 並標明未檢查數;`git archive`/`git diff` 讀缺失 blob 會觸發 lazy fetch。
Linux 斷網全測一律用全量 hydrate 樹(或 `tools/pack.sh` tarball)。

## 4. 拆分模型:凍結帶 vs 活躍帶

依賴樹上唯一乾淨的斷點:

| 單元 | 內容 | 規模 |
|---|---|---|
| **A 凍結帶** | L1 自舉(toolchain→cmake)+ L2 基礎庫(→CPython)+ L3 域依賴(boost/abseil→protobuf→ortools…)+ SMT 鏈(gmp/mpfr/z3/yices/boolector/bitwuzla)+ pypkgs | 35 組件 / 65 來源 |
| **B 活躍帶** | L4 五條產品線(yosys、nextpnr×2、icestorm/prjtrellis、opensta→openroad、iverilog/verilator/ngspice、sby/eqy/mcy、xls)+ openfpgaloader | 16 組件 / 21 來源 |
| **D 資料** | serv 快照、asap7-pnr-fixture(+未來真實 PDK) | 2 快取 |
| **H 驗收** | tools/ harness、tests/ fixtures、docs | — |

**介面契約 = 四棵樹**:`output/stage`、`_libs`、`_toolchain`、`_builds`
(nextpnr-ice40 讀 `_builds/icestorm-bba/bba-files`;pack.sh 目前只包 stage,
補齊見 P6 `tools/pack-base.sh`)。另有來源級介面:xls 讀 `vendor/src/ortools` 的
`math_opt/parameters.proto`;z3 讀 spdlog 的 bundled fmt 標頭;cadical 讀 bitwuzla
packagefiles — 拆分時這些屬「B→A 的來源依賴」,真拆後由 A repo 全量供給。

凍結帶目前**不是** build 前綴(z3/yices/boolector/bitwuzla/boringssl/pypkgs 排在
icestorm…openroad 之後;已驗證 6 個都不讀產品線產物,可重排)— 重排後
`STAGE=frozen` 才是 A 單元的輸出邊界(P3b)。

**真拆觸發條件**(滿足任一才考慮):`.git` 再膨脹 >1.5×、出現第二個獨立消費者、
sky130 級 PDK 要進 repo、多人協作需求。遷移步驟於 P6 落文件。

**單元邊界實作(P6)**:`builder/components.tsv` 的 `unit` 欄(A 凍結 35 / B 活躍 16)
+ `tools/build.sh --check-units`(每個 tracked path 恰屬一 unit;A=95,977 /
B=42,006 / D=229 / H=138 @2026-12-12,由 audit 執行)。
D 資料單元 = `vendor/src/serv`、`vendor/src/asap7-pnr-fixture`、
`tools/make_asap7_pnr_fixture.sh`(真實 PDK 進來時歸 D)。

**真拆遷移步驟**(觸發條件滿足時):
1. A repo 建內容 = 凍結帶 builder + 來源 + `tools/pack-base.sh` 與其依賴
   (`builder/components.tsv` 拆成兩份或共用;common.sh 兩邊都要)
2. B repo = 其餘(builder 活躍帶 + tests + tools harness + docs)
3. 介面契約 = `tools/pack-base.sh` 產物(現行即可演練:`STAGE=frozen tools/build.sh`
   → `tools/pack-base.sh` → 消費樹 `git archive` + 解 tar → `START=icestorm
   tools/build.sh` → verify 61/61)
4. B repo 的 CI 用 `plan-tests.sh` 矩陣;A repo 打 tag 後近乎凍結

## 5. CI 分工(③ 已拍板)

hosted runner 磁碟撐不住全量建置(`_builds` 實測 14G,全量 ~20 GB):
hosted 只跑秒/分鐘級閘(`plan-tests.sh --selftest`、`build.sh --check`、
`--check-units`、`audit-offline.sh`、腳本語法檢查);兩平台全量續走本機 +
OrbStack(`tools/baseline.sh local` / `linux`)。

**變更 → 測試矩陣**(真相 = `tools/plan-tests.sh --diff`,行為由 `--selftest`
黃金案例釘死;下表僅轉錄,勿手改):

| 變更路徑 | 建置 | regression |
|---|---|---|
| `builder/common.sh`、`tools/build.sh`、`builder/components.tsv`、`tools/test-linux-docker.sh` | **FULL** | all |
| `builder/<comp>.sh`、`vendor/src/<src>/**`、`patches/*.patch` | GROUP 閉包(向下 deps ∪ 向上反向消費者;z3 改 → 連結它的 xls 一併重編)| 命中 SUITE_NEEDS 的 suites |
| `builder/xls-cmake/**`、`tools/xls_*`、`tools/gen_xls_cmake.py` | GROUP=xls 閉包 | xls/* 相關 |
| `tests/pnr/**` | NONE | e2e/serv-pnr、xls/synth-pnr、xls/gds |
| `tests/serv/**` | NONE | e2e/serv-ecp5、e2e/serv-pnr、sby/serv_alu-yices |
| 其他 `tests/**`、`tools/xls2gds.sh`、`tools/def2gds.py` | NONE | none(verify gate 手動挑)|
| harness 腳本自身(verify/regression/baseline/audit/pack) | NONE | none(跑該腳本自身)|
| `docs/**`、`README.md`、`AGENTS.md`、`.agents/**`(agent skill) | NONE | none |
| 未知路徑 | **FULL**(保守)| all |


## 6. 附錄 A:squash 安全程序(⑤ 重開時才執行)

> 前提:B1-B3 slim 已兩平台綠、G0 重測超門檻、**所有併發 session 凍結 push**。
> 每一步都可中止;force-push 前必須使用者最終確認(公開 repo,不可逆)。

```bash
# 1) 備份(repo 外 + repo 內 ref 各一份)
git bundle create ~/eda-pre-squash-$(date +%Y%m%d).bundle --all
git update-ref refs/archive/pre-squash HEAD

# 2) squash:commit-tree 重用 HEAD tree(勿用 orphan + add -A — gitignore-swallow 前例)
new=$(git commit-tree HEAD^{tree} -m "oss-eda-suite monorepo baseline (squashed from $(git rev-parse --short HEAD))")
git update-ref refs/heads/main "$new"   # 工作樹不動,只換 ref

# 3) 驗證:新舊樹全等(重用 tree object,by construction 必空)+ 全綠
git diff refs/archive/pre-squash main --stat   # 必須空輸出
tools/verify.sh && tools/audit-offline.sh

# 4) baseline doc git 欄善後(report 以「doc sha 是 HEAD 祖先」判新鮮度;
#    squash 後舊 sha 不再是祖先)→ 重產兩份 baseline doc 或 sed 更新 git 欄
#    (格式支援括號註記,可標 pre-squash sha)

# 5) 清歷史 + gc(確認 3) 全綠後才做)
git update-ref -d refs/archive/pre-squash
git reflog expire --expire=now --all && git gc --prune=now

# 6) force push(使用者最終確認閘)
git push --force-with-lease origin main
# 注意:其他人的既有 clone 之後 fetch 會 non-fast-forward,需重新 clone
```

## 7. 變更紀錄

- 2026-12-12 初版:量測基線、G0 判決(squash 跳過)、拆分模型、squash 附錄。
  文件漂移修正 5 項(MVP 60→88 來源、README cmake 前置、icestorm icebox 註解、
  boost slim 註解、offline-rebuild 磁碟量)。
- 2026-12-12 PC:clone 端減肥節(§3,partial clone + sparse-checkout;
  audit/baseline 的 sparse 感知落地)。
- 2026-12-12 B1 後修正:**G0 判決反轉**(初版 `--revs` 量法 = 歷史 closure 而非
  樹快照,誤判 squash 無益)。樹快照口徑:B1 = −142 MiB(495→353),squash 即值
  −172 MiB;順序維持 slim→squash 一次兌現。量法陷阱進 pitfalls。
