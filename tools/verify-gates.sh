#!/usr/bin/env bash
# tools/verify-gates.sh — verify.sh 閘登錄表(tools/verify-gates.tsv)的捕獲 / 校驗 / 查詢
# (docs/self-improve-plan-v2.md SDL2 ①;三層階梯的 L2 登錄)
#
#   tools/verify-gates.sh capture [--out <tsv>]  以 VERIFY_GATE_LOG 鉤子跑一次 tools/verify.sh(~5 分),
#                                               機械產出登錄表(預設覆寫 tools/verify-gates.tsv);
#                                               verify 紅時不產表;同時印逐節(area)耗時
#   tools/verify-gates.sh check                  捕獲到暫存並與登錄表逐列比對(seq / line / guard /
#                                               desc;任一差 = rc 1)+ 靜態交叉核對:verify.sh 每個
#                                               `ok "…"` / `run "…"` 呼叫點都必須在登錄表有列
#   tools/verify-gates.sh count                  登錄表列數(= 全量 verify 閘數;「N 項」由此衍生,不手填)
#   tools/verify-gates.sh list [--area A] [--comps csv] [--kind K] [--id csv]
#                                               列出符合的閘(plan-tests SMOKE= 子集的資料源)
#
# 登錄表欄位(tab):seq line area comps kind desc
#   seq   本輪計數序(= verify.sh 第 n 個 ok/bad)   line  verify.sh 呼叫 ok()/run() 的行號
#   area  該行上方最近的「# == 標題」               comps 呼叫當下的 guard csv(無 guard = -)
#   kind  由 area 推的類別                        desc  傳給 ok()/bad() 的描述(原字串)
# 為什麼用動態捕獲而非靜態剖析:迴圈展開的閘(VerilogEval 兩題、sweep ×10 …)只有跑過才知道計數。
# 零行為變更:鉤子只在 VERIFY_GATE_LOG 設定時寫檔;verify.sh 尾端一致性斷言是非計數閘。
# 相容性:bash 3.2 + BSD awk。
set -uo pipefail
cd "$(dirname "$0")/.." || exit 2
REG=tools/verify-gates.tsv
VERIFY="${VG_VERIFY:-tools/verify.sh}"   # VG_VERIFY:負控 / 除錯用覆蓋
reg_rows() { awk -F'\t' 'NR>1 && $1 ~ /^[0-9]+$/' "${1:-$REG}" | wc -l | tr -d ' '; }   # 資料列數(不含表頭;2026-12-22 表頭被計入的 off-by-one)
HDR='seq	line	area	comps	kind	platform	desc'
# 平台條件閘(同一個計數位置,兩平台走不同分支;adb 平台限定題):呼叫點行號 → 只在該平台計數;
# 其餘列 platform = -(兩平台皆有)。行號隨 verify.sh 改動而變 — 重捕時本表要對著 verify.sh 核對。
PLATFORM_SITES='813:darwin 818:linux'

kind_for() { # <area 標題> → kind
    case "$1" in
        *"tool versions"*) echo version ;;
        *E1:*|*AB[0-9]*|*SL3-B*|*E4b*) echo harness ;;
        *SL1:*)             echo chaos ;;
        *D1:*)              echo software ;;
        *"Phase 4"*|*SERV*) echo serv ;;
        *"Phase 5"*)        echo hls ;;
        *"Phase 6"*)        echo physver ;;
        *"Phase 7"*|*ORFS*) echo orfs ;;
        *"Phase 8"*|*Ibex*) echo ibex ;;
        *ngspice*|*analog*|*ADB*) echo analog ;;
        *"Phase 2"*)        echo pyhdl-fpga ;;
        *"Phase 3"*)        echo sim-pnr ;;
        *"Phase 1"*)        echo core ;;
        *)                  echo e2e ;;
    esac
}

