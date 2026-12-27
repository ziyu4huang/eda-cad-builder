#!/usr/bin/env bash
# tools/coverage-gen.sh — 可追溯矩陣 docs/coverage.md 的產生器
# (docs/self-improve-plan-v2.md SDL2 ③;G6:工具鏈 ↔ 閘 ↔ suite ↔ 題 ↔ skill 沒有一張「哪一段被誰證明」的表)
#
#   tools/coverage-gen.sh            # 重生 docs/coverage.md(確定性:同輸入同輸出)
#   tools/coverage-gen.sh --check    # 重生到暫存並與 docs/coverage.md 比對;過期 → rc 1(audit 閘)
#
# 資料源(單一真相,不手填):
#   工具鏈段 ← builder/components.tsv 的 group 欄(boot/libs 以外)= 段的權威清單
#   閘       ← tools/verify-gates.tsv(verify-gates.sh capture 產)+ kind → 段 的映射
#   suite    ← tools/plan-tests.sh 的 SUITE_NEEDS(suite_glob|components)→ 組件 → 段
#   題       ← tools/agentbench/taskpack/<bench>(task.yaml 數;有無 selftest/good = 正控面)
#   skill    ← .agents/skills/*/SKILL.md(name;哪一段 = 名稱 / 描述關鍵詞)
# 空格 = 該段沒有那一類保證 → 印「—」並在文末「缺口」列出(登記為債,不假裝有)。
# 相容性:bash 3.2 + BSD awk。
set -uo pipefail
cd "$(dirname "$0")/.." || exit 2
OUT="${COVERAGE_OUT:-docs/coverage.md}"
# 排序固定在 C locale:本檔輸出進 git、由 audit --check 把關;macOS 的 UTF-8 locale 與容器的
# POSIX locale 對同一份輸入的 `sort` 順序不同(大小寫 / 底線 / 連字號),否則 Linux 端永遠判「過期」
# (2026-12-27 linux-step34b audit 紅:11 段列的 comps / suites 順序全部不同)。
export LC_ALL=C   # 定序用(下方管線仍顯式指定,不倚賴此行)
REG=tools/verify-gates.tsv
TSV=builder/components.tsv
PLAN=tools/plan-tests.sh
PACKS=tools/agentbench/taskpack
SKILLS=.agents/skills

stage_of_kind() { # verify 閘 kind → 工具鏈段
    case "$1" in
        version)   echo "core(版本)";;
        sv-frontend) echo "RTL 前端";;
        sim)       echo "模擬 / Python HDL";;
        formal)    echo "formal";;
        pnr)       echo "綜合 / STA / P&R";;
        physver)   echo "signoff(DRC/LVS)";;
        orfs)      echo "RTL→GDS flow(ORFS)";;
        ibex)      echo "RTL→GDS flow(Ibex)";;
        fpga)      echo "FPGA";;
        hls)       echo "HLS";;
        analog)    echo "類比";;
        serv)      echo "真設計基線(SERV)";;
        software)  echo "軟體";;
        harness)   echo "評測 harness";;
        chaos)     echo "評測 harness(chaos)";;
        *)         echo "其他(e2e)";;
    esac
}
STAGES="core(版本)|RTL 前端|模擬 / Python HDL|formal|綜合 / STA / P&R|signoff(DRC/LVS)|RTL→GDS flow(ORFS)|RTL→GDS flow(Ibex)|真設計基線(SERV)|FPGA|HLS|類比|軟體|評測 harness|評測 harness(chaos)|其他(e2e)"
IFS='|' read -ra STAGE_ARR <<< "$STAGES"

