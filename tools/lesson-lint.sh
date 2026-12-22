#!/usr/bin/env bash
# tools/lesson-lint.sh — 教訓帳本(docs/lessons.tsv)契約檢查 + 負控自檢
#
# 帳本 = 自我改進迴圈 v2 的進料(docs/self-improve-plan-v2.md §3 / SDL0):
# 每一列 = 一次失效 → 落點(landing)。文字提醒會漏,lint 不會 — 這支 lint 就是
# 「教訓不得只停在文字」那條規則的可執行形態。
#
# 欄位(tab 分隔,11 欄):
#   id          L<4 位數>,唯一
#   date        YYYY-MM-DD(失效發生日)
#   source      出處:v1:F3 / handoff:F5 / pitfalls:190 / session:2026-12-22 / tl4 …
#   symptom     症狀(一句)
#   root_cause  根因(一句;**同一根因復發時請逐字重用本欄**,E13 靠它偵測)
#   class       H harness/儀器 · K 知識 · P 協定 · T 工具保真 · D 紀律 · A agent 能力
#   landing     tool(可執行:tools/ builder/ 的閘或修法)· skill(帶觸發時機的規則)
#               · pitfall(純文字,只准給「與平台 / 流程無關、無法機判」的教訓)
#               · debt(登記的債:待裁決 / 待跨 phase 重構 / runner 端不入 repo)
#   ref         landing 的實體:tool / skill / pitfall = repo 相對路徑(可加 #錨點,
#               檔必須存在);debt = `-` 或待裁決處路徑
#   status      landed(已落實且驗過)· debt(登記的債,evidence 必寫理由)·
#               open(復盤草稿,尚未分流 — **commit 前必須是 0**)
#   verified_on landed 的驗證平台:darwin / linux / darwin,linux(與平台無關的
#               教訓填事發平台);其他 status 填 `-`
#   evidence    證據指針(commit / log / 文件節);debt 必填理由或待裁決處
#
# 用法:
#   tools/lesson-lint.sh [--file <tsv>] [--max-open N] [--min-rows N]   # 檢查;預設 docs/lessons.tsv
#   tools/lesson-lint.sh --selftest                       # 正控 1 + 負控 11(秒級;audit 閘)
# 規則:
#   E1  表頭必為上述 11 欄          E8  status ∈ landed/open/debt
#   E2  每列 11 欄                  E9  landed 必有 verified_on(darwin / linux 組合)
#   E3  id 格式 + 唯一              E10 debt 必有 evidence(理由)
#   E4  日期格式                    E11 landing≠debt → ref 為 repo 相對路徑且檔存在
#   E5  class ∈ H/K/P/T/D/A         E12 landed 不可搭配 landing=debt
#   E6  landing ∈ tool/skill/pitfall/debt   E13 同一 root_cause 已 landed 過,復發列若標
#   E7  landing≠debt 必有 ref            landed 必須是 tool(文字再寫一次 = 沒處理)
#   E14 open 列數 > --max-open(未分流的教訓超過預算)
#   E15 列數 < --min-rows(帳本只能增不能減 — audit 以 HEAD 版列數為下限;2026-12-22 清空事故)
# 任一違規 → rc 1。`#` 開頭 = 註解列,略過。相容性:bash 3.2 + BSD awk。
set -u
cd "$(dirname "$0")/.." || exit 2
LESSONS=docs/lessons.tsv
MAX_OPEN=-1
MIN_ROWS=-1
SELFTEST=0
while [ $# -gt 0 ]; do
    case "$1" in
        --file)     LESSONS="$2"; shift 2 ;;
        --max-open) MAX_OPEN="$2"; shift 2 ;;
        --min-rows) MIN_ROWS="$2"; shift 2 ;;
        --selftest) SELFTEST=1; shift ;;
        -h|--help)  sed -n '2,/^set -u/p' "$0" | sed '$d'; exit 0 ;;
        *) echo "lesson-lint: 未知參數 $1" >&2; exit 2 ;;
    esac
done