process_log() { # <gate log> → 登錄表 TSV(含表頭)到 stdout;area 由 verify.sh 行號反查
    local repo; repo="${VG_REPO:-$(pwd)}"   # 容器捕獲的 log 路徑是 /work/…:VG_REPO=/work tools/verify-gates.sh process <log>
    awk -F'\t' -v OFS='\t' -v hdr="$HDR" -v repo="$repo" -v psites="$PLATFORM_SITES" '
        function trim(s) { gsub(/^[ \t]+|[ \t]+$/, "", s); return s }
        function kind_of(a,   k) {
            k = "e2e"
            if (a ~ /tool versions/) k = "version"
            else if (a ~ /E1:/ || a ~ /AB[0-9]/ || a ~ /SL3-B/ || a ~ /E4b/) k = "harness"
            else if (a ~ /SL1:/) k = "chaos"
            else if (a ~ /D1:/) k = "software"
            else if (a ~ /SMT|formal|sby/) k = "formal"
            else if (a ~ /ECP5|ICE40|icebox/) k = "fpga"
            else if (a ~ /STA|P&R|openroad 自含/) k = "pnr"
            else if (a ~ /slang/) k = "sv-frontend"
            else if (a ~ /ngspice|analog|ADB/) k = "analog"
            else if (a ~ /python HDL|cocotb|fusesoc|simulation/) k = "sim"
            else if (a ~ /Phase 4|SERV/) k = "serv"
            else if (a ~ /Phase 5/) k = "hls"
            else if (a ~ /Phase 6/) k = "physver"
            else if (a ~ /Phase 7|ORFS/) k = "orfs"
            else if (a ~ /Phase 8|Ibex/) k = "ibex"
            return k
        }
        NR == FNR {                                   # verify.sh:記 section 標題行(註解標題或執行期橫幅)
            if ($0 ~ /^(# == |# ={3,} |echo "== )/) {
                t = $0; sub(/^(# == +|# =+ +|echo "== +)+/, "", t); sub(/[ ]?(==|=+)"?$/, "", t); hn++; hl[hn] = FNR; ht[hn] = t }
            next
        }
        FNR == 1 { print hdr                              # 原始 log 沒有表頭:第一列就是第一個閘,不可略過(2026-12-22 yosys -V 消失案)
                    split(psites, p, " "); for (i in p) { split(p[i], kv, ":"); plat[kv[1]] = kv[2] } }
        NF >= 5 {
            ln = $1 + 0; guard = ($2 == "" ? "-" : $2); passno = $4 + 0; desc = $5; for (i = 6; i <= NF; i++) desc = desc "\t" $i
            if (passno != n && passno != 2147483647) printf "WARN: 第 %d 個 ok() 時 pass 計數 = %d(預期 %d)— 這個 ok 在子殼層跑,計數沒回到父殼:%s\n", n + 1, passno, n, desc > "/dev/stderr"
            gsub(repo "/", "<REPO>/", desc)   # 描述內的 repo 絕對路徑正規化(兩平台 / 兩機器可逐字比對;不進本機路徑)
            a = "tool versions"; for (i = hn; i >= 1; i--) if (hl[i] <= ln) { a = ht[i]; break }   # 橫幅前 = 版本區
            printf "%d\t%d\t%s\t%s\t%s\t%s\t%s\n", ++n, ln, a, guard, kind_of(a), (ln in plat ? plat[ln] : "-"), desc
        }' "$VERIFY" "$1"
}

platform_rows() { # platform_rows [<tsv>] [<platform>] — 本平台在每個 PLATFORM_SITES 都要有一列(iteration2-plan A6;L0098)
    # 平台條件閘每平台一列;只在一個平台 capture 過、從未 merge 他平台變體,另一平台的 verify 尾端斷言就永遠少 1
    # (2026-12-24 / 12-27 兩次「139 pass」+ exit 1)。本檢查在 capture 後與 audit 內把關;缺列 = FAIL(不是 WARN)。
    local tsv="${1:-$REG}" plat="${2:-$(uname | sed 's/Darwin/darwin/; s/Linux/linux/')}" sp site want miss=0 n=0
    for sp in $PLATFORM_SITES; do
        site="${sp%%:*}"; want="${sp##*:}"
        [ "$want" = "$plat" ] || continue
        n=$((n+1))
        if ! awk -F'\t' -v l="$site" -v p="$plat" 'NR>1 && $2 == l && $6 == p {f=1} END{exit !f}' "$tsv"; then
            echo "FAIL: 登錄表 $tsv 沒有本平台($plat)在 verify.sh:$site 的條件閘變體列(platform 欄 = $plat)— 在本平台 capture 後 tools/verify-gates.sh merge <tsv>"
            miss=$((miss+1))
        fi
    done
    if [ "$miss" -eq 0 ]; then
        echo "platform-rows: OK($plat:$n 個平台條件閘站點皆有變體列;登錄表 $(reg_rows "$tsv") 列)"
        return 0
    fi
    return 1
}

capture() { # capture [--out <tsv>]
    local out="$REG"; [ "${1:-}" = "--out" ] && out="$2"
    local log; log="$(mktemp "${TMPDIR:-/tmp}/vgate.XXXXXX")"
    echo "== capture:跑 tools/verify.sh 一次(鉤子 = VERIFY_GATE_LOG)=="
    # VERIFY_GATES=0:登錄表一致性斷言在捕獲當下必然不成立(加 / 減閘後舊表列數 ≠ 本輪計數),
    # 2026-12-24 加 9 閘後 capture 連兩次「紅燈」就是這個雞生蛋問題 — 捕獲時關掉斷言
    if ! VERIFY_GATES=0 VERIFY_GATE_LOG="$log" tools/verify.sh > "$log.out" 2>&1; then
        echo "capture: verify 紅燈 — 不產登錄表(見 $log.out)" >&2; tail -5 "$log.out" >&2; rm -f "$log"; exit 1
    fi
    grep '^== summary' "$log.out"
    process_log "$log" > "$out.tmp" && mv "$out.tmp" "$out"
    [ "$out" = "$REG" ] && negctl > /dev/null     # 登錄表本體:補 negctl 欄(合併他平台變體時由 merge 後的 negctl 補)
    # 逐節耗時(area 首閘 ~ 末閘;粗略分佈用,判準仍以 PASS/FAIL 為準)
    echo "== 各 area 閘數 / 耗時(粗略:首閘 ~ 末閘)=="
    awk -F'\t' -v vf="$VERIFY" '
        BEGIN { while ((getline l < vf) > 0) { n++; if (l ~ /^(# == |# ={3,} |echo "== )/) { t = l; sub(/^(# == +|# =+ +|echo "== +)+/, "", t); sub(/[ ]?(==|=+)"?$/, "", t); hn++; hl[hn] = n; ht[hn] = t } } }
        NF >= 4 { ln = $1 + 0; a = 0; for (i = hn; i >= 1; i--) if (hl[i] <= ln) { a = i; break }
                  if (a == 0) { a = hn + 1; ht[a] = "tool versions" }   # 第一個橫幅之前的 run "…" 版本閘 = 版本區本體
                  last[a] = $3 + 0; if (!(a in first)) first[a] = $3 + 0; cnt[a]++ }
        END { for (a in cnt) printf "%d\t%d\t%d\t%s\n", first[a], cnt[a], last[a] - first[a], ht[a] }' "$log" \
      | sort -n | awk -F'\t' '{ printf "  %-56s %3d 閘 %4ds\n", $4, $2, $3 }'
    echo "登錄表:$out($(reg_rows "$out") 列)"
    rm -f "$log" "$log.out"
    if ! platform_rows "$out"; then echo "capture: 登錄表已寫出,但本平台變體列不全(見上)— merge 後重跑 tools/verify-gates.sh platform-rows" >&2; return 1; fi
}

check() {
    local tmp; tmp="$(mktemp "${TMPDIR:-/tmp}/vgate-chk.XXXXXX")"; local rc=0
    if ! VERIFY_GATES=0 VERIFY_GATE_LOG="$tmp.log" tools/verify.sh > "$tmp.out" 2>&1; then
        echo "check: verify 紅燈(見 $tmp.out)"; tail -5 "$tmp.out"; rm -f "$tmp" "$tmp.log" "$tmp.out"; return 1
    fi
    grep '^== summary' "$tmp.out"
    process_log "$tmp.log" > "$tmp"
    echo "== 動態比對:登錄表 vs 本輪捕獲(seq / line / guard / desc)=="
    local plat; plat="$(uname | sed 's/Darwin/darwin/; s/Linux/linux/')"
    if diff <(awk -F'\t' -v p="$plat" 'function norm(d){gsub(/[0-9]+/,"N",d); gsub(/[ \t]*N[ \t]*/,"N",d); gsub(/[ \t]+/," ",d); return d} NR>1 && ($6 == "-" || $6 == p){print $1"\t"$2"\t"$4"\t"norm($7)}' "$REG") \
             <(awk -F'\t' -v p="$plat" 'function norm(d){gsub(/[0-9]+/,"N",d); gsub(/[ \t]*N[ \t]*/,"N",d); gsub(/[ \t]+/," ",d); return d} NR>1 && ($6 == "-" || $6 == p){print $1"\t"$2"\t"$4"\t"norm($7)}' "$tmp") > "$tmp.diff"; then
        echo "  零差(本平台 $plat:$(awk -F'\t' -v p="$plat" 'NR>1 && ($6 == "-" || $6 == p)' "$REG" | wc -l | tr -d ' ') 列;登錄表共 $(reg_rows) 列,含他平台變體)"
    else
        echo "  差異(登錄表 → 本輪):"; head -40 "$tmp.diff"; rc=1
    fi
    echo "== 靜態交叉核對:verify.sh 每個 ok \"…\" / run \"…\" 呼叫點都有執行到(本平台)=="
    local miss=0 sites
    sites=$(grep -nE '(^|[^a-z_])(ok|run) "' "$VERIFY" | grep -v 'ok "\$desc"' | cut -d: -f1)   # run() 內的泛用 ok "$desc" 不算呼叫點
    for s in $sites; do
        case " $PLATFORM_SITES " in *" $s:$plat "*) ;; *" $s:"*) continue ;; esac   # 他平台的條件分支:本平台不執行是對的
        grep -qE "^[0-9]+	$s	" "$tmp" || { echo "  未執行到的呼叫點($plat):$VERIFY:$s: $(sed -n "${s}p" "$VERIFY" | cut -c1-80)"; miss=$((miss+1)); }
    done
    [ "$miss" -eq 0 ] && echo "  $(echo "$sites" | wc -l | tr -d ' ') 個呼叫點全部有列" || rc=1
    rm -f "$tmp" "$tmp.log" "$tmp.out" "$tmp.diff"
    [ "$rc" -eq 0 ] && echo "verify-gates check: OK" || echo "verify-gates check: MISMATCH(改了閘就重捕:tools/verify-gates.sh capture)"
    return $rc
}

# 閘數單一真相 = **本平台實際計數的列**(platform = - 或本平台)。原版回傳全表列數:平台條件閘
# (verify.sh 800 darwin / 805 linux)需要每平台一列,兩列都進表後全表 = 140 而 verify 每平台仍計
# 139 — 全表列數會讓 README / coverage 的「N 項」多報 1(2026-12-27 實證)。
count() {
    local plat; plat="$(uname | sed 's/Darwin/darwin/; s/Linux/linux/')"
    awk -F'\t' -v p="$plat" 'NR>1 && $1 ~ /^[0-9]+$/ && ($6 == "-" || $6 == p)' "$REG" | wc -l | tr -d ' '
}

# 負控盤點(L0053):每個閘有沒有「壞例必紅」的對照。由描述分三類 —
#   self   = 閘本身就是負控 / selftest(含 bad→FAIL、拒收、守護、chaos、對拍)
#   absent = 判準是否定斷言(零 violation / 零診斷 / match uniquely)但沒用壞例證明過鑑別力 → 這是債
#   -      = 正向煙囪(版本 / e2e 跑通);要不要負控逐閘另議
# 寫進登錄表第 8 欄(由描述衍生、可重生;capture 也會呼叫)。暫存檔 + 列數比對後才覆蓋(E15 教訓)。
negctl() {
    local tmp; tmp="$(mktemp "${TMPDIR:-/tmp}/negctl.XXXXXX")"
    awk -F'	' -v OFS='\t' '
        NR == 1 { print $0 (NF >= 8 ? "" : "\tnegctl"); next }
        { if (NF < 8) $(NF + 1) = ""; d = $7
          if (d ~ /拒收|反例|bad|stub|必 ?FAIL|必紅|負向|負控|鑑別力|INVALID|守護|SIGPIPE|孤兒|零殘留|越界|污染|零外洩|selftest|對拍|竟|無產物|死|拒|不過|必炸|誤|守衛/) $8 = "self"
          else if (d ~ /零違規|零 ?violation|零診斷|match uniquely|Mismatches: 0|零 error|無誤|零 mismatch| slack MET/) $8 = "absent"
          else $8 = "-"
          print }' "$REG" > "$tmp"
    if [ "$(reg_rows "$tmp")" -ne "$(reg_rows)" ]; then echo "negctl: 列數變化($(reg_rows) → $(reg_rows "$tmp"))— 不覆蓋" >&2; rm -f "$tmp"; return 1; fi
    mv "$tmp" "$REG"
    echo "negctl 盤點:$(awk -F'\t' 'NR>1 && $1 ~ /^[0-9]+$/ {c[$8]++} END{printf "self %d / absent %d(債)/ — %d", c["self"], c["absent"], c["-"]}' "$REG")"
    echo "absent(判準為否定斷言、未證明鑑別力)— 債清單:"; awk -F'\t' 'NR>1 && $8=="absent" {printf "  #%s [%s] %s\n", $1, $5, substr($7,1,80)}' "$REG"
}

static_check() { # 靜態交叉核對(不跑 verify):每個 ok "…" / run "…" 呼叫點都必須在登錄表有列(audit 用,秒級)
    local plat; plat="$(uname | sed 's/Darwin/darwin/; s/Linux/linux/')"; local miss=0 sites
    sites=$(grep -nE '(^|[^a-z_])(ok|run) "' "$VERIFY" | grep -v 'ok "\$desc"' | cut -d: -f1)
    for s in $sites; do
        case " $PLATFORM_SITES " in *" $s:""$plat"" "*) ;; *" $s:"*) continue ;; esac
        awk -F'\t' -v L="$s" 'NR>1 && $2 == L { f = 1 } END { exit !f }' "$REG" || { echo "static: verify.sh:$s 不在登錄表(改了閘就重捕:tools/verify-gates.sh capture): $(sed -n "${s}p" "$VERIFY" | cut -c1-80)"; miss=$((miss+1)); }
    done
    [ "$miss" -eq 0 ] && echo "static: $(echo "$sites" | wc -l | tr -d ' ') 個呼叫點都在登錄表(本平台 $plat)" || echo "static: $miss 個呼叫點不在登錄表"
    [ "$miss" -eq 0 ]
}

merge() { # merge <other-platform tsv> — 把他平台的條件變體列併進登錄表(同 seq;平台欄 - < darwin < linux)
    local other="${1:?merge <tsv>}"
    awk -F'\t' -v OFS='\t' 'FNR == 1 { if (NR == 1) print; next } { d = $7; gsub(/[0-9]+/, "N", d); gsub(/[ \t]*N[ \t]*/, "N", d); gsub(/[ \t]+/, " ", d) } !seen[$2 "|" $6 "|" d]++' "$REG" "$other" \
        | sort -t "$(printf '\t')" -k1,1n -s > "$REG.tmp" && mv "$REG.tmp" "$REG"
    echo "merged:$other → $REG($(reg_rows) 列 = $(reg_rows_plat darwin) darwin / $(reg_rows_plat linux) linux / $(reg_rows_plat -) 兩平台)"
}
reg_rows_plat() { awk -F'\t' -v p="$1" 'NR>1 && $6 == p' "${2:-$REG}" | wc -l | tr -d ' '; }

compare() { # compare <processed tsv> [--platform P] — 不重跑 verify,直接比對(容器捕獲在 host 端比)
    local other="${1:?compare <tsv>}" plat=""
    shift; while [ $# -gt 0 ]; do case "$1" in --platform) plat="$2"; shift 2 ;; *) echo "compare: 未知 $1" >&2; return 2 ;; esac; done
    [ -n "$plat" ] || plat="$(uname | sed 's/Darwin/darwin/; s/Linux/linux/')"
    # 描述以正規化鍵比對(數字 → N、空白合一):嵌入量測值的閘(如 GDS bytes)兩平台本就不同
    if diff <(awk -F'\t' -v p="$plat" 'function norm(d){gsub(/[0-9]+/,"N",d); gsub(/[ \t]*N[ \t]*/,"N",d); gsub(/[ \t]+/," ",d); return d} NR>1 && ($6 == "-" || $6 == p){print $1"\t"$2"\t"$4"\t"norm($7)}' "$REG") \
             <(awk -F'\t' -v p="$plat" 'function norm(d){gsub(/[0-9]+/,"N",d); gsub(/[ \t]*N[ \t]*/,"N",d); gsub(/[ \t]+/," ",d); return d} NR>1 && ($6 == "-" || $6 == p){print $1"\t"$2"\t"$4"\t"norm($7)}' "$other"); then
        echo "compare($plat): 零差($(awk -F'\t' -v p="$plat" 'NR>1 && ($6 == "-" || $6 == p)' "$other" | wc -l | tr -d ' ') 列)"
    else
        echo "compare($plat): 差異(登錄表 → 捕獲;< = 只在登錄表,> = 只在捕獲)"; return 1
    fi
}

list() { # list [--area A] [--comps csv] [--kind K] [--id csv]
    local area="" comps="" kind="" ids="" f
    while [ $# -gt 0 ]; do
        case "$1" in --area) area="$2"; shift 2 ;; --comps) comps="$2"; shift 2 ;;
                     --kind) kind="$2"; shift 2 ;; --id) ids="$2"; shift 2 ;; *) echo "list: 未知 $1" >&2; exit 2 ;; esac
    done
    awk -F'\t' -v a="$area" -v c="$comps" -v k="$kind" -v ids="$ids" -v OFS='\t' '
        NR == 1 { next }
        function norm(d) { gsub(/[0-9]+/, "N", d); gsub(/[ \t]+/, " ", d); return d }   # 量測值嵌入描述的閘(gds bytes)兩平台不同:比對用正規化鍵
        { if (a != "" && index($3, a) == 0) next
          if (k != "" && $5 != k) next
          if (ids != "" && index("," ids ",", "," $1 ",") == 0) next
          if (c != "") { hit = 0; n = split(c, w, ","); m = split($4, g, ","); for (i = 1; i <= n && !hit; i++) for (j = 1; j <= m; j++) if (g[j] == w[i]) hit = 1; if (!hit) next }
          print $1, $3, $4, $5, $6, $7 }' "$REG"
}

case "${1:-}" in
    capture) shift; capture "$@" ;;
    check)   check ;;
    count)   count ;;
    negctl)  negctl ;;
    platform-rows) platform_rows "${2:-}" "${3:-}" ;;
    static)  static_check ;;
    list)    shift; list "$@" ;;
    process) process_log "${2:?process <gate log>}" ;;   # 原始鉤子 log → 登錄表(除錯用)
    merge)   merge "${2:?merge <other-platform tsv>}" ;;
    compare) shift; compare "$@" ;;
    -h|--help|"") sed -n '2,/^set -uo/p' "$0" | sed '$d'; [ -n "${1:-}" ] && exit 0 || exit 2 ;;
    *) echo "verify-gates: 未知子命令 $1" >&2; exit 2 ;;
esac
