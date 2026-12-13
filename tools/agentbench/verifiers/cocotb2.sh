#!/usr/bin/env bash
# cocotb2 verifier — cocotb 2.0.1 variant × icarus runner(官方路;CVDP 自帶的
# test_runner.py 同款形態:build 一次 + sweep test)。參數由 ab.py 以 env 傳入:
#   AB_TB       = private TB 目錄(test_*.py = cocotb test modules;全目錄進 PYTHONPATH)
#   AB_TOP      = HDL toplevel 名
#   AB_DUTS     = agent 產物(空白分隔的 .sv/.v 清單;ab.py 已展開 glob)
#   AB_SRCS     = 固定依賴源(空白分隔絕對路徑;CVDP 多檔案題的 context 依賴,
#                 task.yaml verifier srcs 欄 — agent 不可改,與 DUT 一併編譯)
#   AB_LOG      = log 路徑;AB_EXPECT = 成功行 regex(預設 ^PASS tests=)
#   AB_PARAMS   = "K=V" 空白分隔的 build parameters(CVDP test_runner 參數面;
#                 另以同名 env + PARAM_ 前綴 env 匯出給 sim 子程序 — TB 讀
#                 os.getenv("WIDTH")/os.getenv("PARAM_DATA_WIDTH") 的官方形態)
#   AB_PARAMSWEEP = "K v1 v2 …"(多組態題:官方 parametrize 多值 / for VAR in […]
#                 逐值 build+test 計總;與 AB_PLUSARGS 互斥 — 轉錄面無併存題)
#   AB_PLUSARGS = "NAME LO HI"(TB 吃 cocotb.plusargs[NAME] 時,verifier 以
#                 seed 固定的 RNG sweep LO..HI 共 AB_SWEEPS 次 — CVDP 官方 =
#                 pytest parametrize ×10 隨機向量,同款覆蓋、決定性序列)
#   AB_SWEEPS   = sweep 次數(預設 10)
# 判準 = results.xml 機判(全 sweep tests>0 且 failures=0 且 errors=0;cocotb
# runner 的官方判定介面),成功行寫進 AB_LOG 供 expect 對拍。
# 執行契約:由 ab.py 在 stage 環境下呼叫(PATH = stage bin;runner 自己補
# PYGPI_PYTHON_BIN / LIBPYTHON_LOC — verify.sh cocotb2 最小 fixture 同款)。
set -e
REPO="$(cd "$(dirname "$0")/../../.." && pwd)"
V="$REPO/_variants/cocotb2"
W="$(mktemp -d)"
trap 'rm -rf "$W"' EXIT
: "${AB_TB:?}" "${AB_TOP:?}" "${AB_LOG:?}" "${AB_DUTS:?}"
[ -d "$V" ] || { echo "cocotb2 variant 未建置(_variants/cocotb2)— 跑 builder/cocotb2-variant.sh" >&2; exit 1; }
[ -d "$AB_TB" ] || { echo "AB_TB 需為目錄(cocotb TB + harness_library)" >&2; exit 1; }
ls "$AB_TB"/test_*.py >/dev/null 2>&1 || { echo "AB_TB 無 test_*.py" >&2; exit 1; }
# test modules = TB 目錄的 test_*.py 檔名 stem(CVDP .env 的 MODULE 欄同款)
mods="$(printf '%s\n' "$AB_TB"/test_*.py | xargs -n1 basename | sed 's/\.py$//' | paste -sd, -)"
# AB_PARAMS "K=V K=V" → driver 的 --param 重複旗標
param_args=""
for kv in ${AB_PARAMS:-}; do param_args="$param_args --param $kv"; done
# AB_SRCS → driver 的 --src 重複旗標(固定依賴,絕對路徑)
src_args=""
for f in ${AB_SRCS:-}; do src_args="$src_args --src $f"; done
cat > "$W/driver.py" <<'EOF'
import argparse
import os
import random
import sys
import xml.etree.ElementTree as ET

from cocotb_tools.runner import get_runner   # cocotb 2.0:runner 在 cocotb_tools

ap = argparse.ArgumentParser()
ap.add_argument("--work", required=True)
ap.add_argument("--top", required=True)
ap.add_argument("--modules", required=True)
ap.add_argument("--tbdir", required=True)   # private TB 目錄(test_*.py 模組面)
ap.add_argument("--src", action="append", default=[])   # 固定依賴源(依賴題)
ap.add_argument("--param", action="append", default=[])
ap.add_argument("duts", nargs="+")
a = ap.parse_args()
params = dict(kv.split("=", 1) for kv in a.param)
os.makedirs(a.work, exist_ok=True)
# runner 會以 driver 的 sys.path 覆寫 sim 子程序的 PYTHONPATH(runner.py
# _set_env)— TB 目錄必須先進 sys.path,否則 test module 永遠 import 不到
sys.path.insert(0, a.tbdir)
r = get_runner("icarus")
# timescale:CVDP TB 以 ns 為單位 Timer;DUT 無 timescale 時 iverilog 給 1s 精度
# 會炸 → 1ns/1ps(官方 test_runner 的 ("1ns","1ps") 慣例 = ps 精度超集)
TS = ("1ns", "1ps")


