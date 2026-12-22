#!/usr/bin/env bash
# tools/skill-lint.sh — .agents/skills/*/SKILL.md 契約檢查 + 負控自檢
# (docs/self-improve-plan-v2.md SDL2 ④;SDL3 skill 發展的驗收儀器)
#
#   tools/skill-lint.sh [--skills <dir>] [--file <SKILL.md>]   # 檢查;預設 .agents/skills/*/
#   tools/skill-lint.sh --selftest                               # 正控 1 + 負控 6(秒級;audit 閘)
#
# 規則(任一違規 → rc 1):
#   S1 front-matter:第一行 ---、name = 目錄名、description 非空且含「觸發時機」(skill 的觸發契約)
#   S2 內文提到的 repo 路徑(tools/ builder/ tests/ docs/ patches/ .agents/)必須存在
#   S3 每條編號規則(行首 `N. `)必須引用證據:日期(20xx-xx-xx)/ repo 路徑 / fixture / 閘
#      (閘 | gate | selftest | lint | verify)—「每條規則對應一次真實事故,而且都有可執行閘」
#   S4 內文提到的 skill(`eda-xxx`)必須存在於 .agents/skills/
#   S5 (由 ab.py check 把關,不在此重複)私有題識別字不得進 skill — verify 既有閘
# 相容性:bash 3.2 + BSD awk(regex 一律字串形;變數後緊接中文字元一律大括號)。
set -u
cd "$(dirname "$0")/.." || exit 2
SKILLS=.agents/skills
SELFTEST=0; ONLY=""
while [ $# -gt 0 ]; do
    case "$1" in
        --skills)   SKILLS="$2"; shift 2 ;;
        --file)     ONLY="$2"; shift 2 ;;
        --selftest) SELFTEST=1; shift ;;
        -h|--help)  sed -n '2,/^set -u/p' "$0" | sed '$d'; exit 0 ;;
        *) echo "skill-lint: 未知參數 $1" >&2; exit 2 ;;
    esac
done
total=0; bad=0

