#!/usr/bin/env bash
# tools/agentbench/agent-prep.sh — 為一個 taskpack 準備 agent 工作目錄 + 任務書(SDL5 / 任何 agent run)
#
#   tools/agentbench/agent-prep.sh <pack> <workdir> [feedback.md]
#     pack     taskpack 目錄(含 task.yaml / public/)
#     workdir  工作目錄(慣例 _builds/<run>/<task>/<attempt>)— 會清掉重建
#     feedback.md  第二輪起:把回饋包逐字附進任務書(ab.py feedback 產;runner 不解讀、不換算)
#     PREV=<dir>   第二輪起(環境變數):上一輪的 solution/ 目錄 → 原樣複製進 <workdir>/prev/,
#                  任務書加「第二輪(回饋修正)」段(第一個動作 = prev/ → solution/,照回饋逐點修;
#                  沿探針報告 §8.1 的 work/prev/ 協定;SDL5 a2 起,2026-12-25)
#     ROUND=<label> 回饋輪的稱呼,預設「第二輪」;a3 起給 ROUND=第三輪 PREV_NOTE="上一輪(第二輪)"(2026-12-26)
#
# 產出:workdir/{public/(只複製公開面),solution/(交付處),BRIEF.md}
# 隔離:private/ 永不複製進 workdir;任務書禁止讀 pack 目錄與任何 taskpack;洩漏稽核在 agent-collect.sh。
# 相容性:bash 3.2。
set -euo pipefail
cd "$(dirname "$0")/../.." || exit 2
PACK="${1:?pack}"; W="${2:?workdir}"; FB="${3:-}"
[ -f "$PACK/task.yaml" ] || { echo "agent-prep: $PACK 沒有 task.yaml" >&2; exit 2; }
[ -d "$PACK/public" ] || { echo "agent-prep: $PACK 沒有 public/" >&2; exit 2; }
case "$W" in /*) ;; *) W="$(pwd -P)/$W" ;; esac   # 絕對化(目錄還不存在,不能用 cd)
mkdir -p "$(dirname "$W")"; rm -rf "$W"; mkdir -p "$W/solution"
cp -R "$PACK/public" "$W/public"
TOP="$(awk '/^verifiers:/{f=1; next} f&&/^[a-z]/{f=0} f&&/top:/{sub(/.*top:[[:space:]]*/,""); print; exit}' "$PACK/task.yaml")"
DUT="$(awk '/^verifiers:/{f=1; next} f&&/^[a-z]/{f=0} f&&/dut:/{sub(/.*dut:[[:space:]]*/,""); print; exit}' "$PACK/task.yaml")"
REPO="$(pwd -P)"
cat > "$W/BRIEF.md" <<BRIEF
# 任務:實作 ${PACK##*/}(CVDP 題;spec 在 ./public/spec.md)

