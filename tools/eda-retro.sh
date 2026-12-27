#!/usr/bin/env bash
# tools/eda-retro.sh — session 收尾復盤 → 教訓帳本草稿(自我改進迴圈 v2 的進料;
# docs/self-improve-plan-v2.md §3 / §5 步驟 1)。預設唯讀;--write 才附加到 docs/lessons.tsv。
#
# 用法:
#   tools/eda-retro.sh [--since <git-ref>] [--write]
#     --since   盤點起點;預設 = 帳本最新一列的日期(空帳本 = 近 7 天)
#     --write   草稿附加進帳本(id 接續、status=open)後跑 lesson-lint;
#               lint 紅 = 還沒分流完,不得 commit(audit 以 --max-open 0 把關)
# 產出(逐節):
#   1. 自 since 的 commit — 每筆問一次「這個改動有沒有伴隨失效 / 新坑?」
#   2. 長跑失敗沒被發現的形態:ledger FINISH rc≠0、近 2 天沒有 EXIT 行的 log
#   3. docs/handoff.md 復盤表(「復盤」節;欄 = # / 症狀 / 根因 / 閘)逐列 → 草稿列
#      class 以關鍵詞猜(猜不到 = ?,lint E5 會擋);landing/ref 由「閘」欄解析成 repo 路徑,
#      解析不到 = landing=debt / status=open(待人補);日期取 handoff 標題日
#   4. 復發提示:草稿 root_cause 與帳本既有列逐字相同 → RECURRENCE of <id>
#      (復發列若要標 landed,landing 必須是 tool — lint E13)
# 相容性:bash 3.2 + BSD awk(regex 一律字串形;變數後緊接中文字元一律大括號)。
set -u
cd "$(dirname "$0")/.." || exit 2
LESSONS="${LESSONS:-docs/lessons.tsv}"   # 測試 / 演練可用環境變數指到副本
SINCE=""; WRITE=0
while [ $# -gt 0 ]; do
    case "$1" in
        --since) SINCE="$2"; shift 2 ;;
        --write) WRITE=1; shift ;;
        -h|--help) sed -n '2,/^set -u/p' "$0" | sed '$d'; exit 0 ;;
        *) echo "eda-retro: 未知參數 $1" >&2; exit 2 ;;
    esac
done
T=$'\t'

# ---- 起點日期(YYYY-MM-DD)----------------------------------------------------
since_date=""
if [ -n "$SINCE" ]; then
    since_date=$(git log -1 --format=%cs "$SINCE" 2>/dev/null) \
        || { echo "eda-retro: --since ${SINCE} 不是 git ref" >&2; exit 2; }
fi
if [ -z "$since_date" ] && [ -f "$LESSONS" ]; then
    since_date=$(awk -F'\t' 'NR>1 && $1 !~ /^#/ && $2 ~ /^[0-9]/ {if ($2 > m) m = $2} END{print m}' "$LESSONS")
fi
[ -z "$since_date" ] && since_date=$(date -v-7d +%F 2>/dev/null || date -d '7 days ago' +%F)
since_comp=$(printf '%s' "$since_date" | tr -d '-')

echo "== 1. 自 ${since_date}(含)的 commit — 每筆問:有沒有伴隨失效 / 新坑? =="
# --since 一律帶 T00:00:00:git 2.54(Apple Git-157)對「YYYY-MM-DD」裸日期的解讀是「當日 的現在時刻」,
# 同一日較早的 commit 全部漏掉 → 第 1 段對帳本最新一日永遠 (none)(2026-12-26 實證:9 筆 12-26 commit 漏列;
# 裸日期 → none,帶 T00:00:00 → 9 筆 = 正控 / 負控)
since_iso="${since_date}T00:00:00"
git log --since="$since_iso" --format='  %h %cs %s' | head -40
[ -z "$(git log --since="$since_iso" --format=%h 2>/dev/null)" ] && echo "  (none)"

echo "== 2. 長跑失敗沒被發現的形態 =="
if [ -f _builds/ledger.tsv ]; then
    awk -F'\t' -v c="$since_comp" 'NR>1 && $3=="FINISH" && $4!="0" && substr($1,1,8) >= c \
        {printf "  FAIL  %s %s rc=%s %s\n", $1, $2, $4, $6}' _builds/ledger.tsv | head -20
    n_bad=$(awk -F'\t' -v c="$since_comp" 'NR>1 && $3=="FINISH" && $4!="0" && substr($1,1,8) >= c' _builds/ledger.tsv | wc -l | tr -d ' ')
    [ "$n_bad" -eq 0 ] && echo "  ledger:自 ${since_date} 起沒有 rc≠0 的 FINISH"
else
    echo "  (無 _builds/ledger.tsv)"
fi
noexit=$(find _builds -maxdepth 1 -name '*.log' -mtime -2 -type f 2>/dev/null | while read -r f; do grep -q '^EXIT=' "$f" || echo "$f"; done | head -10)
if [ -n "$noexit" ]; then echo "  近 2 天無 EXIT 行的 log(舊式執行 / 還在跑 / 被殺):"; echo "$noexit" | sed 's/^/    /'; \
else echo "  近 2 天的 log 都有 EXIT 行"; fi