lint_one() { # lint_one <SKILL.md> → 違規逐行「S<n>: <file>:<line>: msg」;rc 0/1
    local f="$1" dir name
    dir="$(basename "$(dirname "$f")")"
    awk -v dir="$dir" -v f="$f" '
        function err(code, ln, msg) { printf "%s: %s:%d: %s\n", code, f, ln, msg; bad++ }
        NR == 1 { if ($0 != "---") err("S1", NR, "第一行必須是 front-matter 的 ---"); next }
        NR > 1 && /^---$/ { fm = 1; next }   # 不可 exit:本文從這裡才開始(2026-12-22 selftest 抓到:exit 讓五支既有 skill 假綠)
        !fm {
            if ($0 ~ /^name:/) { name = $0; sub(/^name:[[:space:]]*/, "", name); if (name != dir) err("S1", NR, "name=" name " ≠ 目錄 " dir) }
            if ($0 ~ /^description:/) { desc = $0; if (desc !~ /觸發時機/) err("S1", NR, "description 必須含「觸發時機」(skill 何時載入的契約)"); if (length(desc) < 40) err("S1", NR, "description 過短") }
            next
        }
        fm {
            if ($0 ~ /^```/) { fence = !fence; next }   # 圍欄程式碼塊:不是規則本文,也不算引證(2026-12-23 子代理回報的 S3 盲點)
            if (fence) next
            # S2:repo 路徑必須存在(去掉尾巴標點與 #錨點)
            line = $0
            while (match(line, /(tools|builder|tests|docs|patches|\.agents)\/[A-Za-z0-9_.\/-]*[A-Za-z0-9_]/)) {
                p = substr(line, RSTART, RLENGTH); nxt = substr(line, RSTART + RLENGTH, 1)
                sub(/#.*$/, "", p)
                # 樣板 / glob 片段(tools/make_<n>_…、docs/regression-baseline-*.md)不是路徑:後接 < 或 * 即略
                if (nxt != "<" && nxt != "*" && substr(line, RSTART + RLENGTH, 2) != "-*" && substr(line, RSTART + RLENGTH, 2) != "-<") { cmd = "[ -e \"" p "\" ]"; if (system(cmd) != 0) err("S2", NR, "路徑不存在:" p) }
                line = substr(line, RSTART + RLENGTH)
            }
            # S3:編號規則必須引用證據(日期 / repo 路徑 / fixture / 閘)— 證據可落在同一條規則的縮排續行
            # (規則本體 → 往下所有縮排續行,直到下一條規則 / 非縮排行 / 空行為止)
            if ($0 ~ /^[[:space:]]*[0-9]+\. /) {
                if (pending) err("S3", pending, pendmsg)
                if ($0 ~ /20[0-9][0-9]-[0-9][0-9]-[0-9][0-9]|(tools|builder|tests|docs|patches|\.agents)\/|閘|gate|selftest|lint|verify|fixture/) pending = 0
                else { pending = NR; pendmsg = "編號規則未引用證據(日期 / repo 路徑 / fixture / 閘)" }
            } else if (pending) {
                if ($0 ~ /^[[:space:]]+[^[:space:]]/ && $0 ~ /20[0-9][0-9]-[0-9][0-9]-[0-9][0-9]|(tools|builder|tests|docs|patches|\.agents)\/|閘|gate|selftest|lint|verify|fixture/) pending = 0
                else if ($0 !~ /^[[:space:]]+[^[:space:]]/) { err("S3", pending, pendmsg); pending = 0 }
            }
            # S4:提到的 skill 必須存在
            s = $0
            # skill 參照 = 反引號包住的 eda-xxx,且不是 tools/eda-xxx.sh 工具、不是 volume / 映像名
            while (match(s, /`eda-[a-z0-9-]+`/)) {
                sk = substr(s, RSTART + 1, RLENGTH - 2)
                if (sk !~ /u22gcc13|u24|ccache|prereq|^eda-cad-builder$/ && system("[ -e \"tools/" sk ".sh\" ] || [ -d \".agents/skills/" sk "\" ]") != 0) err("S4", NR, "skill 不存在:.agents/skills/" sk)
                s = substr(s, RSTART + RLENGTH)
            }
        }
        END { if (pending) err("S3", pending, pendmsg); if (!fm) err("S1", 1, "front-matter 沒有結尾的 ---"); if (bad > 0) exit 1 }
    ' "$f"
}

if [ "$SELFTEST" -eq 1 ]; then
    t="$(mktemp -d "${TMPDIR:-/tmp}/skill-lint.XXXXXX")"; n=0; pass=0
    mk() { mkdir -p "$t/$1"; cat > "$t/$1/SKILL.md"; }
    run() { # run <desc> <skill> <expect-code 或空 = 正控>
        local desc="$1" sk="$2" code="$3" out rc
        out="$(lint_one "$t/$sk/SKILL.md" 2>&1)"; rc=$?; n=$((n+1))
        if [ -z "$code" ]; then
            if [ "$rc" -eq 0 ] && [ -z "$out" ]; then echo "PASS: 正控「${desc}」"; pass=$((pass+1)); else echo "FAIL: 正控「${desc}」應綠(rc=${rc}):$out"; fi
        elif printf '%s' "$out" | grep -q "^$code:"; then echo "PASS: 負控「${desc}」→ $code"; pass=$((pass+1))
        else echo "FAIL: 負控「${desc}」期望 $code,得:$out"; fi
    }
    mk good <<'EOF'
---
name: good
description: 測試用 skill。觸發時機:任何 >10 分鐘的執行。
---
# good
1. 啟動只用 `tools/eda-run.sh`(2026-12-20 事故)
2. 收尾走 `tools/eda-resume.sh`,規則見 `eda-dispatch`
EOF
    mk badname <<'EOF'
---
name: other
description: 這是夠長的測試描述,用來通過 S1 的長度與觸發時機檢查。觸發時機:只在 selftest。
---
# x
EOF
    mk notrigger <<'EOF'
---
name: notrigger
description: 沒有觸發契約的描述
---
# x
EOF
    mk badpath <<'EOF'
---
name: badpath
description: 這是夠長的測試描述,用來通過 S1 的長度與觸發時機檢查。觸發時機:只在 selftest。
---
1. 跑 `tools/does-not-exist.sh`(2026-12-22)
EOF
    mk nocite <<'EOF'
---
name: nocite
description: 這是夠長的測試描述,用來通過 S1 的長度與觸發時機檢查。觸發時機:只在 selftest。
---
1. 一定要小心
2. 要小心
EOF
    mk fencecite <<'EOF'
---
name: fencecite
description: 這是夠長的測試描述,用來通過 S1 的長度與觸發時機檢查。觸發時機:只在 selftest。
---
1. 一定要小心
```
tools/eda-run.sh
```
2. 要小心
EOF
    mk badskill <<'EOF'
---
name: badskill
description: 這是夠長的測試描述,用來通過 S1 的長度與觸發時機檢查。觸發時機:只在 selftest。
---
參見 `eda-nope-skill`
EOF
    run "合法 skill"        good       ""
    run "name ≠ 目錄"       badname    S1
    run "description 無觸發時機" notrigger S1
    run "路徑不存在"        badpath    S2
    run "編號規則無證據"    nocite     S3
    run "引用不存在的 skill" badskill   S4
    run "無證據規則後接含路徑的程式碼塊" fencecite S3
    rm -rf "$t"
    echo "skill-lint selftest: $pass / $n"
    [ "$pass" -eq "$n" ]
    exit $?
fi

if [ -n "$ONLY" ]; then lint_one "$ONLY"; exit $?; fi
for d in "$SKILLS"/*/; do
    f="$d/SKILL.md"; [ -f "$f" ] || { echo "S0: $f 缺 SKILL.md"; bad=$((bad+1)); continue; }
    total=$((total+1))
    out="$(lint_one "$f" 2>&1)"; rc=$?
    if [ "$rc" -ne 0 ]; then bad=$((bad+1)); printf '%s\n' "$out"; else echo "PASS: $(basename "$d")"; fi
done
echo "skill-lint: $total skills, $((total-bad)) pass, $bad fail"
[ "$bad" -eq 0 ]