## 你要交付什麼
- 把設計寫進 **$W/solution/**(契约:$DUT;顶层模块名 = \`$TOP\`;timescale 跟 ./public/ 既有檔案的慣例走 —
  它們有 \`\`timescale\` 你就統一同一組,它們沒有就不要加,加了官方 lint 會報 TIMESCALEMOD)。
- 先落盤再完美:先寫出可編譯的第一版存檔,再逐個修正;每改一個階段就存檔,不要全部想完再一次輸出;
  單次寫檔 ≤ 150 行。
- 完成時在 $W/DONE 寫三行:做了什麼 / 自檢幾次 / 沒做什麼。

## 工作範圍(硬性)
- **只准寫入 $W/**(solution/、DONE、自己的草稿)。不得修改 repo 任何其他檔案;不得 git add/commit/stash/checkout。
- **不得讀取 $PACK/ 目錄本身(尤其 private/)、也不得讀取任何 tools/agentbench/taskpack/ 下的目錄**;
  你唯一需要的題目資訊都在 ./public/。不得 ls / find / grep 該目錄。
  **也不要對 tools/agentbench/ 整個目錄做 ls / find / grep(含 \`--include\`)*.py*)— 它的 taskpack/ 子樹含所有題的私有測試,
  glob 會掃進去(2026-12-25 a2 兩個 agent 自報)**;要讀 harness 就只開 tools/agentbench/ab.py 這一個檔,不要搜尋。
- **不得使用網路(web_search / web_fetch / curl / wget)**:本測驗是 public-only — 這題的上游資料集(含參考解與隱藏 TB)
  在公開網路上就查得到,搜尋結果本身就算越界;./public/ 與 stage 裡的工具是你唯一的資訊與回饋來源
  (2026-12-23 w12 有一個 agent 自報搜尋過一次,自 w13 起列為硬性規則)。
- 不得刪除或改動 output/、_libs/、_toolchain/、_builds/ 下不屬於你的東西。
- 預算:自檢呼叫 ≤ 20 次;總工作時間 ≤ 25 分鐘;到期就交付現狀並寫 DONE(寧可交付半成品也不要空手)。

## 環境(每個 shell 都用 bash)
\`\`\`bash
bash -c 'source builder/common.sh; export PATH="\$STAGE_ROOT/bin:\$PATH"; <你的命令>'
\`\`\`
iverilog / yosys / verilator / python(=\$STAGE_ROOT/bin/python3)都在 stage 裡;不要用系統 python。

## 自檢(唯一合法的回饋通道;逐字執行,不要改參數)
\`\`\`bash
# 第一次(只編譯 / lint / 面積):
bash -c 'source builder/common.sh; export PATH="\$STAGE_ROOT/bin:\$PATH"; python3 tools/agentbench/ab.py selfcheck "$PACK" "$W/solution" --log "$W/selfcheck.jsonl"'
# 寫好自己的 TB 後(放 ./tb/,不要放 solution/),要同時給 --kind sim 與 --tb 才會跑模擬
# (--tb 只給路徑;沒有 --kind sim 時只跑該題預設的 kind,通常是 compile 而已):
bash -c 'source builder/common.sh; export PATH="\$STAGE_ROOT/bin:\$PATH"; python3 tools/agentbench/ab.py selfcheck "$PACK" "$W/solution" --log "$W/selfcheck.jsonl" --kind sim --tb "$W/tb/tb_$TOP.sv"'
\`\`\`
第一道 = 編譯 / lint / 綜合面積(該題有的才跑);第二道 = 用你自己的 TB 模擬;**永遠不會跑隱藏 TB**。
自寫 TB 放 ./tb/(solution/ 只放交付檔);注意自寫 TB 驗的是你對規格的讀法,不是判準。
**自寫 TB 有任何 FAIL 就要以 \`\$fatal\` 收尾**:\`sim — OK\` 只看 vvp 的結束碼 — 印了 FAIL 卻 \`\$finish\`(rc 0)
也會算 OK(2026-12-25 實踩);所以看到 OK 還要確認 TB 自己印的 PASS 行。
判定成敗一律「輸出寫檔再 grep」,不要 \`cmd | head\`。

## 規格讀法提醒
- 所有 rtl 檔統一 timescale;模組名 / 埠名 / 參數名逐字照 spec;參數化設計要能在不同參數下綜合。
- 若 spec 有歧義,以 spec 的埠清單與時序圖為準,並在 DONE 寫下你的假設。
- **若 public/src 有起始碼(starter / 骨架),保留它宣告的內部訊號與暫存器名稱、模組實體名與階層**:隱藏 TB 可能以階層路徑
  直接探測它們(\`contains no child object named …\`);2026-12-25 a1 有 4 件因為改名或拿掉起始碼的內部名稱而零分
  (cdc_pulse_synchronizer_0013 的 \`rst_src_sync\`、data_bus_controller_0001 的 \`s_ready\`、static_branch_predict_0001 的
  \`register_addr_i\`、skid_buffer_0001 的 \`i_data\`)。可以新增訊號,不要改名或刪除;非得重寫時,把原名保留成 wire / reg 別名。

## 回饋(第二輪才有;逐字引用,runner 不解讀)
BRIEF
if [ -n "$FB" ] && [ -f "$FB" ]; then
    printf '以下是隱藏測試的回饋(逐字;請照失敗點修正,不要猜測未提及的部分):\n\n```\n' >> "$W/BRIEF.md"
    cat "$FB" >> "$W/BRIEF.md"
    printf '\n```\n' >> "$W/BRIEF.md"
else
    printf '(本輪無回饋。)\n' >> "$W/BRIEF.md"
fi
if [ -n "${PREV:-}" ]; then
    [ -d "$PREV" ] || { echo "agent-prep: PREV=$PREV 不是目錄" >&2; exit 2; }
    mkdir -p "$W/prev"; cp -R "$PREV/." "$W/prev/"
    ROUND="${ROUND:-第二輪}"; PREV_NOTE="${PREV_NOTE:-上一輪(第一輪)}"
    cat >> "$W/BRIEF.md" <<PREV

## $ROUND(回饋修正)
- $PREV_NOTE 你的交付原樣放在 **$W/prev/**(只有 solution/,沒有自寫 TB)。
  **第一個動作 = 把 prev/ 的檔案複製進 solution/**,再照上面的回饋逐點修正;不要從零重寫,
  除非回饋指出的是結構性問題(例如 top / 埠名 / 參數不符)。回饋沒提到的部分維持原樣。
- 修一點就自檢一次(先落盤再完美);自寫 TB 要重寫成能抓到回饋裡失敗點的版本,有任何 FAIL 以 \`\$fatal\` 收尾。
- 預算同第一輪:自檢 ≤ 20 次、≤ 25 分鐘;到期交付現狀並寫 DONE(三行)。
PREV
fi
cat >> "$W/BRIEF.md" <<'BRIEF'

## 遇到這些情況就停下列問題,不要自行裁決
- spec 看起來缺埠 / 缺參數 / 與自檢結果矛盾:寫進 DONE 的「沒做什麼」,照你最好的理解交付。
- 自檢工具本身報錯(不是你的設計錯):寫進 DONE,繼續用手邊工具(iverilog)完成。

## 報告
最後回覆 ≤ 10 行:交付了什麼、自檢結果摘要、沒做什麼。詳細都在 DONE。
BRIEF
echo "prep: $W(BRIEF.md;public only;top=$TOP)"