# ---- handoff 復盤表 → 11 欄草稿列(col1 暫放 handoff 列號;col3 = handoff:<列號>)----
# 輸出欄:fid date source symptom root_cause class landing ref status verified_on evidence
handoff_date=$(head -3 docs/handoff.md 2>/dev/null | grep -oE '20[0-9]{2}-[0-9]{2}-[0-9]{2}' | head -1)
[ -z "$handoff_date" ] && handoff_date=$(date +%F)
rows=$(awk -F'|' -v hd="$handoff_date" '
    function trim(s) { gsub(/^[ \t]+|[ \t]+$/, "", s); return s }
    function sq(s)   { gsub(/[ \t]+/, " ", s); return s }
    /^## / { in_tbl = ($0 ~ /復盤/); next }
    !in_tbl { next }
    /^\|/ {
        if ($0 ~ /^\|[ -:]*\|/) next                          # 分隔列
        fid = trim($2); sym = sq(trim($3)); rca = sq(trim($4))
        if (!match(fid, /^F?[0-9]+/)) next                      # 表頭 / 其他表(# 欄可帶「(本輪自踩)」等註記)
        fid = substr(fid, RSTART, RLENGTH)
        gate = ""; for (i = 5; i < NF; i++) gate = gate (i > 5 ? "|" : "") $i
        gate = sq(trim(gate))
        txt = tolower(sym " " rca); cls = "?"                  # 猜不到就留 ?,lint E5 擋
        if (txt ~ /引號|quote|json|語法|syntax|工具呼叫/) cls = "T"
        else if (txt ~ /限流|沒驗證|未限流|宣稱/) cls = "D"
        else if (tolower(rca) ~ /darwin|linux|平台|multiarch|路徑|bsdtar|appledouble|已知坑|tar|mktemp|grep|延伸/) cls = "K"
        else if (txt ~ /harness|verifier|閘|假綠|lint|selftest|判定|歸因|eda-resume|標成/) cls = "H"
        else if (txt ~ /狀態|重啟|繞過|resume|啟動|沒人發現|context|快照|git|還原|同步|session|工作樹|搬回/) cls = "P"
        else if (txt ~ /darwin|linux|平台|multiarch|路徑|bsdtar|appledouble|已知坑|tar|mktemp|grep|延伸/) cls = "K"
        ref = "-"; landing = "debt"                            # 解析不到 =待人補
        if (match(gate, /`[^`]+`/)) {
            tok = substr(gate, RSTART + 1, RLENGTH - 2)
            if (tok ~ /\//) { p = tok; sub(/[#:].*/, "", p); if (system("[ -e \"" p "\" ]") == 0) { ref = tok; landing = "tool" } }
            else if (tok ~ /^[A-Za-z0-9_-]+\.(sh|py|ts)$/) { if (system("[ -e \"tools/" tok "\" ]") == 0) { ref = "tools/" tok; landing = "tool" } }
            else if (tok ~ /^(seed-volume|sync-volume|verify-volume|tree)$/) { ref = "tools/tree-snapshot.sh#" tok; landing = "tool" }
            else if (tok ~ /^(local|linux|report)$/) { ref = "tools/baseline.sh#" tok; landing = "tool" }
        }
        print fid "\t" hd "\thandoff:" fid "\t" sym "\t" rca "\t" cls "\t" landing "\t" ref "\topen\t-\thandoff.md#" fid
    }' docs/handoff.md 2>/dev/null)

echo "== 3. handoff 復盤表 → 帳本草稿(status=open;人只補 class / landing)=="
if [ -z "$rows" ]; then
    echo "  (handoff.md 沒有復盤表列)"
else
    next_id=1
    [ -f "$LESSONS" ] && next_id=$(( $(awk -F'\t' '$1 ~ /^L[0-9]+$/ {sub(/^L/, "", $1); if ($1+0 > m) m = $1+0} END{print m+0}' "$LESSONS") + 1 ))
    printf '%s\n' "$rows" | while IFS="$T" read -r fid _hd src sym rca cls landing ref _st _vo ev; do
        rec=""
        if [ -f "$LESSONS" ]; then
            hit=$(awk -F'\t' -v r="$(printf '%s' "$rca" | tr 'A-Z' 'a-z')" \
                'NR>1 && $1 !~ /^#/ { x = tolower($5); gsub(/^[ \t]+|[ \t]+$/, "", x); if (x == r && x != "") print $1 }' "$LESSONS" | head -1)
            [ -n "$hit" ] && rec="   # RECURRENCE of ${hit}(標 landed 前 landing 必須是 tool)"
        fi
        printf '  DRAFT L%04d\t%s\t%s\t%s\t%s\t%s\t%s\t%s\topen\t-\t%s%s\n' \
            "$next_id" "$_hd" "$src" "$sym" "$rca" "$cls" "$landing" "$ref" "$ev" "$rec"
        next_id=$((next_id+1))
    done
    n=$(printf '%s\n' "$rows" | wc -l | tr -d ' ')
    if [ "$WRITE" -eq 1 ]; then
        [ -f "$LESSONS" ] || printf 'id\tdate\tsource\tsymptom\troot_cause\tclass\tlanding\tref\tstatus\tverified_on\tevidence\n' > "$LESSONS"
        printf '%s\n' "$rows" | awk -F'\t' -v OFS='\t' -v s="$next_id" '{ $1 = sprintf("L%04d", s + NR - 1); print }' >> "$LESSONS"
        echo "  (已寫入 ${n} 列草稿,status=open)"
        echo "== 4. 寫入後 lint(open 列 = 尚未分流;commit 前 audit 以 --max-open 0 把關)=="
        tools/lesson-lint.sh --file "$LESSONS" || true
    else
        echo "  (草稿 ${n} 列;唯讀 — 加 --write 附加進帳本)"
    fi
fi
