#!/usr/bin/env bash
# ngspice-sky130 verifier — ADB(Analog Design Bench)轉錄題的隔離電氣驗證。
# 契約(對齊官方 tests/test.sh + verify.py 形態):agent 交單檔 SPICE 網表
# (solution/circuit.spi),verifier 做 (1) 結構閘(官方 check_circuit.py 的
# 輕量本家版:subckt 名 + 埠面 + 全裝置 = sky130_fd_pr__* 或網表內自訂 subckt)
# (2) 跑 taskpack private/checks.py(官方 verify.py 的轉錄:15 PVT×VCM 點、
# ngspice 逐點模擬、5 閘電氣判準)。
# 參數由 ab.py 以 env 傳入:
#   AB_TB     = private 目錄(benches/ + checks.py + utils.py)
#   AB_TOP    = 網表 subckt 名
#   AB_PORTS  = 空白分隔的埠清單(含 escaped 名,如 S<2>)
#   AB_DUTS   = agent 產物(solution/circuit.spi;ab.py 已展開 glob)
#   AB_LOG    = log 路徑;AB_EXPECT = 成功行 regex(預設 ^PASS checks=)
# 執行契約:由 ab.py 在 stage 環境下呼叫(PATH = stage bin)。
set -e
REPO="$(cd "$(dirname "$0")/../../.." && pwd)"
STAGE_BIN="$(cd "$REPO/output/stage/bin" && pwd)"
W="$(mktemp -d)"
trap 'rm -rf "$W"' EXIT
: "${AB_TB:?}" "${AB_TOP:?}" "${AB_LOG:?}" "${AB_DUTS:?}"
NET="$(echo $AB_DUTS | awk '{print $1}')"
[ -f "$NET" ] || { echo "agent 網表不存在:$NET" >&2; exit 1; }
# ADB 題型用連續模型(官方 verifier = /opt/sky130/continuous):超寬裝置
# 無箱可查(binned lib 會 "could not find a valid modelname");PDK 樹內建
# combined/continuous 面照搬其形,缺時退回標準 binned lib(小幾何題仍可跑)
PDK_LIB="$REPO/output/stage/share/pdk/sky130/sky130A/libs.tech/combined/continuous/sky130.lib.spice"
[ -f "$PDK_LIB" ] || PDK_LIB="$REPO/output/stage/share/pdk/sky130/sky130A/libs.tech/ngspice/sky130.lib.spice"
[ -f "$PDK_LIB" ] || { echo "sky130 ngspice corner lib 缺(pdk-sky130 external)" >&2; exit 1; }
ls "$AB_TB"/benches/*.spi >/dev/null 2>&1 || { echo "AB_TB 無 benches/*.spi" >&2; exit 1; }
[ -f "$AB_TB/checks.py" ] || { echo "AB_TB 無 checks.py" >&2; exit 1; }

# ── 結構閘(subckt 名 + 埠面 + sky130 裝置面;check_circuit.py 輕量本家版)──
"$STAGE_BIN/python3" - "$NET" "$AB_TOP" "$AB_PORTS" >> "$AB_LOG" <<'PYEOF'
import re, sys
net, top, ports = sys.argv[1], sys.argv[2], sys.argv[3]
src = open(net).read()
def unescape(p):   # S\<2\> → S<2>(網表層跳脫統一)
    return p.replace('\\<', '<').replace('\\>', '>')
want = {unescape(p) for p in ports.split()}
m = re.search(r'^\s*\.subckt\s+' + re.escape(top) + r'\s+(.*)$', src, re.I | re.M)
if not m:
    print(f"INVALID_NETLIST: .subckt {top} 不存在"); sys.exit(1)
got = {unescape(x) for x in m.group(1).split()}
if got != want:
    print(f"INVALID_NETLIST: 埠面不符 缺={sorted(want-got)} 多={sorted(got-want)}")
    sys.exit(1)
defined = set(re.findall(r'^\s*\.subckt\s+(\S+)', src, re.I | re.M))
inst = re.findall(r'^\s*[Xx]\S*\s+\S+\s+(.*)$', src, re.M)   # XI17 緊寫例化名
models = set()
for line in inst:
    toks = [t for t in line.split() if '=' not in t]
    if toks:
        models.add(toks[-1])   # 末個非參數 token = 例化的 subckt/model 名
foreign = sorted(x for x in models if x not in defined
                 and not x.startswith('sky130_fd_pr__'))
if foreign:
    print("INVALID_NETLIST: 非sky130裝置/未定義subckt = %s" % foreign)
    sys.exit(1)
print(f"STRUCT-OK subckt={top} ports={len(want)} devices={len(models)}")
PYEOF
if ! grep -q "^STRUCT-OK" "$AB_LOG"; then
    echo "FAIL struct-gate" | tee -a "$AB_LOG"
    exit 1
fi

# ── 電氣閘:官方 verify.py 轉錄(15 PVT×VCM 點 × ngspice × 5 判準)────────
export ADB_MODEL="$PDK_LIB"
export ADB_NGSPICE="$STAGE_BIN/ngspice"
export ADB_SOLUTION="$(cd "$(dirname "$NET")" && pwd)/$(basename "$NET")"
export ADB_DIR="$(cd "$AB_TB" && pwd)"
export ADB_OUT="$PWD"
if ! "$STAGE_BIN/python3" "$AB_TB/checks.py" >> "$AB_LOG" 2>&1; then
    echo "FAIL checks.py 執行失敗(見 log)" | tee -a "$AB_LOG"
    exit 1
fi
grep -qE "${AB_EXPECT:-^PASS checks=}" "$AB_LOG"