def export_env(extra):
    # TB 讀 runner 私傳 env 的官方形態:verbatim(WIDTH=…)+ PARAM_ 前綴
    env = {"COCOTB_RESOLVE_X": "ZEROS"}
    for k, v in params.items():
        env.setdefault(k, str(v))
        env.setdefault("PARAM_" + k, str(v))
    env.update(extra or {})
    return env


def run_once(plusargs, tag, build_params):
    if build_params is not None:
        r.build(sources=a.src + a.duts, hdl_toplevel=a.top, build_dir=a.work,
                parameters=build_params, timescale=TS, always=True)
    r.test(hdl_toplevel=a.top, test_module=a.modules, build_dir=a.work,
           test_dir=a.work, seed=20261213, plusargs=plusargs, results_xml=tag,
           extra_env=export_env(None))
    # 鑑別筆記:cocotb 2.0 的 XUnit 不寫 testsuite 層 tests/failures/errors
    # 屬性(1.9 有)→ 判準 = 數 <testcase> 與其 <failure>/<error> 子元素
    try:
        root = ET.parse(os.path.join(a.work, tag)).getroot()
    except FileNotFoundError:
        # sim 沒跑到寫 results.xml(例:TB import 失敗;2.0.1 錯誤路徑還會先
        # 炸內部 AttributeError 蓋掉真訊息)— 記 0/1/1 = FAIL
        return (0, 1, 1)
    t = len(root.findall(".//testcase"))
    f = len(root.findall(".//testcase/failure"))
    e = len(root.findall(".//testcase/error"))
    return (t, f, e)


T = F = E = 0
ps = os.environ.get("AB_PARAMSWEEP", "").strip()
pa = os.environ.get("AB_PLUSARGS", "").strip()
if ps:   # 多組態:官方 parametrize 多值 / for 迴圈逐值 build+test
    toks = ps.split()
    if "=" in toks[0]:   # sets 形:"K1=a,K2=b K1=c,K2=d"(多參數 tuple 逐值)
        for i, st in enumerate(toks):
            bp = dict(params)
            for kv in st.split(","):
                k, v = kv.split("=", 1)
                bp[k] = v
            t, f, e = run_once([], "results_s%d.xml" % i, bp)
            T, F, E = T + t, F + f, E + e
    else:                # 單參數形:"K v1 v2 …"
        k, vals = toks[0], toks[1:]
        for v in vals:
            t, f, e = run_once([], "results_%s_%s.xml" % (k, v), dict(params, **{k: v}))
            T, F, E = T + t, F + f, E + e
elif pa:   # "NAME LO HI" → sweep(官方 = pytest parametrize ×10 隨機向量)
    name, lo, hi = pa.split()
    lo, hi = int(lo), int(hi)
    sweeps = int(os.environ.get("AB_SWEEPS", "10"))
    rng = random.Random(20261213)   # 向量序列 seed 固定 → 兩次 run 零差
    r.build(sources=a.src + a.duts, hdl_toplevel=a.top, build_dir=a.work,
            parameters=params, timescale=TS, always=True)
    for i in range(sweeps):
        t, f, e = run_once([f"+{name}={rng.randint(lo, hi)}"],
                           f"results_{i}.xml", None)
        T, F, E = T + t, F + f, E + e
else:    # 自含 TB(TB 內部掃向量)→ 單跑
    r.build(sources=a.src + a.duts, hdl_toplevel=a.top, build_dir=a.work,
            parameters=params, timescale=TS, always=True)
    T, F, E = run_once([], "results.xml", None)
if T > 0 and F == 0 and E == 0:
    print(f"PASS tests={T} failures={F} errors={E}")
else:
    print(f"FAIL tests={T} failures={F} errors={E}")
EOF
{
    PYTHONPATH="$V${PYTHONPATH:+:$PYTHONPATH}" \
        python3 "$W/driver.py" --work "$W/sim" --top "$AB_TOP" --modules "$mods" \
        --tbdir "$AB_TB" $src_args $param_args $AB_DUTS
} >> "$AB_LOG" 2>&1
grep -qE "${AB_EXPECT:-^PASS tests=}" "$AB_LOG"
