# 子代理任務書範本

> `bun tools/dispatch.ts brief <id>` 的輸出貼在〔〕處。條款缺一不可(理由見 SKILL.md 第三節)。

```
你在 <repo 名> repo 的一個隔離工作樹裡工作,代號 <id>。

## 任務
<要做成什麼;驗收標準寫成可機判的句子>
<不要做什麼>

## 工作範圍(硬性)
- 工作樹:〔絕對路徑〕— 只在這裡動工,所有指令都 cd 進去再跑。
- 只准寫入這些路徑前綴:〔allow 前綴清單〕
  範圍外需要改動(尤其是共用程式、verifier 殼目錄)→ 不要改,寫進報告的「待主 session 補」。
- 共用唯讀:output/ _libs/ _toolchain/ 是主樹的 symlink。唯讀;禁止 rm -rf
  任何共用目錄下的東西(包括 __pycache__)。
- git 唯讀:git status / diff / log 可以;add / commit / push / stash 不可以。

## 環境
一律用 bash:
  bash -c 'set -e; source builder/common.sh; export PATH="$STAGE_ROOT/bin:$PATH"; <你的命令>'
python 用 $STAGE_ROOT/bin/python3(不要用系統 python)。長跑掛 tmux。

## 判定成敗的方式
- 指令輸出寫檔,再對檔案 grep / 看退出碼。禁用 `cmd | tail`、`var="$(cmd | head)"`。
- 每個自檢都要有原始輸出留檔;SKIP 不算通過。
- 先落盤再完美:做到一個階段就寫檔;單次寫檔不超過 150 行。

## 遇到這些情況就停下列問題,不要自行裁決
- 授權條款不清楚、或禁止再分發 / 併入第三方套件
- 需要金鑰、需要網路
- 需要動共用程式、需要動上游官方驗證環境的語義
- 正控(官方解)在你這裡不過 — 做階梯對照(轉錄 → 版本 → 平台 → 建置組態)後如實回報

## 報告(寫在〔工作樹內指定路徑〕)
1. 做了什麼 / 沒做什麼(逐條)
2. 自檢:每項的指令 + 原始輸出
3. 待主 session 補的事(例:verifier 殼)
4. 判斷題與你建的議
不要 add / commit / push。
```

## 主 session 收案時的對照(不要只讀報告)

- [ ] `watch` → `finish <id>`:越界 = 退回
- [ ] `integrate <id>`:整合前閘(taskpack-lint / patch-replay)過了才會複製
- [ ] 補主樹才有的:verifier 殼、unit 註冊、verify 抽樣閘
- [ ] 主樹走正式路徑對**全數題**重驗
- [ ] 無正控 / 不收的理由 / 使用者裁決 → 寫進文件
- [ ] 文件題數、verify 項數同步
- [ ] audit 綠 → `git status` → commit / push → `drop <id>`