# 可移植性(2026-12-27 linux-step34b audit 紅):`for (x in array)` 的走訪順序未指定,macOS 的 BWK awk
# 與 Ubuntu 的 mawk 不同 → comps / suites 的逗號串順序兩平台不一致,coverage.md 在另一平台永遠「過期」。
# 修法:每個項目印一行,交給 `LC_ALL=C sort` 定序,再由第二個 awk 併回字串(C/T 首碼讓同一列的項目
# 排在它的彙總列之前:G < T、C < S)。
gates_by_stage() { # 每段:閘數 + id 範圍 + 組件
    awk -F'\t' 'NR > 1 { k = $5
        s = "其他(e2e)"
        if (k == "version") s = "core(版本)"; else if (k == "sv-frontend") s = "RTL 前端"; else if (k == "sim") s = "模擬 / Python HDL"
        else if (k == "formal") s = "formal"; else if (k == "pnr") s = "綜合 / STA / P&R"; else if (k == "physver") s = "signoff(DRC/LVS)"
        else if (k == "orfs") s = "RTL→GDS flow(ORFS)"; else if (k == "ibex") s = "RTL→GDS flow(Ibex)"; else if (k == "fpga") s = "FPGA"
        else if (k == "hls") s = "HLS"; else if (k == "analog") s = "類比"; else if (k == "serv") s = "真設計基線(SERV)"
        else if (k == "software") s = "軟體"; else if (k == "harness") s = "評測 harness"; else if (k == "chaos") s = "評測 harness(chaos)"
        cnt[s]++; if (!(s in first)) first[s] = $1; last[s] = $1
        if ($8 == "self") ns[s]++; else if ($8 == "absent") na[s]++
        if ($4 != "-") { n = split($4, g, ","); for (i = 1; i <= n; i++) print "C" s "\t" g[i] }
    }
    END { for (s in cnt) { ids = (first[s] == last[s] ? first[s] : first[s] "–" last[s]); print "S" s "\t" cnt[s] "\t" ids "\t" ns[s]+0 "\t" na[s]+0 } }' "$REG" \
    | LC_ALL=C sort -u | awk -F'\t' '$1 ~ /^C/ { s = substr($1, 2); cs[s] = cs[s] (cs[s] == "" ? "" : ",") $2; next }
        { s = substr($1, 2); print s "\t" $2 "\t" $3 "\t" cs[s] "\t" $4 "\t" $5 }'
}
suites_by_stage() { # 每段:suite 數 + globs(由 SUITE_NEEDS 的組件 → components.tsv group → 段)
    # 兩階段:先讀 components.tsv 的 name→group,再讀 SUITE_NEEDS
    awk -F'\t' -v OFS='\t' '
        function sog(g) { return (g=="boot"||g=="libs") ? "core(版本)" : g=="synth"||g=="asic" ? "綜合 / STA / P&R" : g=="signoff" ? "signoff(DRC/LVS)" : g=="fpga" ? "FPGA" : g=="sim" ? "模擬 / Python HDL" : g=="formal" ? "formal" : g=="hls" ? "HLS" : g=="verif" ? "評測 harness" : "" }
        FILENAME ~ /components\.tsv$/ { if ($0 ~ /^#/ || NF < 2) next; grp[$1] = $2; next }
        FILENAME ~ /plan-tests\.sh$/ {
            if (!in_sn) { if ($0 ~ /^SUITE_NEEDS=/) in_sn = 1; next }
            if ($0 ~ /^'"'"'$/ || $0 ~ /^'"'"'/) { if (started) in_sn = 0; started = 1; next }
            if ($0 ~ /^[a-z0-9\/.-]+\|/) { split($0, a, "|"); n = split(a[2], c, ","); for (i = 1; i <= n; i++) { m = split(grp[c[i]], gs, ","); for (j = 1; j <= m; j++) { st = sog(gs[j]); if (st != "") print "G" st "\t" a[1] } } }
        }' "$TSV" "$PLAN" \
    | LC_ALL=C sort -u | awk -F'\t' '{ s = substr($1, 2); if (s in seen) gl[s] = gl[s] ", " $2; else gl[s] = $2; seen[s] = 1; cnt[s]++ }
        END { for (s in cnt) print s "\t" cnt[s] "\t" gl[s] }'
}
packs_table() {
    for d in "$PACKS"/*/; do b="$(basename "$d")"; [ -d "$d" ] || continue
        n=$(find "$d" -name task.yaml | wc -l | tr -d ' ')
        g=$(ls -d "$d"/*/selftest/good* >/dev/null 2>&1 && echo "有(selftest/good)" || echo "無(上游不釋出參考解;proven 記 NOTRUN)")
        v=$(awk '/^verifiers:/{f=1;next} f&&/^[a-z]/{f=0} f&&/- name:/{sub(/.*name:[[:space:]]*/,""); print}' "$d"/*/task.yaml 2>/dev/null | sort | uniq -c | sort -rn | awk '{printf "%s×%s ", $2, $1}')
        printf '| %s | %s | %s | %s |\n' "$b" "$n" "$g" "$v"
    done
}
skills_list() { for d in "$SKILLS"/*/; do [ -f "$d/SKILL.md" ] || continue; printf '%s ' "$(basename "$d")"; done; }

gen() {
    echo "# 覆蓋矩陣 — 工具鏈段 × 保證(閘 / suite / 題 / skill)"
    echo
    echo "> 由 \`tools/coverage-gen.sh\` 自動重生(audit 以 \`--check\` 把關過期;**不要手改**)。"
    echo "> 單一真相:\`builder/components.tsv\`(段)、\`tools/verify-gates.tsv\`(閘)、\`tools/plan-tests.sh\`(suite ↔ 組件)、"
    echo "> \`tools/agentbench/taskpack/\`(題)、\`.agents/skills/\`(skill)。「—」= 該段沒有那一類保證 = 登記的缺口(文末)。"
    echo
    # 閘數不寫死(R12:寫死的 130 在加 9 閘後與 count=139 / README 不一致)— 單一真相 = tools/verify-gates.sh count
    echo "## 1. 段 × 閘(verify.sh 計數 = \`tools/verify-gates.sh count\` = $(tools/verify-gates.sh count);登錄表 \`tools/verify-gates.tsv\` $(awk -F'\t' 'NR>1 && $1 ~ /^[0-9]+$/' "$REG" | wc -l | tr -d ' ') 列,含 $(awk -F'\t' 'NR>1 && $1 ~ /^[0-9]+$/ && $6 != "-"' "$REG" | wc -l | tr -d ' ') 列平台條件變體)"
    echo
    echo "| 工具鏈段 | 組件數(components.tsv) | verify 閘數 | 閘 id | 掛 guard 的組件 | 負控閘 self / 未證鑑別力(absent;債) | regression suite 數 | suite globs |"
    echo "|---|---|---|---|---|---|---|---|"
    gates_by_stage > /tmp/cov.g; suites_by_stage > /tmp/cov.s
    for st in "${STAGE_ARR[@]}"; do
        comps=$(awk -F'\t' -v s="$st" 'function sog(g) { return (g=="boot"||g=="libs") ? "core(版本)" : g=="synth"||g=="asic" ? "綜合 / STA / P&R" : g=="signoff" ? "signoff(DRC/LVS)" : g=="fpga" ? "FPGA" : g=="sim" ? "模擬 / Python HDL" : g=="formal" ? "formal" : g=="hls" ? "HLS" : g=="verif" ? "評測 harness" : "" } !/^#/ && NF>=2 { n = split($2, gs, ","); for (j = 1; j <= n; j++) if (sog(gs[j]) == s) { print $1; break } }' "$TSV" | wc -l | tr -d ' ')
        # 段名 ↔ group 名不完全同義:以閘表 / suite 表的段名為準;組件數只對能對上的 group 名給
        g=$(awk -F'\t' -v s="$st" '$1==s {print $2"|"$3"|"$4"|"$5"|"$6}' /tmp/cov.g); s=$(awk -F'\t' -v s="$st" '$1==s {print $2"|"$3}' /tmp/cov.s)
        gc="${g%%|*}"; rest="${g#*|}"; gid="${rest%%|*}"; rest="${rest#*|}"; gcomps="${rest%%|*}"; rest="${rest#*|}"; gns="${rest%%|*}"; gna="${rest#*|}"
        sc="${s%%|*}"; sgl="${s#*|}"
        [ -z "$g" ] && { gc=0; gid="—"; gcomps="—"; gns=0; gna=0; }
        [ -z "$s" ] && { sc="—"; sgl="—"; }
        printf '| %s | %s | %s | %s | %s | %s / %s | %s | %s |\n' "$st" "${comps:-—}" "$gc" "$gid" "${gcomps:-—}" "$gns" "$gna" "$sc" "${sgl:-—}"
    done
    rm -f /tmp/cov.g /tmp/cov.s
    echo
    echo "## 2. Benchmark 面(題 ↔ verifier ↔ 正控)"
    echo
    echo "| pack | 題數 | 正控面(selftest/good) | verifiers(×題數) |"
    echo "|---|---|---|---|"
    packs_table
    echo
    echo "## 3. Skills(\`.agents/skills/\`;契约 = \`tools/skill-lint.sh\` S1–S4)"
    echo
    echo "$(skills_list)"
    echo
    echo "## 4. 缺口(登記為債;見 \`docs/lessons.tsv\` landing=debt)"
    echo
    echo "- cvdp / cvdp_agentic / veriscope:上游不釋出參考解 → proven 正控面 NOTRUN(負控面 = verify.sh 既有 stub 閘)。"
    echo "- verify 閘負控盤點(登錄表第 8 欄 negctl,\`tools/verify-gates.sh negctl\`):$(awk -F'\t' 'NR>1 && $1 ~ /^[0-9]+$/ {c[$8]++} END{printf "self %d / absent %d / — %d", c["self"], c["absent"], c["-"]}' "$REG")。absent = 判準為否定斷言(零 violation / 零診斷 / match uniquely)但未用壞例證明鑑別力 → 債清單:$(awk -F'\t' 'NR>1 && $8=="absent" {printf "#%s ", $1}' "$REG")(其中 #117/#120 同段另有配對負向閘;真債 = #22 #30 #31 #56 #129 #130)。"
    echo "- 「類比」「signoff」段的 regression suite 若為 — :該段目前只由 verify 閘與 taskpack 覆蓋。"
}

if [ "${1:-}" = "--check" ]; then
    tmp="$(mktemp "${TMPDIR:-/tmp}/coverage.XXXXXX")"
    gen > "$tmp"
    if diff -q "$tmp" "$OUT" >/dev/null 2>&1; then rm -f "$tmp"; echo "PASS: coverage.md 新鮮(與產生器輸出零差)"; exit 0
    else echo "FAIL: docs/coverage.md 過期 — 重生:tools/coverage-gen.sh(diff 前 20 行):"; diff "$OUT" "$tmp" | head -20; rm -f "$tmp"; exit 1; fi
fi
gen > "$OUT"
echo "coverage.md 重生:$OUT"
