---
name: eda-skill-authoring
description: 在本 repo 寫 / 改 / 驗證一支 .agents/skills/<name>/SKILL.md 的標準 — front-matter 觸發契約、每條編號規則必引真實事故或 fixture 或閘、路徑與被引用 skill 必存在(tools/skill-lint.sh S1–S4 把關)、每支 skill 必附正控(照動線跑 good fixture → 閘綠)與負控(違反一條規則 → 閘紅)。觸發時機:要新增或修改任何 skill、要把教訓落成 skill 規則、寫完 skill 準備 commit 前、skill-lint 紅燈時。
---

# eda-skill-authoring — skill 的寫法與驗證(檢查器 = `tools/skill-lint.sh`)

**心智模型:skill = 帶觸發時機的規則集,每一條規則都對應一次真實事故(日期)或一個 repo 裡的 fixture / 閘;
一支 skill 沒有被「照著跑會綠、違反會紅」證明過,就只是文件。**(2026-12-21 `eda-long-run-protocol` 的 12 條規則是範本:
每條都有一個日期事故,而且都有可執行閘;`docs/pitfalls.md` 對應列)

## 鐵則(違反 = skill 變成沒人讀的文件)

1. **front-matter 是觸發契約**:第一行 `---`;`name:` 必等於目錄名;`description:` 要說「涵蓋什麼」**和** literal 的
   `觸發時機:`(何時載入這支 skill),≥ 40 字。harness 靠 description 決定要不要載入,寫不出觸發時機 = 永遠不會被用到。
   *(2026-12-22 SDL2;lint S1;`tools/skill-lint.sh`)*
2. **每條編號規則(`N. `)必須在同一行或它的縮排續行引證據**:日期 `20xx-xx-xx`、repo 路徑(`tests/…` fixture、`tools/…`)、
   或閘(閘 / gate / selftest / lint / verify)。寫不出證據的規則不是規則,是願望 — 刪掉或去 find 一個真實事故。
   *(2026-12-22:對既有 5 支 skill 重跑抓到 28 條無證據規則,逐條補上真實日期 / 路徑;lint S3;L0056)*
3. **內文提到的路徑與 skill 必須存在**:`tools/… builder/… tests/… docs/… patches/… .agents/…` 在磁碟上要在;
   反引號的 skill 名要是 `.agents/skills/<name>/` 或 `tools/<name>.sh`(樣板 `<n>` / `<name>` 與 glob 片段不算路徑)。
   *(2026-12-22;lint S2 / S4;5 支 skill 首輪 80+ 個路徑 / skill 命中,多為「tools/baseline.sh linux」這種把參數黏進路徑的寫法 — 路徑後空格再接參數)*
4. **commit 前 `tools/skill-lint.sh --file .agents/skills/<name>/SKILL.md` 必綠**;audit 對全部 skill 跑同一支 lint
   (skill 契約閘)。改了 lint 規則 → 先對全量跑一次看誤報、再做負控(壞例必紅)、SKIP 不算過。
   *(2026-12-22 SDL2;`tools/audit-offline.sh` skill 契約閘;`docs/pitfalls.md`「檢查器對既有受測物全綠,其實一列都沒檢查」)*
5. **每支 skill 必附正控與負控,寫進自己的「驗證」節**:正控 = 照「標準動線」對一個已知 good fixture 做一次 → 對應閘綠
   (例:`PROVEN_PACKS=<pack> tools/baseline.sh proven --only controls`);負控 = 在**暫存副本**故意違反一條規則 → 對應閘紅。
   沒有被實際觸發過的負控不算數。*(2026-12-22 plan v2 SDL3 驗收;`tools/proven.sh`;`tools/baseline.sh proven --selftest` 的 good→bad 對照)*
6. **領域 skill 從 repo 蒸餾,不憑記憶**:來源 = `tests/<area>/` fixture + `tools/regression.sh` 對應 suite +
   `tools/verify.sh` 對應段 + `docs/pitfalls.md` 對應節 + `git log` 的日期;skill 只**引用** fixture 路徑與判準,不複製內容。
   *(2026-12-22 plan v2 §6「fixture 是真相,skill 是動線」;`eda-rtl2gds` ← `tests/orfs` + Phase 7 gate;`eda-sim-tb` ← `tests/cocotb`、`tests/serv`)*
