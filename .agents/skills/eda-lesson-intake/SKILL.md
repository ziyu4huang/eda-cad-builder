---
name: eda-lesson-intake
description: session / phase 收尾的教訓進料迴圈 — 用 tools/eda-retro.sh 盤點 commit、ledger 失敗與 handoff 復盤表,把每一次失效寫進機讀帳本 docs/lessons.tsv 並分流到可執行落點(tool / skill / pitfall / debt),由 tools/lesson-lint.sh 與 audit 把關。觸發時機:任何 session 或 phase 收尾、踩到新坑或舊坑復發時、寫 handoff 復盤段前、準備 commit 前(教訓沒進帳本 = 下次會再踩)。
---

# eda-lesson-intake — 教訓進料:session 的失效變成可執行的落點

**心智模型:session = 燃料,分類 = 羅盤;一條教訓若沒有變成 `tools/` 的閘或修法、帶觸發時機的 skill 規則,
就只是一筆「登記的債」— 債要被量測,舊坑復發必須是 0。**(2026-12-21 的反思:reasoning 已是 high,失誤照樣發生 —
教訓只在文字裡 ≈ 1.2x,可執行閘 + 協定 ≈ 10x;`docs/handoff.md` §4、`_builds/proposals/eda-knowledge-harden-10x.html` D 節)

與其他 skill 的分工:`eda-long-run-protocol` 管過程不失控;**這支管「失控過的事不再失控」**。
上位文件:`docs/self-improve-plan-v2.md` §3(落點規則);帳本 `docs/lessons.tsv`;量測頁 `docs/baseline-metrics.md` §3。

## 鐵則(違反 = 教訓蒸發)

1. **收尾第一步跑 `tools/eda-retro.sh`(唯讀)**:它列出帳本最新一日之後的 commit(每筆問「有沒有伴隨失效 / 新坑」)、
   ledger 的 FINISH rc≠0、近兩天沒有 EXIT 行的 log、以及 `docs/handoff.md` 復盤表逐列轉成的草稿列,並對既有帳本做
   復發提示。狀態活在檔案,不活在對話 context。*(2026-12-22 SDL0;`tools/eda-retro.sh`;正控 = 對 12-21 handoff 復盤表 16 / 16 列)*
2. **`--write` 把草稿寫進 `docs/lessons.tsv`,然後逐列分流,`open` = 0 才准 commit**。草稿的 class 用關鍵詞猜、猜不到留 `?`,
   ref 解析不到就 `debt`;分流 = 人補 class / landing / 真實 ref。audit 以 `tools/lesson-lint.sh --max-open 0` 把關,
   負控實證:一列 `open` → E14 → audit EXIT=1。*(2026-12-22 SDL0;`tools/audit-offline.sh` 教訓帳本契約閘)*
3. **依責任分類,只硬化「我們的責任」**:H harness / 儀器、K 知識(已知坑、單平台假設)、P 協定(狀態遺失、繞過入口)、
   T 工具保真(引號、格式)、D 紀律(未限流、沒驗就宣稱)、A agent 能力(真題失敗 → 歸 SL5,不在此硬化)。
   `harness-error > 0` 的 run 不得宣稱能力分數。*(2026-12-14 v1 §2;`docs/self-improve-plan-v1.md`;五桶 `class` 欄)*