lint() { # lint <tsv> <max_open> <min_rows> → 違規逐行「E<n>: line L: msg」+ 統計行;rc 0/1
    local f="$1" mo="$2" mr="${3:--1}"
    [ -f "$f" ] || { echo "E0: 缺帳本 $f" >&2; return 1; }
    awk -F'\t' -v mo="$mo" -v mr="$mr" '
        function err(code, msg) { printf "%s: line %d: %s\n", code, NR, msg; bad++ }
        NR == 1 {
            if ($0 != "id\tdate\tsource\tsymptom\troot_cause\tclass\tlanding\tref\tstatus\tverified_on\tevidence")
                err("E1", "表頭必須為 id date source symptom root_cause class landing ref status verified_on evidence(11 欄,tab 分隔)")
            next
        }
        /^#/ || NF == 0 { next }
        {
            rows++
            if (NF != 11) { err("E2", "欄數 " NF " ≠ 11"); next }
            if ($1 !~ /^L[0-9][0-9][0-9][0-9]$/) err("E3", "id 格式:" $1)
            if ($1 in seen) err("E3", "id 重複:" $1); seen[$1] = 1
            if ($2 !~ /^[0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]$/) err("E4", "日期格式:" $2)
            if ($6 !~ /^[HKPTDA]$/) err("E5", "class ∈ H/K/P/T/D/A:" $6)
            if ($7 !~ /^(tool|skill|pitfall|debt)$/) err("E6", "landing ∈ tool/skill/pitfall/debt:" $7)
            else if ($7 != "debt" && ($8 == "" || $8 == "-")) err("E7", "landing=" $7 " 必須有 ref")
            if ($9 !~ /^(landed|open|debt)$/) err("E8", "status ∈ landed/open/debt:" $9)
            else {
                st[$9]++
                if ($9 == "landed") {
                    if ($10 == "" || $10 == "-") err("E9", "landed 必須有 verified_on(darwin / linux)")
                    else {
                        n = split($10, vo, ","); okv = 0
                        for (i = 1; i <= n; i++) if (vo[i] == "darwin" || vo[i] == "linux") okv++
                        if (n == 0 || okv != n) err("E9", "verified_on 只能是 darwin,linux 的組合:" $10)
                    }
                    if ($7 == "debt") err("E12", "landed 不可搭配 landing=debt(債不是落實)")
                }
                if ($9 == "debt" && $11 == "") err("E10", "debt 必須在 evidence 寫理由 / 待裁決處")
            }
            if ($7 != "debt") {
                # 註:regex 一律寫成字串 — BSD awk 把 regex literal 裡的 # 當註解起點(2026-12-22 實證)
                if ($8 !~ "^[A-Za-z0-9_./#-]+$") err("E11", "ref 只能含 [A-Za-z0-9_./#-](路徑#錨點):" $8)
                else {
                    p = $8; sub("#.*", "", p)
                    if (p !~ /\//) err("E11", "ref 必須是 repo 相對路徑(含 /):" $8)
                    else if (system("[ -e \"" p "\" ]") != 0) err("E11", "ref 指向不存在的檔:" p)
                }
            }
            # 復發偵測:root_cause 正規化 = 小寫 + 去頭尾空白 + 連續空白合一(BSD awk 對
            # 多位元組字元的字元類別不可靠,故不做模糊比對;復發時請逐字重用 root_cause)
            rc = tolower($5); gsub(/^[ \t]+|[ \t]+$/, "", rc); gsub(/[ \t][ \t]+/, " ", rc)
            if (rc != "") {
                if ((rc in landed_id) && $9 == "landed" && $7 != "tool")
                    err("E13", "同一 root_cause 已於 " landed_id[rc] " landed;復發列若標 landed 必須是 tool(文字再寫一次 = 沒處理)")
                if ($9 == "landed" && !(rc in landed_id)) landed_id[rc] = $1
            }
            cl[$6]++; ld[$7]++
        }
        END {
            printf "lessons: %d rows | landed %d / open %d / debt %d | class H%d K%d P%d T%d D%d A%d | landing tool %d skill %d pitfall %d debt %d\n", \
                rows, st["landed"], st["open"], st["debt"], \
                cl["H"], cl["K"], cl["P"], cl["T"], cl["D"], cl["A"], \
                ld["tool"], ld["skill"], ld["pitfall"], ld["debt"]
            if (mo >= 0 && st["open"] > mo) { printf "E14: line -: open %d > --max-open %d(未分流的教訓超過預算)\n", st["open"], mo; bad++ }
            if (mr >= 0 && rows < mr) { printf "E15: line -: rows %d < --min-rows %d(帳本只能增不能減)\n", rows, mr; bad++ }
            if (bad > 0) { printf "lesson-lint: %d violation(s)\n", bad; exit 1 }
        }' "$f"
}

selftest() { # 正控 1(合法帳本綠)+ 負控 10(每個壞形必紅且報出預期代碼)
    local t out n=0 pass=0 T=$'\t'
    t="$(mktemp "${TMPDIR:-/tmp}/lesson-lint.XXXXXX")"; out="$t.out"
    local H="id${T}date${T}source${T}symptom${T}root_cause${T}class${T}landing${T}ref${T}status${T}verified_on${T}evidence"
    local R1="L0001${T}2026-12-21${T}handoff:F6${T}slang 只在 Linux 炸${T}darwin-only 路徑假設${T}K${T}tool${T}builder/slang.sh${T}landed${T}darwin,linux${T}633a7f6ab"
    local R2="L0002${T}2026-12-21${T}handoff:F7${T}diff 灌 150 行${T}探索輸出未限流${T}D${T}skill${T}.agents/skills/eda-long-run-protocol/SKILL.md${T}landed${T}darwin${T}633a7f6ab"
    local R3="L0003${T}2026-12-21${T}handoff:F2${T}runner 端事項${T}runner 端協定不入 repo${T}P${T}debt${T}-${T}debt${T}-${T}待裁決:handoff 7 #2"
    printf '%s\n%s\n%s\n%s\n' "$H" "$R1" "$R2" "$R3" > "$t"; n=$((n+1))
    if lint "$t" -1 -1 > "$out" 2>&1 && grep -q '^lessons: 3 rows | landed 2 / open 0 / debt 1' "$out"; then
        echo "PASS: 正控 — 合法帳本(landed tool / skill + debt)rc 0、統計正確"; pass=$((pass+1))
    else echo "FAIL: 正控應綠:"; cat "$out"; fi
    # neg <desc> <rows…> <預期代碼>:最後一個參數 = 代碼,其餘為資料列
    neg() {
        local desc="$1" code="$2"; shift 2
        { printf '%s\n' "$H"; for r in "$@"; do printf '%s\n' "$r"; done; } > "$t"; n=$((n+1))
        # 註:變數後緊接中文字元一律加大括號 — bash 3.2 會把多位元組字首 byte 併進變數名
        # (2026-12-22 實證:set -u 下報 desc\xNN: unbound variable)
        if lint "$t" -1 -1 > "$out" 2>&1; then echo "FAIL: 負控「${desc}」應紅卻綠"; return; fi
        if grep -q "^${code}:" "$out"; then echo "PASS: 負控「${desc}」→ ${code}"; pass=$((pass+1))
        else echo "FAIL: 負控「${desc}」期望 ${code},得:"; cat "$out"; fi
    }
    local B
    B="L0001${T}2026-12-21${T}x${T}y${T}z${T}K${T}${T}tools/x${T}landed${T}darwin${T}e"
    neg "landing 空白" E6 "$B"
    B="L0001${T}2026-12-21${T}x${T}y${T}z${T}K${T}tool${T}tools/does-not-exist.sh${T}landed${T}darwin${T}e"
    neg "tool ref 指向不存在的檔" E11 "$B"
    B="L0001${T}2026-12-21${T}x${T}y${T}z${T}K${T}tool${T}tools/plan-tests.sh${T}landed${T}-${T}e"
    neg "landed 無 verified_on" E9 "$B"
    B="L0001${T}2026-12-21${T}x${T}y${T}z${T}P${T}debt${T}-${T}debt${T}-${T}"
    neg "debt 無理由" E10 "$B"
    B="L0001${T}2026-12-21${T}x${T}y${T}z${T}X${T}debt${T}-${T}debt${T}-${T}e"
    neg "class 不在集合" E5 "$B"
    neg "id 重複" E3 "$R1" "$R1"
    B="L0001${T}2026-12-21${T}x${T}y${T}同一根因 ABC${T}P${T}pitfall${T}docs/pitfalls.md${T}landed${T}darwin${T}e"
    B2="L0002${T}2026-12-22${T}x${T}y${T}同一根因 ABC${T}P${T}skill${T}.agents/skills/eda-dispatch/SKILL.md${T}landed${T}darwin${T}e"
    neg "復發列以 skill 標 landed(未升級為 tool)" E13 "$B" "$B2"
    B="L0001${T}2026-12-21${T}x${T}y${T}z${T}K${T}tool${T}tools/plan-tests.sh${T}landed${T}darwin"
    neg "欄數不足" E2 "$B"
    B="L0001${T}2026-12-21${T}x${T}y${T}z${T}P${T}debt${T}-${T}landed${T}darwin${T}e"
    neg "landed 搭配 landing=debt" E12 "$B"
    # E14:open 超過預算(--max-open 0)
    B="L0001${T}2026-12-21${T}retro${T}草稿${T}某根因${T}K${T}debt${T}-${T}open${T}-${T}-"
    { printf '%s\n%s\n' "$H" "$B"; } > "$t"; n=$((n+1))
    if lint "$t" 0 -1 > "$out" 2>&1; then echo "FAIL: 負控「open 超過 --max-open 0」應紅卻綠"
    elif grep -q '^E14:' "$out"; then echo "PASS: 負控「open 超過 --max-open 0」→ E14"; pass=$((pass+1))
    else echo "FAIL: 負控「open 超過預算」期望 E14,得:"; cat "$out"; fi
    # E15:帳本縮水(3 列 vs --min-rows 5)— 2026-12-22 清空事故(0 列帳本 lint 綠)的閘
    printf '%s\n%s\n%s\n%s\n' "$H" "$R1" "$R2" "$R3" > "$t"; n=$((n+1))
    if lint "$t" -1 5 > "$out" 2>&1; then echo "FAIL: 負控「帳本縮水 min-rows 5 對 3 列」應紅卻綠"
    elif grep -q '^E15:' "$out"; then echo "PASS: 負控「帳本縮水 min-rows 5 對 3 列」→ E15"; pass=$((pass+1))
    else echo "FAIL: 負控「帳本縮水」期望 E15,得:"; cat "$out"; fi
    rm -f "$t" "$out"
    echo "lesson-lint selftest: $pass / $n"
    [ "$pass" -eq "$n" ]
}

if [ "$SELFTEST" -eq 1 ]; then selftest; exit $?; fi
lint "$LESSONS" "$MAX_OPEN" "$MIN_ROWS"
