#!/usr/bin/env bash
# tools/agentbench/sdl5-reverify.sh — SDL5 量測管線零差檢查:對帳本裡每個已收案交付重跑 verify + 洩漏稽核,比對 verdict / class / leak
#
#   tools/agentbench/sdl5-reverify.sh [ledger.tsv] [results-root]
#
# 不寫帳本、不碰工作目錄裡的 verify.log / leak.log(原始證據不動);結果落另一個 results root。
# 任一差異 → exit 1 並列出;全部一致 → 印 ZERO-DIFF。相容性:bash 3.2;每個判定「寫檔再讀」。
cd "$(dirname "$0")/../.." || exit 2
source builder/common.sh; set +e; export PATH="$STAGE_ROOT/bin:$PATH"   # 與 agent-collect.sh 同環境:bare python3 = stage python(有 yaml)
LED="${1:-_builds/sdl5/ledger.tsv}"; RES="${2:-_builds/sdl5/results-reverify}"
mkdir -p "$RES"; DIFFS=0; N=0
LIST=$(mktemp); awk -F'\t' '$3 ~ /^[0-9]+$/ && ($4=="PASS"||$4=="FAIL"){print $1"\t"$2"\t"$4"\t"$5"\t"$6}' "$LED" > "$LIST"
while IFS=$'\t' read -r t a v c lk; do
    W="_builds/sdl5/$t/$a"; PACK="tools/agentbench/taskpack/cvdp/$t"
    [ -d "$W/solution" ] || { echo "DIFF $t/$a: 工作目錄不存在"; DIFFS=$((DIFFS+1)); continue; }
    N=$((N+1))
    bash -c 'source builder/common.sh; export PATH="$STAGE_ROOT/bin:$PATH"; python3 tools/agentbench/ab.py verify "$1" "$2/solution" --agent "sdl5/$3" --results "$4" --notes "$3"' _ "$PACK" "$W" "$a" "$RES" > "$RES/$t.$a.verify.out" 2>&1
    rj=$(ls -t "$RES"/*/"$t"/sdl5/"$a"/*/result.json 2>/dev/null | head -1)
    if [ -z "$rj" ]; then nv="no-result"; nc="-"; else
        read -r nv nc <<< "$(python3 - "$rj" <<'PY'
import json, sys
r = json.load(open(sys.argv[1])); ms = r.get('metrics') or []
print(r.get('overall', '?'), ms[0].get('class', '-') if ms else ('validity' if r.get('overall') == 'FAIL' else '-'))
PY
)"; fi
    nlk="clean"; python3 tools/agentbench/ab.py check --strict-no-public --roots "$PACK" --targets "$W/solution" > "$RES/$t.$a.leak.out" 2>&1 || nlk="LEAK"
    if [ "$nv" = "$v" ] && [ "$nc" = "$c" ] && [ "$nlk" = "$lk" ]; then echo "OK   $t/$a $v/$c/$lk"; else echo "DIFF $t/$a: ledger=$v/$c/$lk reverify=$nv/$nc/$nlk"; DIFFS=$((DIFFS+1)); fi
done < "$LIST"
rm -f "$LIST"
echo "== reverify: $N deliveries, $DIFFS diff =="
[ "$DIFFS" = "0" ] && echo ZERO-DIFF && exit 0
exit 1