7. **檢查器必附 selftest,且負控要真的紅過**:`tools/skill-lint.sh --selftest` = 正控 1 + 負控 5(S1–S4 各一);
   第一版 lint 在 front-matter 結尾寫成 `exit`,本文一行都沒讀、5 支 skill 假綠 — 是負控讓它現形的。
   *(2026-12-22;L0056;`docs/pitfalls.md` 測試 / 驗證基礎設施節)*
8. **skill 要 commit**(`.agents/skills/` 是 repo 契約,各 harness 皆可讀),用 zh-TW + 英文術語,與 `docs/` 同一風格;
   標題行寫「skill 名 — 一句話」,第一段寫心智模型,然後「鐵則 → 標準動線 → 驗證 → 相關」。
   *(AGENTS.md 鐵則 6;2026-12-14 自 `.zcode/skills/` 移入 `.agents/skills/`)*
9. **領域 skill 可派給子代理,迴圈 / 共用程式類的 skill 自己寫**:skill 目錄天然隔離 — 只新增目錄時可免工作樹,
   收案以 `git status --short` 證明零越界 + 主 session 重跑 skill-lint 與兩個對照(子代理回報不是結論)。
   任務書必含:S1–S4 契約、**先 `ls` 核對過的**來源清單、正負控指令、「只准寫入這個目錄」、禁 git 操作、
   **禁無上限輸出 / 寫檔指令**(`yes > 檔`、無 `$finish` 的 TB — 2026-12-23 子代理在 repo 根寫出 197 GB 約 1 分鐘)。
   *(2026-12-23 SDL3:任務書路徑寫錯由子代理抓到、yes 檔案事故 — `docs/lessons.tsv` L0058 / L0059;`eda-dispatch` §一 / §四)*

10. **skill 內文不得含私有題識別字**(`ab.py check` = AB5 污染閘,verify 與 L1 proven 都會跑;audit 不會):
    「test bench」寫成單一英文字的通用寫法正是 rtllm / veriscope / fveval 私有 TB 的 top 名;repo 公開 fixture 的檔名 stem
    也可能撞上私有模組名 — 寫「TB / test bench(兩字)」、路徑用可展開的 glob(如 `tests/counter*_tb.v`),不用字面識別字。
    *(2026-12-23:eda-sim-tb 以 audit 綠 commit,下一次全階梯 L1 即紅、exit 4;L0064;`tools/agentbench/ab.py` check;L0021 的結構性誤報家族)*
## 標準動線

```bash
# 1 來源盤點(只讀):fixture、verify 段、regression suite、pitfalls 節、git log 日期
ls tests/<area>/; grep -nE '^# == |^echo "== ' tools/verify.sh | head -40
grep -nE '^## ' docs/pitfalls.md; git log --oneline -30 -- tests/<area> tools/verify.sh | head -30
# 2 寫 .agents/skills/<name>/SKILL.md(_front-matter + 鐵則 + 標準動線 + 驗證 + 相關)
# 3 lint(必綠)
tools/skill-lint.sh --file .agents/skills/<name>/SKILL.md
# 4 正控(動線跑 good fixture → 閘綠)與 負控(暫存副本違反一條規則 → 閘紅);兩者指令與關鍵輸出寫進「驗證」節
PROVEN_PACKS=<pack> tools/baseline.sh proven --only controls
# 5 全量 lint + audit → commit
tools/skill-lint.sh; tools/audit-offline.sh
```

## 驗證(正控 / 負控)

- **正控**:`tools/skill-lint.sh`(全量)對 `eda-long-run-protocol`、`eda-baseline`、`eda-dispatch`、`eda-bench-collect`、
  `eda-linux-docker` 全綠(2026-12-22 SDL2:5 / 5,after 補 28 條引證);`tools/skill-lint.sh --selftest` 正控 1 綠。
- **負控**:`tools/skill-lint.sh --selftest` 的 5 個壞形(name ≠ 目錄 → S1、description 無觸發時機 → S1、路徑不存在 → S2、
  編號規則無證據 → S3、引用不存在的 skill → S4)各必紅;2026-12-22 實證 6 / 6。
  對真實 skill 的負控示範:把任一規則的日期刪掉 → `tools/skill-lint.sh --file …` 報 S3 並 rc 1。

## 相關

`eda-lesson-intake`(教訓如何分流到 skill 規則)、`eda-dispatch`(把領域 skill 派給子代理的任務書與收案)、
`eda-long-run-protocol`(規則寫法的範本)。
