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
#   AB_TRACE_DIR = 可選;設了 = 每次模擬多帶一個 `$dumpvars(1, <top>)` 的 dump 模組
#                 (第二個 root,iverilog 13 無 bind → 以 -s 多選一棵樹),VCD 寫到
#                 <AB_TRACE_DIR>/trace-<tag>.vcd(路徑經 +ab_trace plusarg 傳入);
#                 log 前後加 AB-TRACE-BEGIN/END 標記行 → feedback 的「失敗情境」
#                 (SL5-b ③:頂層訊號在失敗點前的變化 = agent 可重現的刺激面)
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
import gzip
import os
import random
import shutil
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
ap.add_argument("--trace-dir", default=None)   # 設了 = 開 VCD 追蹤(第二 root ab_dump)
ap.add_argument("duts", nargs="+")
a = ap.parse_args()
params = dict(kv.split("=", 1) for kv in a.param)
os.makedirs(a.work, exist_ok=True)
# 追蹤面:dump 模組是自己的 root(`-s ab_dump`),只傾印 <top> 這一層(埠 + 頂層
# 內部訊號;子模組內部不傾印 → 檔案小、內容 = 交付設計的公開介面面)。路徑走
# plusarg(不是寫死進模組)→ 同一 build 的 sweep 逐跑各自落檔。不帶 +ab_trace 時
# 不開檔 = 追蹤關閉、行為同前。runner 關 waves 時 vvp 命令列尾帶 `-none`
# (= vvp 內建 dump 全停,連 $dumpfile 也 "dumping is suppressed")→ 以 PATH 前置
# 的 vvp 包裝濾掉該旗標(其餘參數原樣轉真 vvp)。
TRACE_SRC = os.path.join(a.work, "ab_dump.sv")
BUILD_ARGS = []
EXTRA_SRC = []
if a.trace_dir:
    real_vvp = shutil.which("vvp")
    assert real_vvp, "vvp 不在 PATH"
    bin_dir = a.work.rstrip("/") + "-bin"
    os.makedirs(bin_dir, exist_ok=True)
    with open(os.path.join(bin_dir, "vvp"), "w") as f:
        f.write('#!/usr/bin/env bash\nargs=(); for a in "$@"; do [ "$a" = "-none" ] || args+=("$a"); done\n'
                'exec %s "${args[@]}"\n' % real_vvp)
    os.chmod(os.path.join(bin_dir, "vvp"), 0o755)
    os.environ["PATH"] = bin_dir + os.pathsep + os.environ["PATH"]
    with open(TRACE_SRC, "w") as f:
        dump_src = (
            "module ab_dump;\n"
            "initial begin\n"
            "  string f;\n"
            '  if ($value$plusargs("ab_trace=%s", f)) begin $dumpfile(f); $dumpvars(1, @TOP@); end\n'
            "end\n"
            "endmodule\n").replace("@TOP@", a.top)
        f.write(dump_src)
    BUILD_ARGS = ["-s", "ab_dump"]
    EXTRA_SRC = [TRACE_SRC]
# runner 會以 driver 的 sys.path 覆寫 sim 子程序的 PYTHONPATH(runner.py
# _set_env)— TB 目錄必須先進 sys.path,否則 test module 永遠 import 不到
sys.path.insert(0, a.tbdir)
r = get_runner("icarus")
# timescale:CVDP TB 以 ns 為單位 Timer;DUT 無 timescale 時 iverilog 給 1s 精度
# 會炸 → 1ns/1ps(官方 test_runner 的 ("1ns","1ps") 慣例 = ps 精度超集)
TS = ("1ns", "1ps")


def build(bp):
    r.build(sources=a.src + a.duts + EXTRA_SRC, hdl_toplevel=a.top, build_dir=a.work,
            parameters=bp, timescale=TS, always=True, build_args=BUILD_ARGS)


def export_env(extra):
    # TB 讀 runner 私傳 env 的官方形態:verbatim(WIDTH=…)+ PARAM_ 前綴
    env = {"COCOTB_RESOLVE_X": "ZEROS"}
    for k, v in params.items():
        env.setdefault(k, str(v))
        env.setdefault("PARAM_" + k, str(v))
    env.update(extra or {})
    return env


def shrink_trace(path):
    """> 1 MiB 的 VCD 改存 .vcd.gz(feedback 以 gzip.open 讀);失敗就留原檔。"""
    try:
        if os.path.isfile(path) and os.path.getsize(path) > (1 << 20):
            with open(path, "rb") as src, gzip.open(path + ".gz", "wb", compresslevel=6) as dst:
                shutil.copyfileobj(src, dst)
            os.remove(path)
            return path + ".gz"
    except OSError:
        pass
    return path


def run_once(plusargs, tag, build_params):
    trace = os.path.join(a.trace_dir, "trace-%s.vcd" % tag) if a.trace_dir else None
    if trace:
        plusargs = list(plusargs) + ["+ab_trace=" + trace]
    if build_params is not None:
        build(build_params)
    # 標記行:feedback 據此把 regression 的失敗時刻對到該跑的 VCD
    print("AB-TRACE-BEGIN %s" % (trace or "-"), flush=True)
    r.test(hdl_toplevel=a.top, test_module=a.modules, build_dir=a.work,
           test_dir=a.work, seed=20261213, plusargs=plusargs, results_xml=tag,
           extra_env=export_env(None))
    if trace:
        trace = shrink_trace(trace)   # 長模擬(1 Hz 時脈題)sweep 逐檔可到 10 MB+ → gzip
    print("AB-TRACE-END %s" % (trace or "-"), flush=True)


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
    build(params)
    for i in range(sweeps):
        t, f, e = run_once([f"+{name}={rng.randint(lo, hi)}"],
                           f"results_{i}.xml", None)
        T, F, E = T + t, F + f, E + e
else:    # 自含 TB(TB 內部掃向量)→ 單跑
    build(params)
    T, F, E = run_once([], "results.xml", None)
if T > 0 and F == 0 and E == 0:
    print(f"PASS tests={T} failures={F} errors={E}")
else:
    print(f"FAIL tests={T} failures={F} errors={E}")
EOF
{
    PYTHONPATH="$V${PYTHONPATH:+:$PYTHONPATH}" \
        python3 "$W/driver.py" --work "$W/sim" --top "$AB_TOP" --modules "$mods" \
        --tbdir "$AB_TB" ${AB_TRACE_DIR:+--trace-dir "$AB_TRACE_DIR"} $src_args $param_args $AB_DUTS
} >> "$AB_LOG" 2>&1
grep -qE "${AB_EXPECT:-^PASS tests=}" "$AB_LOG"
