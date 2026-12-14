#!/usr/bin/env bash
# cid007-synth verifier — CVDP cid007 synth 面(官方 docker-compose 第二 service =
# pytest synth.py 的忠實轉錄;SL3-B)。參數由 ab.py 以 env 傳入:
#   AB_TB       = private/face 目錄(產生器轉錄;agent 不可見):
#                   synth.tcl    官方 synth.tcl 原文,只改路徑前綴(/code/rtl→rtl、
#                                /code/rundir→rundir、/code/scripts→scripts),判準零改動
#                   synth.judge  KEY=VALUE 判決檔(逐題自官方 synth.py 代碼解析):
#                                MODE=percent|any-pct|any|none、STRICT_REGEX、ASSERT_RC、
#                                IMPROVEMENTS="k …"、PCT_<K>、TOP、SRCS
#                   before/      起點設計快照(context 全檔)= 本工具鏈的 before 基線
#   AB_TOP      = HDL toplevel 名
#   AB_DUTS     = agent 產物(空白分隔的 .sv 清單;ab.py 已展開 glob)
#   AB_SRCS     = 固定依賴源(空白分隔絕對路徑;task.yaml verifier srcs 欄 — agent 不可改)
#   AB_LOG      = log 路徑;AB_EXPECT = 成功行 regex(預設 ^PASS)
# 判準(= 官方 synth.py 的 test_yosys,逐題軸由 synth.judge 給):
#   1. 同一份 synth.tcl 跑兩次 `yosys -s synth.tcl -l rundir/synth.log`:
#      before = private/face/before 快照;after = AB_DUTS + AB_SRCS(佈局 rtl/)
#   2. ASSERT_RC=1 → after 的 yosys rc 必為 0(官方 `assert synth_error == 0`)
#   3. after log 逐行 lowercase 掃 error — STRICT_REGEX=1:
#      re.search(r'\berror\b[:;.\s]');否則子串 "error"(官方僅此兩形)
#   4. stats = log 最後一個 stat 區塊(官方 last-write-wins 的同義;yosys 0.71+ 有
#      submodule 時 = `=== design hierarchy ===` 的總計,單模組題 = top 的 Local Count)。
#      雙格式解析:舊版 `Number of <k>: N` / 緊湊版 `N <k>`;緊湊格式省略零值
#      (`- <k>` 行或整行缺席 = 0,鍵須在 stat 字彙內;無 stat 區塊 / 字彙外 = 缺鍵 → FAIL)。
#      MODE=percent:每鍵 after < before 且降幅 ≥ PCT_<K>(全過才過)
#            any-pct:任一鍵 after < before 且降幅 ≥ PCT_<K> 即過
#            any    :任一鍵 after < before 即過
#            none   :不比改善(官方改善段整段註解掉;log 無 error 即過)
#      降幅 = ((before - after) / before) * 100(與官方同式 → 同浮點)。
# 已記差異:.env 的 CELLS / WIRES 是官方 yosys(版本不可考)的絕對值,本工具鏈 stat
#   為緊湊格式且數值不同 → 不作判準;基線 = 當場以本工具鏈重綜合 before 設計(同工具
#   鏈量 before / after,改善比例才可比)。官方值記在 synth.judge 的 OFFICIAL_* 供查。
# log 行的 class 語意(ab.py _classify_metric):
#   `PASS cid007-synth …`            → pass
#   `FAIL: cid007-synth <reason>`    → tb-fail(agent 解不合判準;診斷行內縮兩格)
#   `HARNESS cid007-synth <reason>`  → harness-error(before 設計在本工具鏈綜合失敗 /
#                                     判決檔不全 = 題目或工具鏈側,非 agent 責任;產生器
#                                     的隔離煙囪會擋掉這種題)
# 執行契約:由 ab.py 在 stage 環境下呼叫(PATH 含 stage bin;yosys / python3 另以
#   REPO 相對的 output/stage/bin 優先)。產物落 mktemp 沙箱,完了即刪;判決一律讀
#   log 檔再判(不靠管道早退)。
set -e
REPO="$(cd "$(dirname "$0")/../../.." && pwd)"
STAGE_BIN="$REPO/output/stage/bin"
YOSYS="yosys"
if [ -x "$STAGE_BIN/yosys" ]; then YOSYS="$STAGE_BIN/yosys"; fi
PY="python3"
if [ -x "$STAGE_BIN/python3" ]; then PY="$STAGE_BIN/python3"; fi
# 沙箱只在結束時清(判決段先把結果寫進 AB_LOG);路徑取正規化實體路徑
# (TMPDIR 帶尾斜線時 mktemp 會生出 `//`,與工具輸出的路徑字串對不起來)
W="$(mktemp -d "${TMPDIR:-/tmp}/ab-cid007-synth.XXXXXX")"
trap 'rm -rf "$W"' EXIT
W="$(cd "$W" && pwd -P)"
: "${AB_TB:?}" "${AB_TOP:?}" "${AB_LOG:?}" "${AB_DUTS:?}"
F="$AB_TB"
[ -d "$F" ] || { echo "HARNESS cid007-synth AB_TB 不是目錄" >> "$AB_LOG"; exit 1; }
for x in synth.tcl synth.judge; do
    [ -f "$F/$x" ] || { echo "HARNESS cid007-synth private/face 缺 $x" >> "$AB_LOG"; exit 1; }