4. **落點優先序 tool > skill > pitfall > debt**:能機判的就寫成 `tools/` 的閘或修法(必附負控);要靠人記得時機的寫成
   skill 規則(必帶觸發時機);pitfall(純文字)只准給無法機判的教訓;debt 必須寫理由與承接的 phase。
   **同一 root_cause 復發時,復發列若要標 landed,landing 必須是 tool**(lint E13)— 文字再寫一次 = 沒處理。
   *(2026-12-22:#291「bash 3.2 多位元組變數名」兩次寫成 pitfall 仍復發,第三 次 升級為 `tools/lesson-lint.sh --selftest` 走過的程式路徑才停;L0045→L0046、L0047 #214)*
5. **復發時 root_cause 欄逐字重用**:E13 靠正規化後的 root_cause 精確比對(BSD awk 對多位元組字元類別不可靠,不做模糊比對);
   `eda-retro.sh` 的復發提示也是精確比對 — handoff 復盤表的根因欄寫太略就不會提示。*(2026-12-22 SDL0;L0019→L0020、L0030→L0043)*
6. **新坑當場進 `docs/pitfalls.md`,每列附閘名與 verified-on(darwin / linux)**:表列三欄 = 症狀 → 根因 → 修法;
   「有閘 / 工具的列占比」是量測指標(SDL0 前 49 / 258 = 19%)。*(2026-12-21 10x 提案 C 節;`docs/baseline-metrics.md` §3.3)*
7. **帳本只能增不能減**:就地改寫一律「暫存檔 → 列數 / diff 比對 → 才覆蓋」;audit 以 HEAD 版列數為下限
   (`tools/lesson-lint.sh --min-rows`,E15)— 0 列帳本曾經 lint 綠。*(2026-12-22:一行 `awk 'NR==FNR{next}'` 單檔全略過 → 清空帳本;L0048)*
8. **檢查器自己也要被檢查**:新閘 / 新 lint 必附 selftest(正控 + 負控),負控要被實際觸發過才算數;
   對既有受測物「全綠」先懷疑檢查器沒讀到東西。*(2026-12-22:skill-lint 在 front-matter 處 `exit`,5 支 skill 假綠,負控 6 / 6 修好後才抓到 28 條無證據規則;L0056)*
9. **每一輪迭代入帳**:`docs/baseline-metrics.md` §3.2(pitfalls 流量與舊坑復發)、§3.3(知識形態指標)、§6(迭代日誌);
   `docs/handoff.md` §4 復盤表改由本 skill 的產物(`docs/lessons.tsv` 列)餵養。*(2026-12-22 SDL0–SDL2;`docs/baseline-metrics.md`)*

## 標準動線

```bash
tools/eda-resume.sh                                  # 0 唯讀;有工作在跑就只追蹤(exit 3)
tools/eda-retro.sh                                   # 1 盤點 → 草稿(唯讀)
tools/eda-retro.sh --write                           # 2 草稿進帳本(status=open;id 接續)
#    3 逐列分流:補 class / landing / ref / verified_on;復發列 root_cause 逐字重用
tools/lesson-lint.sh --max-open 0 --min-rows "$(git show HEAD:docs/lessons.tsv | grep -cE '^L[0-9]{4}')"   # 4 紅 = 還沒分流完
#    5 新坑寫 docs/pitfalls.md(附閘名 + verified-on);升級的 tool 必附負控
tools/audit-offline.sh                               # 6 教訓帳本契約閘(audit 內)
#    7 baseline-metrics §3.2 / §3.3 / §6 + handoff §4 → commit
```

帳本欄位與規則 E1–E15 的權威定義 = `tools/lesson-lint.sh` 檔頭;進料草稿的產生規則 = `tools/eda-retro.sh` 檔頭。

## 驗證(正控 / 負控)

- **正控**:`tools/eda-retro.sh` 對目前的 `docs/handoff.md` 復盤表產生草稿列(2026-12-22:16 / 16 列、class 猜中 15 / 16,
  1 列留 `?` 由人補);`tools/lesson-lint.sh --max-open 0 --min-rows <HEAD 列數>` 綠。
- **負控**:`printf 'L9999\t…\topen\t…\n' >> docs/lessons.tsv` 後 `tools/lesson-lint.sh --max-open 0` 必紅(E14),
  audit `FAIL: 教訓帳本契約`;把一列復發列改成 `landing=skill status=landed` 必紅(E13);把帳本截短必紅(E15)。
  (2026-12-22 三者皆實證;`_builds/audit-sdl0-negctl.log`、`_builds/audit-e15-negctl-*.log`)

## 相關

`eda-long-run-protocol`(長跑與 resume 的硬協定;本 skill 接在它的「收尾」步驟之後)、
`eda-skill-authoring`(教訓要落成 skill 規則時的寫法與驗證)、
`eda-baseline`(三層驗證階梯與 baseline 入帳)。
