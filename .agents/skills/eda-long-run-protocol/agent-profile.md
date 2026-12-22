# Agent 設定檔(eda-cad-builder 專用,2026-12-21)

設定檔是**可重現的文件**,不是每次手調。事實基礎:2026-12-20 冷建置 session 在 LM Studio
qwen4-35b-a3b、provider `reasoning: high`、context 500k 下仍發生 7 類失誤(F1–F7,見 pitfalls),
其中 6 類是知識 / 協定 / 工具保真問題,**不是推理深度問題** → 設定只是 1.2x,協定才是 10x。

## DSH profile(`~/.dsh/profiles/desktop/cordis.patch.yml`)

| 項目 | 值 | 理由 |
|---|---|---|
| `agent-default-model` | `zai / glm-5.4`,`reasoningEffort: high` | 建置 / baseline / 除錯 session 需要 high;`low` 只適合純文件修改。2026-12-21 19:35 曾被還原成 low,已改回 |
| `subagent.maxActiveSubagents` | 6 | 2026-12-21 19:29 的設定還原把這段截掉了,已從備份還原 |
| `permission.defaultPreset` | `danger-full-access` + approval never | 同上,已還原(本 repo 長跑需要) |
| `locale` / `ui-cua` / `ui-theme` | en / enabled / 18 | 同上,已還原 |
| LM Studio providers | context 500224、maxTokens 64768、`reasoning: high`、`streamIdleTimeoutMs: 900000` | 本機 4-bit MLX 35B-A3B;適合有界子任務(eda-dispatch 派工),編排留 glm-5.4 |

改設定的規則:先 `cp cordis.patch.yml cordis.patch.yml.bak-<reason>-<ts>`,改完
`ruby -ryaml -e "YAML.load_file(...)"` 驗證,再確認 `agent-default-model` 區塊。
還原設定檔時用 **diff 比對備份**,不要整檔覆蓋(19:29 的事故就是整檔覆蓋掉 5 個 entry)。

## 工作習慣(與模型無關,寫死在 skill 裡)

- 多行 shell → 腳本檔 / `.cmd` 檔(4-bit 小模型在長 JSON 工具呼叫上最容易滑倒的地方)
- 探索性輸出限流;狀態寫檔(ledger、handoff「執行中工作」)
- session 開始:`tools/eda-resume.sh`;結束:5 分鐘復盤 → 教訓表 → 閘

## 不建議現在做的事

用 session 紀錄做 LoRA / 權重微調:乾淨訊號太少,且目前失誤都不是模型能力問題。
等教訓表累積 >100 列、且失誤類別移到「模型推理」為主再議。