done
if [ ! -d "$F/before" ] || [ -z "$(ls "$F/before")" ]; then
    echo "HARNESS cid007-synth private/face/before 空(產生器未輸出起點設計快照)" >> "$AB_LOG"
    exit 1
fi
if ! command -v "$YOSYS" >/dev/null 2>&1; then
    echo "HARNESS cid007-synth 找不到 yosys($YOSYS)" >> "$AB_LOG"; exit 1
fi

# ── 佈局:before / after 各含 rtl/ rundir/ scripts/ + 同一份 synth.tcl ─────────────
# 官方容器:/code/rtl/*.sv = 設計檔、/code/rundir = log 與 netlist 落地、cwd = rundir。
for s in before after; do
    mkdir -p "$W/$s/rtl" "$W/$s/rundir" "$W/$s/scripts"
    cp "$F/synth.tcl" "$W/$s/synth.tcl"
done
for f in "$F"/before/*; do cp "$f" "$W/before/rtl/"; done
# after:agent 產物先、固定依賴後(同名 = 依賴勝 — deps 是不可改的固定檔)。官方 = 原地改
# /code/rtl/<top 檔>;路徑字串會進 yosys 的自動命名物件($<檔>:<行>$proc$N),檔名不同
# → 計數微差(2026-12-14 實測:同設計 512 vs 511 wires)→ agent 恰交付一檔時改名成
# 官方 toplevel 檔名(TOPFILE),before / after 的檔名字串才一致。
# shellcheck disable=SC2086 — AB_DUTS / AB_SRCS 是空白分隔的檔案清單(ab.py 已展開 glob)
topfile="$(sed -n 's/^TOPFILE=//p' "$F/synth.judge")"
n=0
only=""
for f in $AB_DUTS; do n=$((n + 1)); only="$f"; done
if [ "$n" -eq 1 ] && [ -n "$topfile" ] && [ "$(basename "$only")" != "$topfile" ]; then
    cp "$only" "$W/after/rtl/$topfile"
else
    for f in $AB_DUTS; do cp "$f" "$W/after/rtl/"; done
fi
for f in ${AB_SRCS:-}; do cp "$f" "$W/after/rtl/"; done
# 逐檔引數的 tcl(官方 `read_verilog -sv rtl/<檔>`,非 glob)且無 TOPFILE 可映射:該路徑
# 不存在、agent 恰交付一檔 → 以該檔充之;多檔 = 無法映射(不猜)。
for p in $(sed -n 's/^SRCS=//p' "$F/synth.judge"); do
    case "$p" in *'*'*|*'?'*|*'['*) continue ;; esac   # glob:yosys 自行展開
    case "$p" in rtl/*) ;; *) continue ;; esac
    if [ ! -f "$W/after/$p" ]; then
        n=0
        only=""
        for f in $AB_DUTS; do n=$((n + 1)); only="$f"; done
        if [ "$n" -ne 1 ]; then
            echo "HARNESS cid007-synth tcl 逐檔引數 $p 不存在且無法映射(agent 交付 $n 檔)" >> "$AB_LOG"
            exit 1
        fi
        cp "$only" "$W/after/$p"
    fi
done

# ── 綜合:同一份 synth.tcl 跑 before / after(rc 各自捕捉;set -e 下用 || 接)──────
rc_before=0
( cd "$W/before" && "$YOSYS" -s synth.tcl -l rundir/synth.log ) > "$W/before.stdout" 2>&1 \
    || rc_before=$?
rc_after=0
( cd "$W/after" && "$YOSYS" -s synth.tcl -l rundir/synth.log ) > "$W/after.stdout" 2>&1 \
    || rc_after=$?

# ── 判決:讀 synth.judge + 兩份 log → AB_LOG 行;exit 0 = PASS ────────────────────
"$PY" - "$F/synth.judge" "$W" "$AB_TOP" "$AB_LOG" "$rc_before" "$rc_after" <<'EOF'
import os
import re
import sys

judge_path, w, top, logp, rc_before, rc_after = sys.argv[1:7]
rc_before, rc_after = int(rc_before), int(rc_after)
STRICT_RE = re.compile(r'\berror\b[:;.\s]')       # 官方 parse_yosys_log 的正則形
ROW_OLD = re.compile(r'^\s+Number of ([a-z][a-z ]+?):\s+(\d+)\s*$')   # 舊版 yosys stat
ROW_NEW = re.compile(r'^\s+(\d+) ([a-z][a-z_ ]*)\s*$')                # 0.71+ 緊湊統計行
ROW_ZERO = re.compile(r'^\s+- ([a-z][a-z_ ]*)\s*$')                   # 緊湊格式零值行
# yosys stat 的字彙(緊湊格式的統計行名;舊版 = `Number of <同名字>`)
KNOWN = frozenset(('cells', 'wires', 'wire bits', 'public wires', 'public wire bits',
                   'ports', 'port bits', 'memories', 'memory bits', 'processes', 'submodules'))


def say(line):
    with open(logp, 'a') as f:
        f.write(line + '\n')


def squash(s):
    return ' '.join(s.split())[:160]


def harness(reason):
    # 題目 / 工具鏈側的問題(非 agent 責任):行首 HARNESS → ab.py 判 harness-error
    say('HARNESS cid007-synth %s' % reason)
    sys.exit(1)


def fail(reason, detail=()):
    say('FAIL: cid007-synth %s' % reason)
    for d in detail:                      # 內縮兩格:不改變 ab.py 的 class 判讀
        say('  | ' + squash(d))
    sys.exit(1)


J = {}
with open(judge_path) as f:
    for line in f:
        line = line.strip()
        if line and not line.startswith('#') and '=' in line:
            k, v = line.split('=', 1)
            J[k.strip()] = v.strip()
MODE, STRICT, RC = J.get('MODE'), J.get('STRICT_REGEX') == '1', J.get('ASSERT_RC') == '1'
if MODE not in ('percent', 'any-pct', 'any', 'none') or J.get('TOP') != top:
    harness('synth.judge 不合(MODE=%r TOP=%r vs AB_TOP=%r)' % (MODE, J.get('TOP'), top))
keys = J.get('IMPROVEMENTS', '').strip('"').split()
try:
    pct = {k: int(J.get('PCT_' + k.upper(), '0')) for k in keys}
except ValueError:
    harness('synth.judge PCT_* 非整數')
if MODE != 'none' and not keys:
    harness('synth.judge 無 IMPROVEMENTS')


def scan(path):
    """官方 error 掃描:逐行(含行尾換行)lowercase 後比對;回命中行(已去行尾)。"""
    hits = []
    with open(path, errors='replace') as f:
        for line in f:
            low = line.lower()
            if (STRICT_RE.search(low) if STRICT else 'error' in low):
                hits.append(line.rstrip('\n'))
    return hits


def stat_blocks(path):
    """log → [{key: value}](出現序)。區塊 = `=== <名> ===` 起;遇 `+----…` 標頭即重置
    (緊湊格式一個區塊內有兩段:前段是模組計數、後段才是統計;舊版無標頭 = 整塊)。
    統計行 = `N <鍵>`(數字後恰一個空白);cell 型別 / 模組明細行 `N   <名>` 不收。"""
    blocks, cur = [], None
    with open(path, errors='replace') as f:
        for line in f:
            line = line.rstrip('\n')
            if re.match(r'^=== .+ ===\s*$', line):
                if cur:
                    blocks.append(cur)
                cur = {}
            elif cur is not None:
                if re.match(r'^\s*\+-{5,}', line):
                    cur = {}
                    continue
                m = ROW_OLD.match(line)           # Number of <鍵>: N
                if m:
                    cur[m.group(1)] = int(m.group(2))
                    continue
                m = ROW_NEW.match(line)            # N <鍵>
                if m:
                    cur[m.group(2)] = int(m.group(1))
                    continue
                z = ROW_ZERO.match(line)           # - <鍵>(零值)
                if z:
                    cur[z.group(1)] = 0
    if cur:
        blocks.append(cur)
    return blocks


def stats(path):
    """最後一個 stat 區塊的 IMPROVEMENTS 鍵值;(缺鍵清單)。緊湊格式省略零值:最後區塊
    無該行且該鍵在 stat 字彙內 = 0;無 stat 區塊、或鍵不在字彙內 = 缺鍵(官方 KeyError
    的同義)。"""
    blocks = stat_blocks(path)
    last = blocks[-1] if blocks else {}
    out, missing = {}, []
    for k in keys:
        if k in last:
            out[k] = last[k]
        elif blocks and k in KNOWN:
            out[k] = 0
        else:
            missing.append(k)
    return out, missing


# before:基線健康(工具鏈 / 題目側)— 任一異常 = HARNESS
blog = os.path.join(w, 'before', 'rundir', 'synth.log')
if rc_before != 0 or not os.path.isfile(blog):
    harness('before-synth rc=%d(起點設計在本工具鏈綜合失敗)' % rc_before)
bh = scan(blog)
if bh:
    harness('before-log error(起點設計的 synth log 命中 error 掃描):%s' % squash(bh[0]))
bst, miss = stats(blog)
if miss:
    harness('before-stat-missing %s' % ','.join(miss))
zero = [k for k in keys if bst[k] == 0]
if zero:
    harness('before-zero %s(基線為 0 = 官方 ZeroDivisionError,題目無改善空間)' % ','.join(zero))

# after:agent 解
if RC and rc_after != 0:
    fail('yosys-rc=%d(ASSERT_RC=1)' % rc_after)
alog = os.path.join(w, 'after', 'rundir', 'synth.log')
if not os.path.isfile(alog):
    fail('no-log(yosys 未產 log;rc=%d)' % rc_after)
ah = scan(alog)
if ah:
    fail('after-log error(%d 行命中;%s 掃描):%s' % (
        len(ah), 'regex' if STRICT else 'substring', squash(ah[0])),
        [x.replace(w + '/after/', '') for x in ah[:5]])
if MODE == 'none':
    say('PASS cid007-synth mode=none(after log 無 error)')
    sys.exit(0)
ast, miss = stats(alog)
if miss:
    fail('stat-missing %s' % ','.join(miss))
parts, good = [], []
for k in keys:
    b, a = bst[k], ast[k]
    var = ((b - a) / b) * 100 if b else 0.0      # 官方 variation(同式 → 同浮點)
    good.append(a < b and (MODE == 'any' or var >= pct[k]))
    need = '' if MODE == 'any' else ',need %d%%' % pct[k]
    parts.append('%s:%d->%d(%.2f%%%s)' % (k, b, a, var, need))
if (all(good) if MODE == 'percent' else any(good)):
    say('PASS cid007-synth mode=%s %s' % (MODE, ' '.join(parts)))
    sys.exit(0)
fail('no-improvement mode=%s %s' % (MODE, ' '.join(parts)))
EOF
grep -qE "${AB_EXPECT:-^PASS}" "$AB_LOG"
