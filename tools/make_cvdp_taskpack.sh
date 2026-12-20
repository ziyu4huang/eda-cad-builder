#!/usr/bin/env bash
# make_cvdp_taskpack.sh —(網路機)抓 CVDP dataset → 轉錄 committed taskpack。
# 鐵則 3 慣例(同 make_asap7_pnr_fixture.sh):來源快取
# vendor/src/cvdp-fixture/(audit 對 *-fixture 免 MANIFEST),離線端零觸網;
# 成品(轉錄 taskpack)commit 進 repo。
# 用法:tools/make_cvdp_taskpack.sh [PER_BUCKET]   # 每 (cid,difficulty) 桶取前 N
#       題;全量 = tools/make_cvdp_taskpack.sh 999(2026-12-13 AB2 = 999)
# 選題 = 決定性:桶內按 id 排序取前 N 個通過過濾的題 — 同 cache 重跑必產同 pack。
# 過濾(nonagentic no_commercial 面):
#   1. harness 有 cocotb TB(官方 .env MODULE 清單;無 MODULE 欄 = 全部 test_*.py)。
#      cid007 的 synth / lint 面(官方 docker-compose 第二 service)自 SL3-B 起經
#      cid007-synth / cid007-lint verifier 轉錄收題(見下方「cid007 face 面」);
#      face 提取失敗仍歸 cid007_synthlint 拒收
#   2. reference 必為空(官方抽掉;非空 = 汙染,拒收)
#   3. build parameters 可全萃為整數(test_runner 的 parameter/parameters = {…};
#      預設值來源 = 函式簽名 / os.getenv 預設 / parametrize 單值 / plain 常數
#      指派(int 與 bool)/ sweep 變數佔位;SL3 起 literal 解不出 → 決定性評估器
#      後備(SEED=20261214 seeded RNG + 白名單算式;解鎖題記 seeded_random =
#      已記差異,官方逐 run 隨機)→ 仍不可解(自訂函式 / dict 清單等白名單外)
#      = 拒收不靜默丟參數(eval_unsolved note)
#   4. 多檔案題:VERILOG_SOURCES − toplevel 檔(依賴)必須由 context 提供
#      (依賴轉錄為 public/deps/ 固定檔,verifier 以 AB_SRCS 一併編譯;不進
#       public/src/ — 那是 stub/agent 的複製來源,同檔兩處 = 重複宣告;
#       缺依賴 = 官方 image 私料,無法忠實轉錄 → 濾掉)
#   5. TB 不得讀「runner 私傳 env」(無預設值讀取,且不是 cocotb2 driver 會匯出的
#      靜態 params 同名/PARAM_ env、也不在 .env 樣板;例:TEST_SEQUENCE 逐向量
#      資料 = 契約外 → 濾掉;WAVE 等 .env 樣板讀取無害)
# SL2 轉錄時自檢(docs/self-improve-plan-v1.md §4;2026-12-14)— 靜默壞題在產生
# 時現形,不進 pack。自檢失敗 = 該題拒收並計入統計(統計鍵 = 歸類名),不中止
# 產生器;唯一例外是 S0(產生器自身壞)。
#   S0 萃取器單元自檢(恆開):合成 runner 樣本對轉錄函式斷言(§1.2 F1 各形 +
#      本輪新增形)— 不過 = 萃取器自身壞 → 中止(產出不可信)
#   S1 TB 模組面 = .env MODULE(verifier 以 test_*.py glob 取模組):MODULE 外的
#      上游 test_*.py 不複製(官方不執行);MODULE 指到不存在的 test_ 檔 →
#      module_missing
#   S2 TB import 閉包:TB import 的 harness 模組必須在 private/tb 可解析 —
#      `import test_runner`(CVDP pytest 包裝,不複製)僅在「未使用成員」時以
#      package shim 滿足(上游 MODULE 清單不變);有成員使用 → tb_needs_runner
#   S3 參數面忠實:多 parametrize decorator = pytest 笛卡兒積;list literal 與
#      `parametrize (` 空白形照收;`[a] + [b] + [random…]` 取決定性前綴(隨機尾段
#      = 已記差異,nondet_tail);SL3 起 random 面以 seeded RNG 決定性展開(首段
#      隨機清單 / 行內隨機 = committed 字面值,已記差異);白名單外不可解
#      (資料向量 / 自訂函式迴圈 / dict 清單)→ ambig_sweep
#   S4 sweep 鍵不得由 TB 以 env 讀取(cocotb2 driver 只匯出靜態 params 的 env;
#      實測 sweep 鍵不匯出):有整數預設值 → 坍縮為該預設值(單一組態,
#      sweep_env_collapsed = 已記差異);無預設值 → sweep_env_gap
#   S5 plusargs 面:verifier 只支援單一 plusarg sweep 且與 param_sweep 互斥 —
#      TB 讀多個 plusargs → plusargs_gap;與 param_sweep 併存 → plusargs_sweep
# cid007 face 面(SL3-B;2026-12-14)— 官方判準 = docker-compose 兩 service 都過:
#   sanity(pytest test_runner.py)+ synth(pytest synth.py)| lint(pytest lint.py)。
#   face 以 compose 的 service 為準、不以 src/ 內的檔案為準(v1.1.0 實測:9 題的
#   synth.py 是未接線殘留 — compose 只跑 lint)。任一面提取失敗 = 整題回退
#   cid007_synthlint 拒收(gap 記在 note),不硬湊。
#   synth:判準軸逐題自 synth.py「代碼內容」解析(先剝註解)— MODE = percent(每鍵都
#      須下降且降幅 ≥ PERCENT_鍵)| any-pct(任一鍵達門檻)| any(任一鍵下降)| none
#      (改善段整段註解掉 = 只看 log 無 error)× STRICT_REGEX × ASSERT_RC;已知形外
#      = 拒收。src/synth.tcl 原文只改路徑前綴(/code/rtl→rtl、/code/rundir→rundir、
#      /code/scripts→scripts),判準零改動;before = context 快照(private/face/before)。
#      已記差異:.env 的 CELLS/WIRES 是官方 yosys(版本不可考)的絕對值,本工具鏈
#      (0.71+)的 stat 是緊湊格式且數值不同 → verifier 當場重綜合 before 設計當基線,
#      官方值只記進 private/face/synth.judge(OFFICIAL_*)供查。
#   lint :lint_config.vlt(verilator_config waiver)原樣;官方指令原樣
#      (verilator --lint-only -Wall -Wno-EOFNEWLINE);verilator 版本差異(-Wall 規則
#      集、waiver 的 -match 措辭)= 已記差異。
#   MODULE 非 test_ 前綴的 lint 題(FACE_ONLY_LINT 白名單,嚴格限 v1.1.0 實測的 3 題):
#      官方 cocotb runner 接受任意 module 名,但 cocotb2 verifier 的 test_*.py glob
#      模組面不收 → sim 面不轉錄,僅收 lint 面 = 已記差異(note face_only_lint)。
# 動態(SELFTEST=1;需 stage python + _variants/cocotb2 + iverilog 已建置;D3 另需
#   yosys / verilator):
#   D1 TB 動態 import(cocotb2 variant 環境,暖機後):ModuleNotFoundError → tb_import
#   D2 stub 煙囪(stub-copy 跑 cocotb2 verifier,預算 SELFTEST_BUDGET 秒;class 由
#      ab.py 判):harness-error → smoke_harness-error;compile-error 只放行「stub
#      本質不可編譯」三形 = 題目要求改名/新增 top(top-rename)、引入參數
#      (param-introduce)、lint 題的起點設計帶 iverilog 硬錯(lint-hard-error:SL3-B,
#      該題 lint 面的隔離煙囪對同一份起點設計報 verilator %Error-<RULE> 才算)—
#      編譯錯誤僅此三形才放行,計 smoke_inherent;其餘 → smoke_compile-error。
#      validity(無起點檔)/ tb-fail / timeout / pass = sim 有跑
#   D3 cid007 face 隔離煙囪:主煙囪在首個 FAIL 即停(sim 不過的題輪不到 face
#      verifier)→ 每支 face verifier 以「只含該條目」的 task.yaml 另跑 stub:必須
#      跑到判決(class ∈ tb-fail / pass 且 log 無 HARNESS 行)— before 設計在本工具鏈
#      綜合失敗 / lint 工具自身炸 = smoke_face_<verifier> 拒收
# pack 目錄 = 產生器輸出的唯一真相:逐題原子替換(舊版產生器不再輸出的檔案不
# 殘留 — 殘留的 test_*.py 仍會被 verifier glob 吃到)+ 本輪未取的題目目錄清除
# (CVDP_PACK_DIR 尾碼為 cvdp 時才清;共用 stage 樹與此無關)。
# 環境變數:
#   SELFTEST=1            開啟動態自檢(預設 0 = 純靜態轉錄,不依賴建置環境)
#   SELFTEST_ONLY=<regex> 只對題名符合者跑動態自檢(其餘計 smoke_unverified 照收)
#   SELFTEST_BUDGET=<s>   stub 煙囪預算(預設 30;pack 內 budget 不變)
#   CVDP_PACK_DIR=<dir>   輸出目錄覆寫(決定性對拍/試跑用;預設正式 pack)
# 評測契約(對齊官方 test_runner.py 形態;逐題寫進 task.yaml verifier 欄):
#   params       = 靜態 build parameters(單一組態)
#   param_sweep  = 多組態題;組態間空白分隔、組態內 K=V 逗號分隔:
#                  "K=v1 K=v2 …"(parametrize 單參數多值 / for VAR in […])
#                  "K1=a,K2=b K1=c,K2=d"(parametrize 多參數 tuple 逐值 /
#                  多 decorator 笛卡兒積)— verifier 逐值 build+test 計總
#   plusargs     = TB 吃 cocotb.plusargs 時:官方 pytest parametrize ×10 隨機向量
#                  → verifier 以固定 seed RNG sweep ×10(決定性;官方無 seed =
#                  我們的已記差異)
# 授權:dataset 非代碼 CC BY 4.0、代碼(TB/harness)Apache-2.0 — 每題 NOTICE.md
# 帶歸因(LICENSE/NOTICE 快取在同目錄)。
set -e
REPO_ROOT="$(cd "$(dirname "$0")/.." && pwd)"
CACHE="$REPO_ROOT/vendor/src/cvdp-fixture"
PACK="${CVDP_PACK_DIR:-$REPO_ROOT/tools/agentbench/taskpack/cvdp}"
BASE="https://huggingface.co/datasets/nvidia/cvdp-benchmark-dataset/resolve/main"
VER="v1.1.0"
JSONL="cvdp_${VER}_nonagentic_code_generation_no_commercial.jsonl"
PER_BUCKET="${1:-2}"

mkdir -p "$CACHE" "$PACK"
for f in "$JSONL" README.md LICENSE NOTICE; do
    [ -s "$CACHE/$f" ] || curl -fsSL "$BASE/$f" -o "$CACHE/$f"
done

# 動態自檢環境:stage python(yaml)+ cocotb2 variant + stage bin(iverilog/vvp)
SELFTEST="${SELFTEST:-0}"
case "$SELFTEST" in
    0|1) ;;
    *) echo "SELFTEST 只接受 0|1(得到:$SELFTEST)" >&2; exit 2 ;;
esac
if [ "$SELFTEST" = "1" ]; then
    PY="$REPO_ROOT/output/stage/bin/python3"
    [ -x "$PY" ] || { echo "SELFTEST=1 需要 stage python($PY)— 先跑 tools/build.sh" >&2; exit 2; }
    [ -d "$REPO_ROOT/_variants/cocotb2" ] || {
        echo "SELFTEST=1 需要 cocotb2 variant(_variants/cocotb2)— 先跑 builder/cocotb2-variant.sh" >&2
        exit 2; }
    export PATH="$REPO_ROOT/output/stage/bin:$PATH"
else
    PY="$(command -v python3)"
fi

"$PY" - "$CACHE/$JSONL" "$PACK" "$PER_BUCKET" "$SELFTEST" "$REPO_ROOT" \
    "${SELFTEST_ONLY:-}" "${SELFTEST_BUDGET:-30}" <<'PYEOF'
import glob
import json
import math
import os
import random
import re
import shutil
import signal
import subprocess
import sys
import tempfile
import time

src, pack, per_bucket = sys.argv[1], sys.argv[2], int(sys.argv[3])
SELFTEST = sys.argv[4] == '1'
REPO = sys.argv[5]
ONLY = re.compile(sys.argv[6]) if sys.argv[6] else None
SMOKE_BUDGET = int(sys.argv[7])
AB = os.path.join(REPO, 'tools', 'agentbench', 'ab.py')
STAGE_PY = os.path.join(REPO, 'output', 'stage', 'bin', 'python3')
VARIANT = os.path.join(REPO, '_variants', 'cocotb2')
STUB = 'mkdir -p solution; cp public/src/*.sv solution/'   # = 分數檔的 stub-copy agent
SHIM = '''# CVDP 轉錄 shim(tools/make_cvdp_taskpack.sh 產生;非上游內容)。
# 上游 src/test_runner.py 是 pytest 包裝(CVDP infra),本 harness 由 cocotb2 verifier
# 的 driver 取代;本題 TB 的 `import test_runner` 未使用任何成員 — 提供 importable
# 空模組。package 形(test_runner/__init__.py):不成為 verifier 的 test_*.py 模組。
'''
ROOT_RE = re.compile(r'^\s*(?:module|macromodule)\s+(\w+)', re.M)
# 拒收歸類鍵(統計鍵同名;多因並存時取序先者為主歸類)。前三個 = v1 規則 1/2;其後為
# SL2 新歸類(永不成立的契約面優先報出);再後 = v1 規則 3/4/5 既有判定序 — 舊 93 題
# 的主歸類不因新規則而搬動(2026-12-14 對拍:僅 4 題在 ambig_sweep/bad_params 內互換)。
OLD_REASONS = ['no_tb', 'cid007_synthlint', 'ref_leak', 'ambig_sweep', 'bad_params',
               'top_ambig', 'multi_src_gap', 'tb_env_gap']
NEW_REASONS = ['module_missing', 'tb_needs_runner', 'module_extra_imported',
               'plusargs_gap', 'plusargs_sweep', 'sweep_env_gap']
REASONS = OLD_REASONS[:3] + NEW_REASONS + ['tb_env_gap'] + OLD_REASONS[3:7]

rows = [json.loads(l) for l in open(src) if l.strip()]


def env_vars(files):
    env = {}
    txt = files.get('src/.env', '')
    for line in txt.splitlines():
        if '=' in line:
            k, v = line.split('=', 1)
            env[k.strip()] = v.strip()
    return env


def _lits(txt):
    return [v.strip() for v in txt.split(',') if v.strip()]


def _int(v):
    v = v.strip()
    return int(v) if re.fullmatch(r'-?\d+', v) else None


def _split_top(body, sep=','):
    """以頂層 sep 切項(括號 / 字串字面常數內不切;# 註解略過)。"""
    parts, depth, q, cur, i, n = [], 0, None, '', 0, len(body)
    while i < n:
        ch = body[i]
        if q:
            cur += ch
            if ch == q:
                q = None
        elif ch in '\'"':
            q = ch
            cur += ch
        elif ch == '#':
            j = body.find('\n', i)
            i = n if j < 0 else j
            continue
        else:
            if ch in '([{':
                depth += 1
            elif ch in ')]}':
                depth -= 1
            if ch == sep and depth == 0:
                parts.append(cur)
                cur = ''
                i += 1
                continue
            cur += ch
        i += 1
    parts.append(cur)
    return [p.strip() for p in parts if p.strip()]


def _nocomment(code):
    """去整行註解與行尾註解(該行引號成對時才切 #;字串內的 # 不動)。"""
    code = re.sub(r'(?m)^[ \t]*#.*$', '', code)
    out = []
    for line in code.split('\n'):
        if '#' in line and line.count("'") % 2 == 0 and line.count('"') % 2 == 0:
            line = line.split('#', 1)[0]
        out.append(line)
    return '\n'.join(out)


def _rhs(tr_code, i):
    """指派 `=` 之後(i = 其尾端)起的整條邏輯行:括號未閉合則續行。"""
    depth, n, start = 0, len(tr_code), i
    while i < n:
        c = tr_code[i]
        if c == '#':
            j = tr_code.find('\n', i)
            i = n if j < 0 else j
            continue
        if c in '([{':
            depth += 1
        elif c in ')]}':
            depth -= 1
        elif c == '\n' and depth <= 0:
            break
        i += 1
    return tr_code[start:i]


def _resolve_list(tr_code, name, notes=None, tid='', ev=None):
    """NAME = [整數…] 指派的解析 → 整數清單。

    右值為頂層 `+` 串接形時逐段解析:list literal 整數段 / 另一個可解的 identifier
    清單 → 串接;之後若接 **隨機尾段**(上游「最小值 + 預設值 + 隨機」慣用:
    `[2] + [4] + [random…]`)→ 取決定性前綴,尾段不入面(記 nondet 尾段差異);
    尾段不隨機卻解不出(靜默丟參數)→ 'NONDET' 拒收。首個 list literal 內含
    random = 官方自身不可重現 → 'NONDET';其餘不可解 = None。
    SL3(ev 給定時):**首段**的隨機清單改由決定性評估器 seeded 展開(int 清單;tuple
    清單僅「首段且唯一段」可收),解不出才 'NONDET';**隨機尾段(nondet_tail)
    的既有行為完全不變**;非隨機的不可解段照舊。
    """
    m = re.search(r'^[ \t]*%s\s*=[ \t]*' % re.escape(name), tr_code, re.M)
    if not m:
        return None
    out = []
    terms = _split_top(_rhs(tr_code, m.end()), sep='+')
    for i, t in enumerate(terms):
        ml = re.fullmatch(r'\[([^\]]*)\]', t)
        if ml is not None:
            body = ml.group(1)
            if 'random' in body:
                if i == 0:
                    vals = _seeded_list(ev, t)     # 首段隨機 → seeded 展開
                    if vals is None:
                        return 'NONDET'
                    if any(type(x) is tuple for x in vals):
                        return vals if len(terms) == 1 else 'NONDET'
                    out += vals
                    continue
                if notes is not None:
                    notes.append((tid, 'nondet_tail', name))
                break                      # 隨機尾段:決定性前綴照收
            elif body.strip():
                lits = _lits(body)
                if not (lits and all(_int(v) is not None for v in lits)):
                    if ev is not None:
                        ev.unsolved('%s = [%s](非整數清單)' % (name, body[:50]))
                    return 'NONDET' if i else None
                out += [int(v) for v in lits]
            elif ev is not None:
                # 空清單:上游多為 helper 內的同名區域指派(迴圈建 list = 白名單外)
                ev.unsolved('%s = [](空清單;首個同名指派)' % name)
        elif re.fullmatch(r'\w+', t):      # 串接另一個 identifier 清單
            sub = _resolve_list(tr_code, t, None, tid, ev)
            if not sub or sub == 'NONDET':
                return 'NONDET' if i else None
            out += sub
        else:
            # 不可解的尾段(非隨機)= 靜默丟參數 → 拒收;SL3:隨機段(list comprehension 形)
            # → seeded 展開(tuple 清單僅「首段且唯一段」可收)
            vals = _seeded_list(ev, t) if ev is not None and 'random' in t else None
            if vals is None:
                if ev is not None and 'random' not in t:
                    ev.unsolved('%s = %s(非清單字面 / 不可解)' % (name, t[:60]))
                return 'NONDET'
            if any(type(x) is tuple for x in vals):
                return vals if i == 0 and len(terms) == 1 else 'NONDET'
            out += vals
    return out or None


def _match_paren(txt, i):
    """txt[i] 為 '(';回傳配對 ')' 的索引(跳過字串字面常數;找不到 = -1)。"""
    depth, q, n = 0, None, len(txt)
    while i < n:
        c = txt[i]
        if q:
            if c == '\\':
                i += 1
            elif c == q:
                q = None
        elif c in '\'"':
            q = c
        elif c in '([{':
            depth += 1
        elif c in ')]}':
            depth -= 1
            if depth == 0:
                return i
        i += 1
    return -1


# ── SL3 決定性評估器(seed 固定 RNG + 安全算式評估)───────────────────────────
# 官方 test_runner 的 random 設定逐 run 變 = 官方自身不可重現 → 我方以固定 seed 展開
# (plusargs sweep 固定 seed 先例,見 tools/agentbench/verifiers/cocotb2.sh 表頭)= 已記
# 差異(解鎖題逐題記 seeded_random note)。每題轉錄新建 random.Random(SEED):題與題之間
# 不續流(防評估順序影響)。literal 快路徑先行、行為與舊版完全一致 — 只有 literal 解不出
# 的值才進評估器;白名單外(自訂函式 / dict 清單 / 字串向量 …)= 組態面維持原桶拒收。
SEED = 20261214
_BAN = ('__', 'import', 'open', 'exec', 'eval', 'lambda', 'getattr', 'globals')
_NS = frozenset(('math', 'int', 'pow', 'range', 'len', 'random'))   # namespace 白名單內建名
_KW = frozenset(
    'False None True and as assert async await break class continue def del elif else '
    'except finally for from global if import in is lambda nonlocal not or pass raise '
    'return try while with yield'.split())
_STR_LIT = re.compile(r'"(?:\\.|[^"\\])*"|\'(?:\\.|[^\'\\])*\'')
_GETENV = re.compile(r'^os\.getenv\(\s*["\']\w+["\']\s*(?:,\s*(.+))?\)\s*$', re.S)
_CAP = 100000            # 清單展開上限(range 長度 / 清單長度;防掛死)
_POW_CAP = 4096          # pow(a, b) 的指數上限(同上)
_DEPTH = 10              # 定義鏈深度上限(依賴序迭代的不動點上限;防循環 / 掛死)


class _Unsolved(Exception):
    """評估不可解(白名單外 / 依賴未解 / 型別不符)— 一律回退原桶拒收。"""


class _Math:
    """math 白名單面:僅 ceil / floor / log2。"""
    ceil, floor, log2 = (staticmethod(math.ceil), staticmethod(math.floor),
                         staticmethod(math.log2))


class _Rnd:
    """random 白名單面:僅 randint / choice / getrandbits(委派本題 rng;n[0] = 抽樣計數)。"""
    __slots__ = ('_r', '_n')

    def __init__(self, r, n):
        self._r, self._n = r, n

    def randint(self, a, b):
        self._n[0] += 1
        return self._r.randint(a, b)

    def choice(self, seq):
        self._n[0] += 1
        return self._r.choice(seq)

    def getrandbits(self, k):
        self._n[0] += 1
        return self._r.getrandbits(k)


def _range(*a):
    if len(range(*a)) > _CAP:
        raise _Unsolved('range')
    return range(*a)


def _pow(a, b, c=None):
    if c is None and abs(b) > _POW_CAP:
        raise _Unsolved('pow')
    return pow(a, b) if c is None else pow(a, b, c)


def _safe_eval(expr, env, rng):
    """安全算式評估 → int / int 清單 / 同長 int tuple 清單;不可解 = None。

    namespace 白名單 = env(已解析名 → int)+ math.{ceil,floor,log2} + int / pow /
    range / len / True / False + random(= 本題 rng,僅 randint / choice /
    getrandbits);eval 採 {'__builtins__': {}}。粗篩(不編譯):含 __ / import / open /
    exec / eval / lambda / getattr / globals 任一子字串、≥ 8 位數字字面(防展開爆炸)、
    多於一個 **。回傳型別只接受 int / int 清單 / 同長 int tuple 清單(bool 不算 int)。
    """
    if (any(b in expr for b in _BAN) or re.search(r'\d{8,}', expr)
            or expr.count('**') > 1):
        return None
    ns = dict(env)
    ns.update(math=_Math, int=int, pow=_pow, range=_range, len=len,
              random=rng if isinstance(rng, _Rnd) else _Rnd(rng, [0]))
    ns['True'], ns['False'] = True, False
    ns['__builtins__'] = {}
    try:
        v = eval(expr, ns)       # 白名單 namespace + 空內建 + 粗篩(見上)
    except Exception:
        return None
    if type(v) is int:
        return v
    if type(v) is not list or not v or len(v) > _CAP:
        return None
    if all(type(x) is int for x in v):
        return v
    if (all(type(x) is tuple and x and all(type(y) is int for y in x) for x in v)
            and len({len(x) for x in v}) == 1):
        return v
    return None


def _unwrap_str(expr):
    """str(EXPR) 外包解除(整數的字串形 = build 參數面同值;例 os.getenv 預設
    `str(int(W) // 8)`);僅「整條運算式就是一層 str(…)」才解,其餘不動。"""
    e = expr.strip()
    while True:
        m = re.match(r'str\s*\(', e)
        if not m:
            return e
        j = _match_paren(e, m.end() - 1)
        if j != len(e) - 1:
            return e
        e = e[m.end():j].strip()


def _free_names(expr):
    """運算式的自由名(出現序):去掉字串字面常數內容、關鍵字、屬性名(`.` 之後)、
    comprehension 綁定靶(`for x, y in` 的 x, y)。"""
    s = _STR_LIT.sub("''", expr)
    bound = set()
    for m in re.finditer(r'\bfor\s+([A-Za-z_]\w*(?:\s*,\s*[A-Za-z_]\w*)*)\s+in\b', s):
        bound.update(x.strip() for x in m.group(1).split(','))
    out = []
    for m in re.finditer(r'(?<![\w.])([A-Za-z_]\w*)', s):
        n = m.group(1)
        if n not in _KW and n not in bound and n not in out:
            out.append(n)
    return out


def _base_defaults(tr_code):
    """參數預設值的 literal 快路徑 → {名: token}(函式簽名 / os.getenv 預設 / plain int /
    plain bool;後者覆蓋前者)。runner_params 的既有萃取逐字搬出,評估器共用。"""
    defaults = dict(re.findall(r'(\w+)\s*:\s*\w+\s*=\s*([\w.]+)', tr_code))
    defaults.update(re.findall(
        r'(\w+)\s*=\s*os\.getenv\(\s*["\']\w+["\']\s*,\s*["\']?([\w.]+)["\']?',
        tr_code))
    for k, v in re.findall(r'^\s*(\w+)\s*=\s*(-?\d+)\s*(?:#.*)?$', tr_code, re.M):
        defaults[k] = v
    for k, v in re.findall(r'^\s*(\w+)\s*=\s*(True|False)\s*(?:#.*)?$', tr_code, re.M):
        defaults[k] = '1' if v == 'True' else '0'
    return defaults


def _def_blocks(lines):
    """top-level `def` 區塊 → [(名, 起行, 迄行)](行號;半開區間 = 標頭行 + 縮排主體,
    終點 = 下一個非空白的第 0 欄行)。"""
    starts = [i for i, l in enumerate(lines) if re.match(r'def\s+\w+\s*\(', l)]
    out = []
    for n, i in enumerate(starts):
        end = starts[n + 1] if n + 1 < len(starts) else len(lines)
        for j in range(i + 1, end):
            if lines[j].strip() and not lines[j][0].isspace():
                end = j
                break
        out.append((re.match(r'def\s+(\w+)', lines[i]).group(1), i, end))
    return out


def _block_lines(lines, a, b):
    """def 區塊 [a, b) 的行號(含標頭;巢狀 def 的主體排除)。"""
    out, i = [], a
    while i < b:
        out.append(i)
        m = re.match(r'\s*(?:async\s+)?def\s+\w+\s*\(', lines[i]) if i > a else None
        if m:
            ind = len(lines[i]) - len(lines[i].lstrip())
            j = i + 1
            while j < b and (not lines[j].strip()
                             or len(lines[j]) - len(lines[j].lstrip()) > ind):
                j += 1
            i = j
            continue
        i += 1
    return out


def _eval_defs(tr_code):
    """評估器的定義表 {名: 定義運算式}(只有 literal 快路徑解不出的形會查到)。

    可評估的定義 = module 層 + runner 函式(含 build 參數 dict / .build 的 def)+ 呼叫
    runner 的 test 函式 這三處的單一靶 plain 指派 `NAME = EXPR`,以及上述 def 標頭的
    完整簽名預設運算式。其他函式(helper)主體不入表 — 例:montgomery 的
    `N = random.randint(3, 1000)` 在 while 迴圈的 helper 內,不是 build 參數的定義。
    `NAME = os.getenv("X", DEFAULT)` 的定義值 = DEFAULT(官方的環境預設;無預設 = '')。
    同名多個不同右值(分支內重複指派)= 歧義 → ''(不可解);右值尾端為 `,` = 呼叫的
    關鍵字引數行,不是指派,略過。全程在去註解碼上計算(上游指派多帶行尾註解)。
    """
    code = _nocomment(tr_code)
    lines = code.split('\n')
    offs, o = [], 0
    for l in lines:
        offs.append(o)
        o += len(l) + 1
    blocks = _def_blocks(lines)
    txt = lambda a, b: '\n'.join(lines[a:b])
    inblk = {i for _, a, b in blocks for i in range(a, b)}
    ok = {i for i in range(len(lines)) if i not in inblk}
    runner = [n for n, a, b in blocks
              if re.search(r'parameters?\s*=\s*\{|\.build\(', txt(a, b))]
    defs = {}

    def put(k, v):
        if k in defs and defs[k] != v:
            defs[k] = ''
        else:
            defs.setdefault(k, v)

    for n, a, b in blocks:
        body = txt(a, b)
        if n in runner or any(re.search(r'\b%s\s*\(' % re.escape(r), body)
                              for r in runner):
            ok.update(_block_lines(lines, a, b))
            hdr = code[offs[a]:]
            j = _match_paren(hdr, hdr.index('(')) if '(' in hdr else -1
            if j >= 0:       # 簽名預設的完整運算式(literal 正則只取到首個 token)
                for arg in _split_top(hdr[hdr.index('(') + 1:j]):
                    ma = re.match(r'^([A-Za-z_]\w*)\s*(?::[^=]+)?=\s*(.+)$', arg, re.S)
                    if ma:
                        put(ma.group(1), ' '.join(ma.group(2).split()))
    for i in sorted(ok):
        m = re.match(r'\s*([A-Za-z_]\w*)\s*=(?!=)\s*', lines[i])
        if not m:
            continue
        rhs = _rhs(code, offs[i] + m.end()).strip()
        if rhs.endswith(','):
            continue
        g = _GETENV.match(rhs)
        put(m.group(1), (g.group(1) or '').strip() if g else rhs)
    return defs


class _Eval:
    """單題評估器:本題 rng(seed 固定)+ literal 未解名的定義表 + memo(同 (運算式,
    組態) 只評一次 = rng 只抽一次)。"""

    def __init__(self, tr_code):
        toks = _base_defaults(tr_code)
        self.base = {k: int(v) for k, v in toks.items() if _int(v) is not None}
        try:
            self.defs = _eval_defs(tr_code)
        except Exception:
            self.defs = {}
        self.static = {}         # 靜態可解名 → int(無 sweep 依賴:解一次恆用)
        self.memo = {}           # (運算式, 組態) → 值
        self.sweep = frozenset()   # sweep 變數名:即使有簽名預設值也是依賴葉(逐組態帶值)
        self.draws = [0]         # random 抽樣計數(某次評估前後有增 = seeded_random)
        self.rnd = _Rnd(random.Random(SEED), self.draws)
        self.seeded = []         # (參數名, 值清單)— 每題 seeded_random notes
        self.full_dims = []      # parametrize 的 dims 完整形 (args, tuples):衍生鍵的評估環境
        self.why = []            # 評估器卡住的原因(白名單外題的 eval_unsolved note)

    def unsolved(self, msg):
        msg = ' '.join(str(msg).split())[:120]   # 多行運算式壓成單行
        if msg not in self.why:
            self.why.append(msg)

    def set_base(self, defaults):
        """runner_params 的 literal 鍵到齊後重設靜態環境(+ parametrize 單值)。"""
        self.base = {k: int(v) for k, v in defaults.items() if _int(v) is not None}

    def leaves(self, name, seen=frozenset(), depth=0):
        """name 定義鏈底端的未解名(sweep 變數 / 無 literal 值且無定義 / 循環)=
        sweep 依賴或不可解的來源;空集 = 靜態可解。"""
        if name in self.sweep:
            return frozenset([name])
        if (name in self.base or name in self.static or name in _NS
                or name in _KW):
            return frozenset()
        d = self.defs.get(name)
        if not d or name in seen or depth >= _DEPTH:
            return frozenset([name])
        out = set()
        for n in _free_names(_unwrap_str(d)):
            out |= self.leaves(n, seen | {name}, depth + 1)
        return frozenset(out)

    def _prepared(self, expr, cfg, depth):
        """補齊運算式引用的名 → eval 環境(補不齊就先丟 _Unsolved,不抽 rng)。"""
        e = dict(self.static)
        e.update(self.base)
        e.update(cfg or {})
        for n in _free_names(expr):
            if n in e or n in _NS or n in _KW:
                continue
            d = self.defs.get(n)
            lv = self.leaves(n) if d else frozenset([n])
            if not d:
                self.unsolved("'%s' 無定義" % n)
                raise _Unsolved(n)
            if depth >= _DEPTH:
                self.unsolved("'%s' 定義鏈過深 / 循環" % n)
                raise _Unsolved(n)
            if lv and not lv <= set(cfg or ()):
                self.unsolved("'%s' 依賴未解 %s" % (n, sorted(lv - set(cfg or ()))))
                raise _Unsolved(n)
            v = self.value(d, cfg if lv else None, depth + 1)
            if not lv:
                self.static[n] = v
            e[n] = v
        return e

    def value(self, expr, cfg=None, depth=0):
        """運算式 → int。cfg = 本組態的 sweep 變數值(靜態 = None)。

        自由名先遞迴補齊(需求驅動 = 依賴序;深度上限 _DEPTH)才 eval。
        """
        expr = _unwrap_str(expr)
        key = (expr, tuple(sorted(cfg.items())) if cfg else ())
        if key not in self.memo:
            v = _safe_eval(expr, self._prepared(expr, cfg, depth), self.rnd)
            if v is None:
                self.unsolved('不可評估(白名單外 / 型別): %s' % expr[:60])
                raise _Unsolved(expr)
            self.memo[key] = v
        return self.memo[key]

    def value_list(self, expr):
        """清單運算式 → int 清單 / 同長 int tuple 清單(靜態環境)。"""
        key = (expr, ())
        if key not in self.memo:
            v = _safe_eval(expr, self._prepared(expr, None, 0), self.rnd)
            if type(v) is not list:
                self.unsolved('不可評估(白名單外 / 型別): %s' % expr[:60])
                raise _Unsolved(expr)
            self.memo[key] = v
        return self.memo[key]

    def body(self, body, sweep_vars, dims, prev=None):
        """parameters dict 本體 → (靜態 int 鍵, sweep 綁定, 衍生鍵)| None(不可解)。

        頂層逗號切項(字串 / 巢狀括號內不切、註解略過)— literal 路徑的逐逗號切法會把
        `random.randint(0, 1)` 切斷。prev = 既有綁定(跨本體的多鍵綁定衝突照偵測)。
        衍生鍵 = 值為「依 sweep 變數的算式」的鍵 [(鍵, 運算式, 依賴的 sweep 變數)]。
        """
        src = self.full_dims if len(self.full_dims) == len(dims) else dims
        allv = {a for args, _ in src for a in args}
        self.sweep = frozenset(allv)
        params, bind, der = {}, dict(prev or {}), []
        for kv in _split_top(body):
            if ':' not in kv:
                continue
            k, v = kv.split(':', 1)
            k = k.strip().strip('"\'')
            v = v.strip().strip('"\'')
            if v in sweep_vars:
                if v in bind and bind[v] != k:
                    return None
                bind[v] = k
                continue
            if v in self.base:
                params[k] = self.base[v]
                continue
            if not v:
                return None
            lv = frozenset().union(*[self.leaves(n) for n in _free_names(v)])
            if lv - allv:
                self.unsolved("'%s' 依賴無定義的名 %s" % (k, sorted(lv - allv)))
                return None              # 依賴的名無定義 = 靜默丟參數 → 拒收
            if lv:
                der.append((k, v, lv))   # 依 sweep 變數 → 逐組態帶值
                continue
            d0 = self.draws[0]
            val = self.value(v)
            params[k] = val
            if self.draws[0] > d0:
                self.seeded.append((k, [val]))
        return params, bind, der

    def bind(self, dims, derived):
        """衍生鍵 → 併入所依賴的維度(回新 dims;鍵序 = 原鍵 + 衍生鍵,tuple 逐組態帶值)。

        官方形:runner 內 `M = math.ceil(math.log2(N))`、test 內
        `REG = random.getrandbits(NUM_STAGES)` — 值隨組態變,契約面以
        "K1=a,K2=b" tuple 逐值表達。依賴橫跨多個維度 → 先併成一個維度(笛卡兒積);
        random 衍生值逐組態抽(組態序 = 官方 pytest 的叫用序)。
        """
        full = self.full_dims if len(self.full_dims) == len(dims) else dims
        ext = [[list(k), list(v), list(fa), list(fv)]
               for (k, v), (fa, fv) in zip(dims, full)]
        for key, expr, deps in derived:
            hit = [i for i, x in enumerate(ext) if deps & set(x[2])]
            if not hit:
                self.unsolved("衍生鍵 '%s' 無對應的 sweep 維度" % key)
                raise _Unsolved(key)
            x = ext[hit[0]]
            for j in reversed(hit[1:]):
                y = ext.pop(j)
                x[1] = [p + q for p in x[1] for q in y[1]]
                x[3] = [p + q for p in x[3] for q in y[3]]
                x[0] += y[0]
                x[2] += y[2]
            d0 = self.draws[0]
            nk, nf = [], []
            for t, ft in zip(x[1], x[3]):
                # '#inv' = 叫用序(非識別字,不可能被運算式引用):memo 鍵逐組態唯一 —
                # 重複的 sweep 組態也逐次抽(官方每次叫用 test 都重抽;list 內重複值常見)
                cfg = dict(zip(x[2], ft))
                cfg['#inv'] = len(nk)
                val = self.value(expr, cfg)
                nk.append(t + (val,))
                nf.append(ft + (val,))
            if self.draws[0] > d0:
                self.seeded.append((key, [t[-1] for t in nk]))
            x[0].append(key)
            x[2].append(key)
            x[1], x[3] = nk, nf
        return [(x[0], x[1]) for x in ext]


def _seeded_list(ev, expr):
    """隨機清單運算式的 seeded 展開 → int 清單 / 同長 int tuple 清單;不可解 = None。"""
    if ev is None:
        return None
    try:
        return ev.value_list(expr)
    except Exception:
        ev.unsolved('清單不可評估: %s' % expr[:60])
        return None


def _list_dim(args, vals):
    """值清單 → deco_dim 狀態:int 清單 = 單參數;同長 tuple 清單 = 多參數;其餘 AMBIG。"""
    if (type(vals) is list and vals and all(type(x) is int for x in vals)
            and len(args) == 1):
        return 'ok', [(x,) for x in vals]
    if (type(vals) is list and vals
            and all(type(x) is tuple and len(x) == len(args) for x in vals)):
        return 'ok', [tuple(x) for x in vals]
    return 'AMBIG', None


def _flat(vals):
    """值清單 → note 用的摘要值(int 取本身;tuple 取首元素)。"""
    return [x[0] if type(x) is tuple else x for x in vals]


def _dim_seeded(ev, expr, args):
    """行內隨機清單 → seeded 展開後的 deco_dim 狀態(解不出 / 無評估器 = 'AMBIG')。"""
    if ev is None:
        return 'AMBIG', None
    d0 = ev.draws[0]
    try:
        vals = ev.value_list(expr)
    except Exception:
        return 'AMBIG', None
    st, dim = _list_dim(args, vals)
    if st != 'ok':
        ev.unsolved('decorator(%s) 清單非整數面 / tuple 長度不符' % ','.join(args))
    elif ev.draws[0] > d0:
        ev.seeded.append((','.join(args), _flat(vals)))
    return st, dim


def deco_specs(tr_code):
    """所有 @pytest.mark.parametrize decorator → [(args, 值運算式原文)]。

    args = 第一引數字串切出的參數名清單(解析不出 = None);值運算式 = 第二引數到
    配對右括號(可跨行、含巢狀括號)。parametrize 與 ( 之間的空白照收(上游有此形)。
    """
    out = []
    for m in re.finditer(r'@pytest\.mark\.parametrize\s*\(', tr_code):
        j = _match_paren(tr_code, m.end() - 1)
        inner = tr_code[m.end():j] if j >= 0 else tr_code[m.end():]
        ma = re.match(r'\s*(["\'])([^"\']+)\1\s*,(.*)$', inner, re.S)
        if ma:
            out.append(([a.strip() for a in ma.group(2).split(',')],
                        ma.group(3).strip()))
        else:
            out.append((None, ' '.join(inner.split())[:60]))
    return out


def deco_dim(tr_code, args, spec, notes, tid, ev=None):
    """單一 decorator → (狀態, 組態維度)。維度 = 對位 args 的值 tuple 清單。

    'ok'         整數面(單筆 = 官方單一組態 → defaults;多筆 = sweep 維度)
    'skip'       不構成整數面:range(n) 重複執行 deco / 整數以外的資料向量
    'unresolved' identifier 指向不可解的清單
    'AMBIG'      random(官方逐 run 變)或契約外
    SL3(ev 給定時):random 清單(行內 / identifier)在 literal 快路徑解不出後,由決定性
    評估器 seeded 展開(int 清單 = 單參數多值;同長 tuple 清單 = 多參數);仍不可解 =
    'AMBIG' 照舊。非隨機的 'skip' / 'unresolved' / 'AMBIG' 判定完全不變。
    """
    if args is None:
        return 'skip', None
    if re.match(r'range\s*\(', spec):
        return 'skip', None
    if spec.startswith('['):
        body = spec[1:spec.rfind(']')]
        if 'random' in body:
            return _dim_seeded(ev, spec, args)   # 行內隨機清單 → seeded 展開
        elems = _split_top(body)
        if elems and all(_int(e) is not None for e in elems):
            return 'ok', [(_int(e),) for e in elems]
        if elems and all(e.startswith('(') and e.endswith(')') for e in elems):
            tuples = [_split_top(e[1:-1]) for e in elems]
            if all(len(t) == len(args) and all(_int(x) is not None for x in t)
                   for t in tuples):
                return 'ok', [tuple(_int(x) for x in t) for t in tuples]
            return ('AMBIG', None) if len(tuples) > 1 else ('skip', None)
        return 'skip', None               # 資料向量(字串 / 運算式)
    d0 = ev.draws[0] if ev is not None else 0
    vals = _resolve_list(tr_code, spec, notes, tid, ev)   # identifier 清單
    if vals == 'NONDET':
        return 'AMBIG', None
    if not vals:
        return 'unresolved', None
    seeded = ev is not None and ev.draws[0] > d0   # seeded 展開的清單 → 記已記差異
    if all(type(v) is int for v in vals):
        if len(args) == 1:
            if seeded:
                ev.seeded.append((','.join(args), list(vals)))
            return 'ok', [(v,) for v in vals]
        return ('AMBIG', None) if len(vals) > 1 else ('skip', None)   # 多參數 identifier 清單 = 契約外
    st, dim = _list_dim(args, vals)       # seeded 展開的 tuple 清單(多參數)
    if st == 'ok' and seeded:
        ev.seeded.append((','.join(args), _flat(vals)))
    return st, dim


def parametrize(tr_code, bp, notes, tid, ev=None):
    """官方 parametrize / for 迴圈 → (單值組態 defaults, sweep 維度清單 | 'AMBIG')。

    維度 = (參數名清單, 值 tuple 清單);多個 parametrize decorator = pytest 笛卡兒積
    (逐 decorator 一個維度)。只收餵進 build 參數面的 decorator 名(bp);值一律來自
    committed 決定性清單,random 設定(官方逐 run 變)= 'AMBIG' 拒收。餵 build 參數的
    decorator 若解不出整數(資料向量 / 不可解)= 靜默丟參數 → 同樣 'AMBIG'。
    支援:parametrize 單參數 / 多參數 tuple(list literal 或 identifier 清單)、
    for VAR in […]/NAME、for A, B in zip(L1, L2)。
    SL3(ev 給定時):上述清單的隨機形由決定性評估器 seeded 展開(值 = 決定性字面);
    dims 的完整形 (args, tuples)— 含不餵 build 參數的 decorator 名 — 記於
    ev.full_dims,供衍生鍵(runner 內依 sweep 變數的算式)逐組態評估。
    """
    defaults, dims = {}, []
    if ev is not None:
        ev.full_dims = []

    def add(args, vals, full):
        dims.append((args, vals))
        if ev is not None:
            ev.full_dims.append(full)

    for args, spec in deco_specs(tr_code):
        st, dim = deco_dim(tr_code, args, spec, notes, tid, ev)
        feeds = bool(args) and any(a in bp for a in args)
        if st == 'AMBIG' or (feeds and st != 'ok'):
            return defaults, 'AMBIG'
        if st != 'ok' or not feeds:
            continue
        keep = [i for i, a in enumerate(args) if a in bp]
        sub = [tuple(t[i] for i in keep) for t in dim]
        if len(sub) == 1:
            defaults.update(zip([args[i] for i in keep], sub[0]))
        else:
            add([args[i] for i in keep], sub, (args, dim))
    m = re.search(r'for\s+(\w+)\s+in\s+(\[([^\]]*)\]|\w+)\s*:', tr_code)
    if m:
        var, s, lit = m.group(1), m.group(2), m.group(3)
        d0 = ev.draws[0] if ev is not None else 0
        if lit is not None:
            vals = _lits(lit)
            vals = [int(v) for v in vals] \
                if vals and all(_int(v) is not None for v in vals) else None
            if vals is None and ev is not None and 'random' in lit:
                vals = _seeded_list(ev, s)       # 行內隨機清單 → seeded 展開
        else:
            vals = _resolve_list(tr_code, s, notes, tid, ev)
            if vals == 'NONDET':
                return defaults, 'AMBIG'
        if vals is not None and not all(type(v) is int for v in vals):
            vals = None                         # tuple 清單:單一迴圈變數裝不下
        if vals and len(vals) > 1 and var in bp:
            add([var], [(v,) for v in vals], ([var], [(v,) for v in vals]))
            if ev is not None and ev.draws[0] > d0:
                ev.seeded.append((var, list(vals)))
    mz = re.search(r'for\s+(\w+(?:\s*,\s*\w+)+)\s+in\s+zip\(([^)]*)\)\s*:', tr_code)
    if mz:
        vars_ = [v.strip() for v in mz.group(1).split(',')]
        lists = [l.strip() for l in mz.group(2).split(',')]
        if len(vars_) == len(lists) and all(v in bp for v in vars_):
            cols, ok, d0 = [], True, ev.draws[0] if ev is not None else 0
            for ln in lists:
                vals = _resolve_list(tr_code, ln, notes, tid, ev)
                if vals in (None, 'NONDET') or not all(type(v) is int for v in vals):
                    ok = False
                    break
                cols.append(vals)
            if not ok:
                return defaults, 'AMBIG'   # 餵 build 參數的 zip 清單不可解
            if len({len(c) for c in cols}) == 1 and len(cols[0]) > 1:
                tv = [tuple(c[i] for c in cols) for i in range(len(cols[0]))]
                add(vars_, tv, (vars_, tv))
                if ev is not None and ev.draws[0] > d0:
                    ev.seeded.append((','.join(vars_), [t[0] for t in tv]))
    return defaults, dims


def runner_params(tr, extra_defaults, dims, ev=None):
    """test_runner 的 parameter/parameters = {…} → 靜態 int 參數面。

    預設值來源:函式簽名(K: int = v)、os.getenv 預設、parametrize 單值、
    plain 常數指派(int/bool)。任何值不可解為整數 → (None, 理由)(整題拒收;
    靜默丟參數 = TB 與 DUT 參數面錯位)。kv 值 = sweep 變數名 → 該鍵改由
    sweep 逐值注入(var→key 轉位)。多 dict 本體逐候選解析,取鍵數最多者;
    空 dict 本體(`parameter={}`)= 官方無參數 build。
    回 (params | None, 理由, 維度清單[參數名已轉為鍵])。
    SL3(ev 給定時):literal 快路徑解不出的鍵 → 決定性評估器後備 — 靜態算式
    (含固定 seed 的 random 單值)= 升為靜態 param;依 sweep 變數的算式 = 該維度的
    衍生鍵(逐組態帶值,tuple 維度);os.getenv 預設 / parameters["K"]=VAR items
    的既有處理照舊。仍不可解 = (None, 理由) 拒收。
    """
    tr_code = re.sub(r'(?m)^\s*#.*$', '', tr)   # 整行註解不出現在萃取面
    defaults = _base_defaults(tr_code)
    defaults.update({k: str(v) for k, v in extra_defaults.items()})
    sweep_vars = {a for args, _ in dims for a in args}
    bodies = [b for b in re.findall(r'parameters?\s*=\s*\{([^}]*)\}', tr_code, re.S)
              if b.strip()]
    items = re.findall(r'parameters?\[\s*["\'](\w+)["\']\s*\]\s*=\s*(\w+)', tr_code)
    parsed, reasons, bindings = None, [], {}
    derived = []          # 獲選本體的衍生鍵 [(鍵, 運算式, 依賴的 sweep 變數)]
    if not bodies and not items:
        return {}, [], dims
    for body in bodies:
        params, bad, saw_kv, conflict = {}, False, False, False
        body_derived = []
        for kv in body.split(','):
            kv = kv.strip()
            if kv.startswith('#'):
                continue   # 註解掉的 kv 行
            if ':' not in kv:
                continue
            saw_kv = True
            k, v = kv.split(':', 1)
            k = k.strip().strip('"\'')
            v = v.split('#', 1)[0].strip().strip('"\'')
            if v in sweep_vars:
                if v in bindings and bindings[v] != k:
                    bad = conflict = True
                    reasons = [(k, 'sweep var %s 多鍵綁定' % v)]
                    break
                bindings[v] = k   # sweep 逐值注入此鍵,靜態面不需它
                continue
            if re.fullmatch(r'[\w.]+', v) and v in defaults:
                v = str(defaults[v])
            if re.fullmatch(r'-?\d+', v):
                params[k] = int(v)
            else:
                bad = True
                reasons = [(k, v[:60])]
                break
        if bad and not conflict and ev is not None:
            # 值 literal 解不出 → 決定性評估器後備(靜態值 / 依 sweep 變數的衍生鍵);
            # 多鍵綁定衝突 = 語義拒收,不進後備
            ev.set_base(defaults)
            try:
                res = ev.body(body, sweep_vars, dims, bindings)
            except Exception:
                res = None
            if res is not None:
                params, bad = res[0], False
                body_derived = res[2]
                bindings.clear()
                bindings.update(res[1])
        if not bad and saw_kv and (parsed is None or len(params) > len(parsed)):
            parsed = params
            derived = body_derived
    if parsed is None and bodies:
        return None, reasons, None
    parsed = dict(parsed or {})
    for k, v in items:          # parameters["K"] = VAR(迴圈內逐值指派)
        if v in sweep_vars:
            bindings[v] = k
        elif re.fullmatch(r'-?\d+', v):
            parsed[k] = int(v)
    if derived:
        try:
            dims = ev.bind(dims, derived)
        except Exception as e:
            return None, [(str(e), 'derived')], None
    return parsed, [], [([bindings.get(a, a) for a in args], vals)
                        for args, vals in dims]


def collapse_dims(params, dims, reads):
    """S4:TB 以 env 讀的鍵不得為 sweep 鍵。

    cocotb2 driver 只對靜態 params 匯出同名 env 與 PARAM_ 前綴 env,sweep 鍵不匯出
    (2026-12-14 實測)→ TB 會回落到自己的預設值,與 build 值錯位。整數預設值 →
    該鍵坍縮為預設值(升為靜態 param;官方多組態面縮為單一組態 = 已記差異);
    無預設值、或該鍵與其他鍵聯動(tuple 維度)無法單獨坍縮 → gap(回傳被讀的鍵)。
    """
    out, hot = [], {}
    for keys, vals in dims:
        hit = [k for k in keys if k in reads]
        if not hit:
            out.append((keys, vals))
            continue
        d = reads[keys[0]] if len(keys) == 1 else None
        if d is None or _int(d) is None:
            return dims, [], hit
        params[keys[0]] = _int(d)
        hot[keys[0]] = d
    return out, sorted(hot), []


def sweep_line(dims):
    """維度清單 → task.yaml param_sweep 字串(笛卡兒積;K=V 逗號分隔、組態空白分隔)。"""
    combos = [[]]
    for keys, vals in dims:
        combos = [c + list(zip(keys, v)) for c in combos for v in vals]
    return ' '.join(','.join('%s=%s' % kv for kv in c) for c in combos)


def tb_env_reads(files, tb_names):
    """TB 讀的 env → {鍵: 預設值或 None}(無預設 = 官方靠 runner 私傳才有值)。

    鍵 = 讀取名去 PARAM_ 前綴(driver 對靜態 params 同時匯出 X 與 PARAM_X,兩形皆為
    官方讀法;帶預設值讀取 = driver 有匯出則同官方、無則同官方 fallback)。
    同名多處讀取以最嚴者(無預設)為準。
    """
    reads = {}
    for n in tb_names:
        for m in re.finditer(
                r'os\.getenv\(\s*["\'](\w+)["\']\s*(?:,\s*([^)]+))?\)|'
                r'os\.environ\.get\(\s*["\'](\w+)["\']\s*(?:,\s*([^)]+))?\)|'
                r'os\.environ\[\s*["\'](\w+)["\']\s*\]', files.get(n, '')):
            name = m.group(1) or m.group(3) or m.group(5)
            d = m.group(2) or m.group(4)
            key = name[6:] if name.startswith('PARAM_') else name
            if key in reads and reads[key] is None:
                continue
            reads[key] = ' '.join(d.split()).strip('"\'') if d else None
    return reads


def module_list(env, files):
    """S1:官方 MODULE 清單(.env)= verifier 的 test 模組面(以 test_*.py glob 取,模組
    檔名必為 test_ 開頭)。回 (test 模組檔清單, MODULE 外的上游 test_*.py, 錯誤)。"""
    stems = {os.path.splitext(os.path.basename(n))[0]: n for n in files
             if n.startswith('src/') and n.endswith('.py')}
    mods = [m.strip() for m in env.get('MODULE', '').split(',') if m.strip()]
    tests = sorted(n for s, n in stems.items()
                   if s.startswith('test_') and s != 'test_runner')
    if not mods:
        return tests, [], []
    tb, errs = [], []
    for md in mods:
        n = stems.get(md)
        if n is None or not md.startswith('test_'):
            errs.append(md)
        elif n not in tb:
            tb.append(n)
    return tb, [n for n in tests if n not in tb], errs


def tb_import_closure(files, py_names):
    """S2:進 private/tb 的模組檔(py_names)其 import 的 harness 模組閉包。

    import 的頂層名 = 同題 harness 檔 stem 者:helper → 已隨題複製;test_runner
    (CVDP pytest 包裝,不複製)→ 僅「未使用成員的 import」可由 shim 滿足;
    MODULE 外的 test 檔(官方不執行、不複製)→ 不可 import。
    回 (need_shim, 有成員使用, 不可解析的模組名)。
    """
    stems = {os.path.splitext(os.path.basename(n))[0]: n for n in files
             if n.startswith('src/') and n.endswith('.py')}
    need_shim, bad_use, errs = False, False, set()
    for n in py_names:
        code = _nocomment(files[n])
        names = re.findall(r'^[ \t]*import\s+([\w.]+(?:\s*,\s*[\w.]+)*)', code, re.M)
        names = [x.strip() for grp in names for x in grp.split(',')]
        names += re.findall(r'^[ \t]*from\s+([\w.]+)\s+import\b', code, re.M)
        for nm in names:
            top = nm.split('.')[0]
            if top == 'test_runner':
                need_shim = True
                if re.search(r'\btest_runner\s*\.', code):
                    bad_use = True
            elif top in stems and stems[top] != n and stems[top] not in py_names:
                errs.add(top)
    return need_shim, bad_use, sorted(errs)


def _build_names(tr_code):
    """餵進 build 參數面的名稱:parameters dict 本體內的識別字 + parameters["K"] = V。"""
    bodies = [b for b in re.findall(r'parameters?\s*=\s*\{([^}]*)\}', tr_code, re.S)
              if b.strip()]
    names = set(re.findall(r'\w+', ' '.join(bodies)))
    items = re.findall(r'parameters?\[\s*["\'](\w+)["\']\s*\]\s*=\s*(\w+)', tr_code)
    names |= {x for kv in items for x in kv}
    return names


def top_file_of(top, files, ctx_base):
    """VERILOG_SOURCES 中 agent 要交付的 toplevel 檔(其餘 = 固定依賴)。"""
    vs = [os.path.basename(p)
          for p in env_vars(files).get('VERILOG_SOURCES', '').split()]
    stems = {p.rsplit('.', 1)[0]: p for p in vs}
    if top in stems:
        return stems[top]
    rest = [p for p in vs if p not in ctx_base]
    if len(rest) == 1:
        return rest[0]
    if len(vs) == 1 and vs[0] in ctx_base:
        return vs[0]   # 唯一源檔由 context 提供 = agent 全檔重寫
    return None


# ── SL3-B:cid007 synth / lint 面(官方 docker-compose 第二 service 的忠實轉錄)─────
# 官方判準 = sanity + (synth | lint) 兩 service 都過。face 以 compose 的 service 為準:
# v1.1.0 實測 src/ 內的 synth.py 有 9 題是未接線殘留(compose 只跑 lint;該 synth.py
# 無對應 synth.tcl、.env 基線為 0、assert(error == 0) 的 error 是 os.remove 的回傳值)
# — 不構成判準,不轉錄、也不進 private/tb。
FACE_ONLY_LINT = frozenset((
    'cvdp_copilot_car_parking_management_0031',
    'cvdp_copilot_elevator_control_0033',
    'cvdp_copilot_elevator_control_0036',
))
# 已知形(官方 synth.py 11 版 / lint.py 4 版的全部語義變體;正規化空白後逐字比對)
_SYNTH_STRICT = r"re.search(r'\berror\b[:;.\s]', line.lower())"
_SYNTH_LOOSE = '"error" in line.lower()'
_SYNTH_THR = 'difference < 0 and variation >= percent_limit'
_SYNTH_NOTHR = 'difference < 0'
_SYNTH_FIXED = (                # (軸名, 必須出現的官方形;缺 = 已知形外)
    ('cmd', r'cmd\s*=\s*"yosys -s (?:/src|/code/scripts)/synth\.tcl'
            r' -l /code/rundir/synth\.log"'),
    ('log', r'log_file\s*=\s*"/code/rundir/synth\.log"'),
    ('stats', r'stats_after\[f"Number of \{key\}"\]'),
    ('baseline', r'value_before\s*=\s*int\(os\.environ\.get\(up_key\)\)'),
    ('up_key', r'up_key\s*=\s*str\(key\)\.upper\(\)'),
    ('diff', r'difference\s*=\s*value_after\s*-\s*value_before'),
    ('variation', r'variation\s*=\s*\(\(value_before\s*-\s*value_after\)\s*/\s*'
                  r'value_before\)\s*\*\s*100'),
)
_SYNTH_IMPROVE_FORMS = frozenset(('stats', 'baseline', 'up_key', 'diff', 'variation'))
_LINT_CMD = ('verilator --lint-only -Wall -Wno-EOFNEWLINE /src/lint_config.vlt '
             '$VERILOG_SOURCES > lint_results.log 2>&1')


class _FaceGap(Exception):
    """face 提取遇已知形外 / 官方自身不可跑 — 回退原桶(cid007_synthlint)拒收。"""


def compose_services(dc):
    """docker-compose.yml → {service: {key: value}}(service = 縮排 2 的 `name:`;
    其下縮排 key: value;list 項 `- …` 不取)。"""
    svc, cur = {}, None
    for line in dc.splitlines():
        m = re.match(r'^  (\w+):\s*$', line)
        if m:
            cur = svc.setdefault(m.group(1), {})
        elif cur is not None:
            kv = re.match(r'^\s+([\w-]+)\s*:\s*(.*?)\s*$', line)
            if kv:
                cur[kv.group(1)] = kv.group(2)
    return svc


def face_services(files):
    """官方 compose 的第二 service → ({'synth': 'src/synth.py', 'lint': 'src/lint.py'},
    異常清單)。service 在、但 command 不是 `pytest /src/<x>.py [-s] -v` 或對應檔
    不在 harness = 異常(呼叫端整題拒收)。"""
    svc = compose_services(files.get('docker-compose.yml', ''))
    out, bad = {}, []
    for name in ('synth', 'lint'):
        if name not in svc:
            continue
        cmd = ' '.join(svc[name].get('command', '').split())
        path = 'src/%s.py' % name
        if re.fullmatch(r'pytest /src/%s\.py(?: -s)? -v' % name, cmd) and path in files:
            out[name] = path
        else:
            bad.append('compose_%s:%s' % (name, cmd or '(無 command)'))
    return out, bad


def _synth_axes(code):
    r"""官方 synth.py 的語義軸 — 逐題從「代碼內容」解析(先剝註解:上游有整段改善
    邏輯被註解掉的版本,字串比對 `'percent_limit' in code` 會誤判)。

    MODE         percent  每鍵都須 after < before 且降幅 ≥ PERCENT_鍵(全過才過;
                          官方 `improvement_status[key] = True` + `all(...)`)
                 any-pct  任一鍵 after < before 且降幅 ≥ PERCENT_鍵 即過
                 any      任一鍵 after < before 即過(無門檻)
                 none     不比改善(改善段整段註解掉;log 無 error 即過)
    STRICT_REGEX 1 = `re.search(r'\berror\b[:;.\s]', line.lower())`;
                 0 = `"error" in line.lower()`(子串,更嚴)
    ASSERT_RC    1 = `X = synth()` 之後緊接 `assert X == 0`(yosys rc 入判準)
    已知形外一律 _FaceGap(不猜)。
    """
    c = _nocomment(code)
    for name, pat in _SYNTH_FIXED:
        if name in _SYNTH_IMPROVE_FORMS:
            continue          # 改善段的形:只在改善段有作用時才要求(none 模式整段註解掉)
        if not re.search(pat, c):
            raise _FaceGap('synth_%s 形未知' % name)
    axes = {}
    m = re.search(r'(?m)^[ \t]*if\s+(.+?)\s*:\s*\n[ \t]*has_error\s*=\s*True', c)
    cond = ' '.join(m.group(1).split()) if m else ''
    if cond == _SYNTH_STRICT:
        axes['strict_regex'] = 1
    elif cond == _SYNTH_LOOSE:
        axes['strict_regex'] = 0
    else:
        raise _FaceGap('synth_error_scan 未知形(%s)' % (cond[:60] or '無 has_error'))
    loop = re.search(r'(?m)^([ \t]*)for\s+\w+\s+in\s+improvs\s*:', c)
    lines = c.split('\n')
    if not loop:
        if re.search(r'\b(improvement_found|percent_limit|improvs)\b', c):
            raise _FaceGap('synth_improvement 未知形(無 for-in-improvs 迴圈)')
        axes['mode'] = 'none'
    else:
        i0 = c.count('\n', 0, loop.start())
        depth = len(loop.group(1))
        cond2 = stmt = None
        for j in range(i0 + 1, len(lines)):
            l = lines[j]
            if l.strip() and len(l) - len(l.lstrip()) <= depth:
                break                          # 去縮排 = 迴圈結束
            mi = re.match(r'^\s*if\s+(.+?)\s*:\s*$', l)
            if mi:
                cond2 = ' '.join(mi.group(1).split())
                k = j + 1
                while k < len(lines) and not lines[k].strip():
                    k += 1
                stmt = ' '.join(lines[k].split()) if k < len(lines) else ''
                break
        all_agg = bool(re.search(r'improvement_found\s*=\s*all\(', c))
        for name, pat in _SYNTH_FIXED:     # 改善段有作用 → 其構成形的官方形都要在
            if name in _SYNTH_IMPROVE_FORMS and not re.search(pat, c):
                raise _FaceGap('synth_%s 形未知' % name)
        thr = cond2 == _SYNTH_THR
        if cond2 is None or not (thr or cond2 == _SYNTH_NOTHR):
            raise _FaceGap('synth_improvement 未知形(%s)' % cond2)
        if thr and not re.search(r'int\(\s*os\.environ\.get\(\s*f"PERCENT_\{up_key\}",\s*"0"\s*\)\s*\)', c):
            raise _FaceGap('synth_percent_limit 無定義')
        if thr and stmt == 'improvement_status[key] = True' and all_agg:
            axes['mode'] = 'percent'
        elif stmt == 'improvement_found = True' and not all_agg:
            axes['mode'] = 'any-pct' if thr else 'any'
        else:
            raise _FaceGap('synth_improvement 未知形(%s / %s)' % (cond2, stmt))
    ma = re.search(r'(?m)^[ \t]*(\w+)\s*=\s*synth\(\)[ \t]*\n(?:[ \t]*\n)*[ \t]*assert\b[^\n]*\b\1\b', c)
    axes['assert_rc'] = 1 if ma else 0
    return axes


def _synth_face(files, env, ctx, top):
    """synth 面 → {'top','mode','strict_regex','assert_rc','keys','pct','official',
    'tcl','srcs','before'};不可忠實轉錄 = _FaceGap。"""
    axes = _synth_axes(files['src/synth.py'])
    if 'ERROR' in env:
        raise _FaceGap('synth_ERROR 環境變數分支(官方 before 有 error 的形)')
    tcl = files.get('src/synth.tcl')
    if tcl is None:
        raise _FaceGap('synth_tcl_missing(src/ 無 synth.tcl)')
    # 僅路徑前綴改寫(官方容器掛載點 → verifier 的相對佈局),判準零改動
    tcl = re.sub(r'(?<![\w/])/code/(rtl|rundir|scripts)\b', r'\1', tcl)
    if re.search(r'(?<![\w/])/(?:code|src)/', tcl):
        raise _FaceGap('synth_tcl_abs_path(改寫後仍含容器絕對路徑)')
    mt = re.search(r'(?m)^\s*hierarchy\s+-check\s+-top\s+(\w+)\s*$', tcl)
    if not top or not mt or mt.group(1) != top:
        raise _FaceGap('synth_top_mismatch(tcl hierarchy -top %s vs .env TOPLEVEL %s)'
                       % (mt.group(1) if mt else '(無)', top))
    ms = re.search(r'(?m)^\s*synth\s+(?:-\S+\s+)*-top\s+(\w+)', tcl)
    if ms and ms.group(1) != top:
        raise _FaceGap('synth_top_mismatch(tcl synth -top %s vs .env TOPLEVEL %s)'
                       % (ms.group(1), top))
    # read_verilog 的檔案引數(旗標略過):glob 或逐檔,皆須在 rtl/ 下(DUT 佈局)
    srcs = []
    for line in tcl.splitlines():
        mr = re.match(r'^\s*read_verilog\b(.*)$', line)
        if mr:
            srcs += [tok for tok in mr.group(1).split() if not tok.startswith('-')]
    if not srcs:
        raise _FaceGap('synth_src_missing(tcl 無 read_verilog 檔案引數)')
    ctx_base = {os.path.basename(k) for k in ctx}
    for tok in srcs:
        if not tok.startswith('rtl/') or tok.endswith('/'):
            raise _FaceGap('synth_src_layout(%s 不在 rtl/)' % tok)
        if not re.search(r'[*?\[]', tok) and tok[4:] not in ctx_base:
            raise _FaceGap('synth_src_not_in_context(逐檔引數 %s)' % tok)
    before = {}
    for k, v in ctx.items():
        base = os.path.basename(k)
        if base in before and before[base] != v:
            raise _FaceGap('synth_before_collision(context 檔名撞車 %s)' % base)
        before[base] = v
    if not before:
        raise _FaceGap('synth_before_empty(context 空)')
    keys = env.get('IMPROVEMENTS', '').split()
    official, pct = {}, {}
    for k in keys:
        if not re.fullmatch(r'[a-z][a-z_]*', k):
            raise _FaceGap('synth_key_unknown(%s)' % k)
        v = env.get(k.upper())
        p = (env.get('PERCENT_' + k.upper()) or '').strip()
        if axes['mode'] == 'none':
            # 不比改善:基線 / 門檻只是記錄(官方程式碼也不讀)
            if _int(v or '') is not None:
                official[k] = _int(v)
            continue
        if _int(v or '') is None:
            raise _FaceGap('synth_baseline(%s=%r 非整數)' % (k.upper(), v))
        official[k] = _int(v)
        if p and _int(p) is None:
            raise _FaceGap('synth_percent(PERCENT_%s=%r 非整數)' % (k.upper(), p))
        pct[k] = _int(p) if p else 0
    if axes['mode'] != 'none' and not keys:
        raise _FaceGap('synth_improvements_empty(.env 無 IMPROVEMENTS)')
    return {'top': top, 'mode': axes['mode'], 'strict_regex': axes['strict_regex'],
            'assert_rc': axes['assert_rc'], 'keys': keys, 'pct': pct,
            'official': official, 'tcl': tcl, 'srcs': srcs, 'before': before}


def _lint_face(files, env):
    """lint 面 → {'vlt'(原樣), 'sources'(官方 VERILOG_SOURCES 順序)};不可轉錄 = _FaceGap。"""
    code = files.get('src/lint.py', '')
    cmds = [' '.join(m.split()) for m in re.findall(r'cmd\s*=\s*"([^"]*)"', code)]
    if cmds != [_LINT_CMD]:
        raise _FaceGap('lint_cmd_unknown(%s)' % (cmds[:1] or ['無 cmd']))
    if not re.search(r'assert\s+subprocess\.run\(cmd,\s*shell=True\)\.returncode\s*==\s*0', code):
        raise _FaceGap('lint_assert_unknown')
    if 'src/lint_config.vlt' not in files:
        raise _FaceGap('lint_vlt_missing(src/ 無 lint_config.vlt)')
    if not env.get('VERILOG_SOURCES', '').split():
        raise _FaceGap('lint_sources_empty(.env 無 VERILOG_SOURCES)')
    return {'vlt': files['src/lint_config.vlt'], 'sources': env['VERILOG_SOURCES'].split()}


def _extract_face(files, env, ctx, svc):
    """官方 compose 的 synth / lint service → ([(verifier 名, 轉錄內容)], gap 清單)。

    verifier 名 = tools/agentbench/verifiers/<名>.sh;順序 synth → lint(官方 compose 的
    service 序;兩者並存 = 兩支都跑)。gap 非空 = 該面不可忠實轉錄。
    """
    faces, gaps = [], []
    if 'synth' in svc:
        try:
            faces.append(('cid007-synth', _synth_face(files, env, ctx, env.get('TOPLEVEL'))))
        except _FaceGap as e:
            gaps.append(str(e))
    if 'lint' in svc:
        try:
            faces.append(('cid007-lint', _lint_face(files, env)))
        except _FaceGap as e:
            gaps.append(str(e))
    return faces, gaps


def synth_judge(spec):
    """private/face/synth.judge:KEY=VALUE 判準軸(cid007-synth.sh 讀;`#` 行記官方基線)。"""
    lines = [
        '# cid007-synth 判決檔(tools/make_cvdp_taskpack.sh 產生;非上游內容)= 逐題轉錄官方',
        '# synth.py 的語義軸 + src/.env。verifier = tools/agentbench/verifiers/cid007-synth.sh。',
        '# 已記差異:.env 基線是官方 yosys(版本不可考)的絕對值;本工具鏈的 stat 是緊湊格式',
        '# 且數值不同 → 判準 = 當場重綜合 private/face/before(起點設計)vs agent 解的 stats;',
        '# 官方值(OFFICIAL_*)僅供查,不作判準。',
    ]
    lines += ['#   OFFICIAL_%s=%d  PERCENT_%s=%s' % (
        k.upper(), spec['official'][k], k.upper(),
        spec['pct'][k] if spec['mode'] != 'none' else '(不比改善)')
        for k in spec['keys'] if k in spec['official']]
    lines += ['MODE=%s' % spec['mode'], 'STRICT_REGEX=%d' % spec['strict_regex'],
              'ASSERT_RC=%d' % spec['assert_rc'],
              'IMPROVEMENTS="%s"' % (' '.join(spec['keys']) if spec['mode'] != 'none' else '')]
    if spec['mode'] != 'none':
        lines += ['PCT_%s=%d' % (k.upper(), spec['pct'][k]) for k in spec['keys']]
    lines += ['TOP=%s' % spec['top'], 'SRCS=%s' % ' '.join(spec['srcs'])]
    if spec.get('topfile'):
        lines.append('TOPFILE=%s' % spec['topfile'])   # 官方 toplevel 檔名(agent 單檔 → 改名成它)
    return '\n'.join(lines) + '\n'


def transcribe(r, notes):
    """單題靜態轉錄分析。

    回 dict:ok=False → reason(歸類鍵;多因並存取 REASONS 序先者)+ note(全部成因)+
    gaps(cid007 face 提取的 gap 明細;無 = []);
    ok=True → top / deps / params / sweep(str | None)/ py_names(進 private/tb 的
    harness 檔)/ need_shim / extra_tests(MODULE 外上游 test 檔)/ plusargs /
    collapsed(S4 坍縮鍵)/ faces([(verifier 名, 轉錄內容)];cid007 第二 service 面)/
    lint_only(僅 lint 面:sim 面未轉錄)。
    """
    files = r['harness']['files']
    tid = r['id']
    ctx = r['input'].get('context')
    ctx = json.loads(ctx) if isinstance(ctx, str) else (ctx or {})
    found = {}

    def bad(reason, note=''):
        found.setdefault(reason, note)

    env = env_vars(files)
    tr = files.get('src/test_runner.py', '')
    tr_code = re.sub(r'(?m)^\s*#.*$', '', tr)   # 註解行不構成 parametrize/參數面
    tb_names, extra_tests, bad_mods = module_list(env, files)
    # cid007 face(SL3-B):官方 compose 的第二 service;face 以 service 為準、不以
    # src/ 內的 synth.py / lint.py 檔案為準(可能是未接線殘留)
    svc, svc_bad = face_services(files)
    faces, face_gaps = _extract_face(files, env, ctx, svc) if svc else ([], [])
    face_gaps = ['compose_service %s' % x for x in svc_bad] + face_gaps
    if face_gaps:
        bad('cid007_synthlint', ' + '.join(face_gaps))
    # MODULE 非 test_ 前綴的白名單 lint 題:sim 面不轉錄(已記差異),僅收 lint 面
    lint_only = 'lint' in svc and tid in FACE_ONLY_LINT and not tb_names
    if not tb_names and not lint_only:
        bad('no_tb')
    if lint_only:
        # 無 TB 可轉錄:TB 模組面 / 參數面 / env 讀取 / plusargs 面皆不適用
        tb_names, extra_tests, bad_mods, tr_code = [], [], [], ''
    out = r.get('output') or {}
    if (out.get('response') or '').strip() or any(
            (v or '').strip() for v in (out.get('context') or {}).values()):
        bad('ref_leak')   # reference 非空 = 官方形態變了,拒收(汙染防線)
    if bad_mods:
        bad('module_missing', ','.join(bad_mods))
    py_names = [] if lint_only else sorted(
        n for n in files if n.startswith('src/') and n.endswith('.py')
        and n != 'src/test_runner.py' and n not in extra_tests
        and os.path.basename(n) not in ('synth.py', 'lint.py'))   # face 腳本不是 TB
    need_shim, bad_use, import_errs = tb_import_closure(files, py_names)
    if bad_use:
        bad('tb_needs_runner')
    if import_errs:
        bad('module_extra_imported', ','.join(import_errs))
    # 規則 3:參數面(可全萃為整數才收)
    bp = _build_names(tr_code)
    ev = _Eval(tr_code)   # SL3:本題的決定性評估器(seed 固定 rng;每題新建 = 不續流)
    pdef, dims = parametrize(tr_code, bp, notes, tid, ev)
    if dims == 'AMBIG':
        bad('ambig_sweep')   # 不可重現(random)或契約外的多組態面
        dims = []
    params, _reasons, dims = runner_params(tr, pdef, dims, ev)
    if params is None:
        bad('bad_params')
        params, dims = {}, []
    top = env.get('TOPLEVEL')
    ctx_base = {os.path.basename(k) for k in ctx}
    tf = None
    if not top:
        bad('top_ambig')
    else:
        tf = top_file_of(top, files, ctx_base)
        if tf is None:
            bad('top_ambig')
    for _name, fx in faces:
        # 官方 = 原地改 /code/rtl/<top 檔>:verifier 讓 before / after 的檔名字串一致
        # (路徑字串會進 yosys 的自動命名物件,檔名不同 → 計數微差)
        if tf is not None:
            fx['topfile'] = tf
    deps = [os.path.basename(p) for p in env.get('VERILOG_SOURCES', '').split()]
    deps = [p for p in deps if p != tf]
    if [p for p in deps if p not in ctx_base]:
        bad('multi_src_gap')   # 依賴檔是官方 image 私料 → 無法忠實轉錄
    # S4 + 規則 5:TB 的 env 讀取面
    reads = tb_env_reads(files, tb_names)
    dims, collapsed, gapkeys = collapse_dims(params, dims, reads)
    if gapkeys:
        bad('sweep_env_gap', ','.join(gapkeys))
    gap = sorted(k for k, d in reads.items()
                 if d is None and k not in params and k not in gapkeys
                 and k not in env and not k.startswith('COCOTB_'))
    if gap:
        bad('tb_env_gap', ','.join(gap))   # 官方靠 runner 私傳才有值 → 我們不設 = 炸
    # S5:plusargs 面(verifier 單一 plusarg sweep、與 param_sweep 互斥)
    tb_all = '\n'.join(files.get(n, '') for n in tb_names)
    pa_names = sorted(set(re.findall(
        r'cocotb\.plusargs\[\s*[\'"](\w+)[\'"]\s*\]', tb_all)))
    if len(pa_names) > 1:
        bad('plusargs_gap', ','.join(pa_names))
    sweep = sweep_line(dims) if dims else None
    if pa_names and sweep:
        bad('plusargs_sweep', pa_names[0])
    if found:
        order = [x for x in REASONS if x in found]
        if ev.why and order[0] in ('ambig_sweep', 'bad_params'):
            notes.append((tid, 'eval_unsolved', ' + '.join(ev.why[:3])))   # 白名單外的卡點
        return {'ok': False, 'reason': order[0], 'gap': gap, 'gaps': face_gaps,
                'note': ' + '.join('%s(%s)' % (x, found[x]) if found[x] else x
                                   for x in order),
                'reasons': order}
    vr = re.search(r'randint\(\s*(\d+)\s*,\s*(\d+)\s*\)', tr)
    plusargs = ''
    if pa_names:
        # TB 吃 plusargs:verifier 以官方同款方式 sweep 向量(範圍 = test_runner 的
        # randint(LO,HI),缺省全寬)
        plusargs = '%s %s %s' % (pa_names[0], vr.group(1) if vr else '0',
                                 vr.group(2) if vr else '4294967295')
    for name, vals in ev.seeded:   # SL3 已記差異:固定 seed 展開的隨機面逐題留痕
        notes.append((tid, 'seeded_random', '%s=%s' % (name, vals)))
    return {'ok': True, 'id': tid, 'top': top, 'deps': deps, 'params': params,
            'sweep': sweep, 'py_names': py_names, 'need_shim': need_shim,
            'extra_tests': extra_tests, 'plusargs': plusargs,
            'collapsed': collapsed, 'gap': gap, 'ctx': ctx,
            'ctx_roots': sorted({m for v in ctx.values() for m in ROOT_RE.findall(v)}),
            'faces': faces, 'lint_only': lint_only, 'module': env.get('MODULE')}


def build_task(r, t, only=None):
    """組 taskpack 檔案表 {相對路徑: 內容}(尚未落盤)+ hidden 清單。

    only = 只寫入該 verifier 條目(cid007 face 的隔離煙囪用;None = 全部條目)。
    """
    files = r['harness']['files']
    tid, top, deps = t['id'], t['top'], t['deps']
    params, sweep, ctx = t['params'], t['sweep'], t['ctx']
    faces, lint_only = t.get('faces') or [], t.get('lint_only')
    out = {}
    # public:spec.md(題目聲明)+ context 檔(agent 的起點 / 固定依賴)
    spec = ['%s' % r['input']['prompt'].strip(), '']
    if ctx:
        dep_set = set(deps)
        fixed, start = [], []
        for k in sorted(ctx):
            base = os.path.basename(k)
            sub = 'deps' if base in dep_set else 'src'
            out['public/%s/%s' % (sub, base)] = ctx[k]
            (fixed if base in dep_set else start).append('- `%s/%s`' % (sub, base))
        if start:
            spec.append('## 起點檔(repo 內 `src/`;完成品放 `solution/`,檔名自取)')
            spec += start + ['']
        if fixed:
            spec.append('## 固定依賴檔(`deps/`;不需修改、不要複製進 `solution/` — '
                        'verifier 自動一併編譯)')
            spec += fixed + ['']
    spec.append('## 交付')
    spec.append('- RTL 檔放 `solution/*.sv`(module 名 `%s`)— 檔名不拘,toplevel 以參數為準。' % top)
    if any(n == 'cid007-lint' for n, _fx in faces):
        # 官方 -Wall 含 DECLFILENAME:本 harness 的交付檔名對 lint 題不適用「檔名不拘」
        spec.append('- 本題另有官方 lint 判準(`verilator --lint-only -Wall`):交付檔名須與其內的'
                    ' module 名一致(DECLFILENAME — 上一則「檔名不拘」的例外),且不得有 lint 警告。')
    out['public/spec.md'] = '\n'.join(spec)
    # private:tb(官方 MODULE 的 cocotb test modules + helper py;test_runner.py /
    # docker-compose 是 CVDP infra 的 pytest 包裝 — 本 harness 以 cocotb2 verifier 的
    # driver 取代)
    hidden = []
    for name in t['py_names']:
        base = os.path.basename(name)
        out['private/tb/%s' % base] = files[name]
        hidden.append('private/tb/%s' % base)
    if t['need_shim']:
        out['private/tb/test_runner/__init__.py'] = SHIM
        hidden.append('private/tb/test_runner/__init__.py')
    # private/face(cid007 第二 service 面):官方 synth.tcl(僅路徑前綴改寫)/ 判決檔 /
    # before 快照;lint_config.vlt 原樣
    for name, fx in faces:
        if name == 'cid007-synth':
            out['private/face/synth.tcl'] = fx['tcl']
            out['private/face/synth.judge'] = synth_judge(fx)
            hidden += ['private/face/synth.tcl', 'private/face/synth.judge']
            for base in sorted(fx['before']):
                out['private/face/before/%s' % base] = fx['before'][base]
                hidden.append('private/face/before/%s' % base)
        else:
            out['private/face/lint_config.vlt'] = fx['vlt']
            hidden.append('private/face/lint_config.vlt')
    extra_lines = ''
    if params:
        extra_lines += '\n    params: %s' % ' '.join(
            '%s=%s' % kv for kv in sorted(params.items()))
    if sweep:
        extra_lines += '\n    param_sweep: "%s"' % sweep
    if deps:
        extra_lines += '\n    srcs: %s' % ' '.join(
            sorted('public/deps/%s' % p for p in deps))
    if t['plusargs']:
        extra_lines += '\n    plusargs: "%s"' % t['plusargs']
    # verifier 條目:cocotb2(sim 面)在前,face 面依官方 compose 的 service 序在後
    # (ab.py 逐支跑、首個 FAIL 即停);lint-only 題只有 lint 條目;face 條目的 srcs =
    # 同一份固定依賴(AB_SRCS)。
    srcs_line = '\n    srcs: %s' % ' '.join(sorted('public/deps/%s' % p for p in deps)) \
        if deps else ''
    entries = [] if lint_only else [('cocotb2', f"""  - name: cocotb2
    tb: private/tb
    top: {top}
    dut: solution/*.sv
    expect: "^PASS tests="{extra_lines}
""")]
    entries += [(name, '  - name: %s\n    tb: private/face\n    top: %s\n'
                 '    dut: solution/*.sv%s\n' % (name, top, srcs_line))
                for name, _fx in faces]
    if only:
        entries = [e for e in entries if e[0] == only]
    head = ['# CVDP 轉錄題(鐵則 3;tools/make_cvdp_taskpack.sh 產生)— 來源 %s' % tid,
            '# 授權:dataset 非代碼 CC BY 4.0 / TB 代碼 Apache-2.0(見 NOTICE.md);']
    if lint_only:
        head.append('# reference 官方抽空,評分 = 官方 lint 面(cid007-lint);sim 面未轉錄'
                    '(MODULE 非 test_ 前綴 = 已記差異)。')
    else:
        head.append('# reference 官方抽空,評分 = cocotb TB pass/fail(results.xml 機判,seed 固定)。')
    if faces:
        head.append('# 另含官方 docker-compose 第二 service 面(cid007;SL3-B):%s — '
                    'tools/agentbench/verifiers/<名>.sh,判準軸見 private/face/。' %
                    ' + '.join(name for name, _fx in faces))
    task_yaml = '\n'.join(head) + f"""
task: {tid}
bench: cvdp
profile: core
budget:
  seconds: 300
verifiers:
""" + ''.join(text for _name, text in entries) + """validity:
  - glob: solution/*.sv
hidden:
"""
    task_yaml += ''.join('  - %s\n' % h for h in hidden)
    out['task.yaml'] = task_yaml
    out['NOTICE.md'] = f"""# NOTICE(attribution)

- 來源:NVIDIA CVDP benchmark dataset(v1.1.0),問題 `{tid}`
  (categories: {','.join(r['categories'])})
- dataset: https://huggingface.co/datasets/nvidia/cvdp-benchmark-dataset
- 授權:題目文字 = CC BY 4.0;testbench/harness 代碼 = Apache-2.0
  (vendor/src/cvdp-fixture/LICENSE、NOTICE 為上游全文快取)
- 轉錄:tools/make_cvdp_taskpack.sh(鐵則 3 決定性轉錄;reference 不入 repo)
"""
    return out, hidden


def write_files(out, d):
    for rel, content in out.items():
        p = os.path.join(d, rel)
        os.makedirs(os.path.dirname(p), exist_ok=True)
        with open(p, 'w') as f:
            f.write(content)


def write_task(out, d):
    """原子寫入一題:先寫到同層暫存目錄,再整個題目目錄換掉舊的。

    就地重生時,舊版產生器不再輸出的檔案(例:MODULE 外的 test 檔、已改放 deps/ 的
    依賴)不得殘留 — 殘留檔仍會被 verifier 的 test_*.py glob / stub 的
    public/src/*.sv 吃到,修復形同失效(2026-12-14 決定性對拍抓到)。
    """
    tmp, old = d + '.tmp', d + '.old'
    for x in (tmp, old):
        if os.path.isdir(x):
            shutil.rmtree(x)
    write_files(out, tmp)
    if os.path.isdir(d):
        os.rename(d, old)
    os.rename(tmp, d)
    if os.path.isdir(old):
        shutil.rmtree(old)


def run_group(cmd, timeout, env=None):
    """子行程(自啟行程群組)+ 超時 killpg — 同 ab.py 監管者紀律:孫代 vvp 一起收,
    不留孤兒。回 (rc, 合併輸出)。"""
    p = subprocess.Popen(cmd, stdout=subprocess.PIPE, stderr=subprocess.STDOUT,
                         text=True, start_new_session=True, env=env)
    try:
        out, _ = p.communicate(timeout=timeout)
        return p.returncode, out or ''
    except subprocess.TimeoutExpired:
        try:
            os.killpg(os.getpgid(p.pid), signal.SIGKILL)
        except (ProcessLookupError, PermissionError):
            p.kill()
        try:
            p.communicate(timeout=5)
        except Exception:
            pass
        return -9, ''


IMPORT_PROBE = (
    "import importlib, sys\n"
    "import cocotb, cocotb.triggers   # 暖機:模擬器內 cocotb 先完成初始化\n"
    "sys.path.insert(0, sys.argv[1])\n"
    "for m in sys.argv[2:]:\n"
    "    try:\n"
    "        importlib.import_module(m)\n"
    "    except BaseException as e:\n"
    "        print('IMPORT_FAIL %%s %%s: %%s' %% (m, type(e).__name__, str(e)[:120]))\n")


def inherent_form(log, top, ctx_roots, keys):
    """stub 本質不可編譯的兩種形(編譯錯誤「僅此一形」才放行):

    top-rename       context 的 root module 不含 TOP(題目要求改名 / 新增 top)
    param-introduce  context 即 TOP,錯誤全是 `parameter K not found`,K ∈ 參數面
                      (題目要求引入參數)
    """
    errs = [l for l in log.splitlines() if re.search(r'(?:^|: )error: ', l)]
    if not errs:
        return None
    if top not in ctx_roots and all(
            re.search(r'Unable to find the root module "%s"' % re.escape(top), l)
            for l in errs):
        return 'top-rename'
    pat = re.compile(r"parameter `(\w+)` not found in `%s`" % re.escape(top))
    hit = [pat.search(l) for l in errs]
    if top in ctx_roots and all(hit) and all(m.group(1) in keys for m in hit):
        return 'param-introduce'
    return None


def _stub_smoke(d, tid, budget):
    """scratch taskpack d 上跑 stub-copy(= 分數檔 stub-copy agent;預算 budget 秒)→
    (result.json dict | None, task.yaml verifiers 首個條目的 log 文字)。"""
    res = d + '.res'
    run_group([STAGE_PY, AB, 'run', d, '--cmd', STUB, '--agent', 'sl2-smoke',
               '--results', res], budget + 60)
    runs = sorted(glob.glob(os.path.join(res, '*', tid, 'sl2-smoke', '*', 'result.json')))
    if not runs:
        return None, ''
    with open(runs[-1]) as f:
        r = json.load(f)
    with open(os.path.join(d, 'task.yaml')) as f:
        first = re.search(r'(?m)^verifiers:\n  - name: (\S+)', f.read())
    logp = os.path.join(os.path.dirname(runs[-1]), 'log-%s.txt' % first.group(1))
    log = ''
    if os.path.isfile(logp):
        with open(logp, errors='replace') as f:
            log = f.read()
    return r, log


def selftest_task(r, out, t):
    """動態自檢(D1 + D2 + D3),於 scratch 副本上跑(pack 目錄不落任何副產物)。

    回 (verdict, class, 秒數, 說明):verdict ∈ ok / ok-inherent / reject。
    class:ok → ab.py 的 class;ok-inherent → top-rename | param-introduce |
    lint-hard-error;reject → tb_import / smoke_compile / smoke_harness_error /
    smoke_no_result / smoke_face_<verifier>(D3)。
    D3(SL3-B):cid007 face verifier 逐支隔離煙囪 — 主煙囪在首個 FAIL 即停(sim 不過
    的題輪不到 face verifier),故每支 face 以「只含該條目」的 task.yaml 另跑 stub:
    必須跑到判決(class ∈ tb-fail / pass 且 log 無 HARNESS 行)= before 設計在本工具鏈
    可綜合、lint 工具自身可跑;stub 本身無改善 / lint 不乾淨屬預期(tb-fail)。
    """
    tmp = tempfile.mkdtemp(prefix='cvdp-smoke-')
    try:
        d = os.path.join(tmp, 'tp')
        files = dict(out)
        files['task.yaml'] = re.sub(r'(?m)^  seconds: \d+$',
                                    '  seconds: %d' % SMOKE_BUDGET,
                                    files['task.yaml'], count=1)
        write_files(files, d)
        t0 = time.time()
        # D1:TB 動態 import(cocotb2 variant 環境;無 test 模組 = 僅 lint 面的題 → 跳過)
        env = dict(os.environ)
        env['PYTHONPATH'] = VARIANT
        mods = [os.path.basename(p)[:-3] for p in out
                if re.match(r'private/tb/test_[^/]*\.py$', p)]
        if mods:
            _, o = run_group([STAGE_PY, '-c', IMPORT_PROBE,
                              os.path.join(d, 'private', 'tb')] + mods, 60, env)
            miss = [l for l in o.splitlines()
                    if l.startswith('IMPORT_FAIL') and 'ModuleNotFoundError' in l]
            if miss:
                return 'reject', 'tb_import', round(time.time() - t0, 2), miss[0][:200]
        # D2:stub 煙囪(= 分數檔 stub-copy agent,短預算)
        res, log = _stub_smoke(d, t['id'], SMOKE_BUDGET)
        wall = round(time.time() - t0, 2)
        if res is None:
            return 'reject', 'smoke_no_result', wall, 'ab.py 未產 result.json'
        cls = res.get('class')
        faces = [] if t.get('lint_only') else t.get('faces') or []   # 僅 lint 面:主煙囪即它
        done = {}                     # D3 已跑過的 face:name → (ok, 說明)

        def face_run(name):
            """D3:face verifier 隔離煙囪(只含該條目的 task.yaml + stub)→
            (ok, 說明, log 文字);ok 時累計 smoke['face_isolated']。"""
            fo, _h = build_task(r, t, only=name)
            fb = max(SMOKE_BUDGET, 60)   # face = 工具本體(yosys ×2 / verilator)— 預算給足
            fo['task.yaml'] = re.sub(r'(?m)^  seconds: \d+$', '  seconds: %d' % fb,
                                     fo['task.yaml'], count=1)
            fd = os.path.join(tmp, 'face-' + name)
            write_files(fo, fd)
            fres, flog = _stub_smoke(fd, t['id'], fb)
            fcls = (fres or {}).get('class')
            if fres is None or fcls not in ('tb-fail', 'pass') or 'HARNESS ' in flog:
                line = next((l.strip()[:200] for l in flog.splitlines()
                             if l.startswith('HARNESS ')), fcls or 'ab.py 未產 result.json')
                return False, line, flog
            smoke['face_isolated'][name] = smoke['face_isolated'].get(name, 0) + 1
            return True, '', flog

        form = None
        if cls == 'compile-error':
            keys = set(t['params']) | {kv.split('=')[0] for s in (t['sweep'] or '').split()
                                       for kv in s.split(',')}
            form = inherent_form(log, t['top'], t['ctx_roots'], keys)
            if form is None and any(n == 'cid007-lint' for n, _fx in faces):
                # lint 題的第三形 lint-hard-error:起點設計的 iverilog 硬錯 = 題目要求修的
                # lint 錯誤(procedural assignment to wire / assigning to input 這類同時是
                # 編譯錯誤)— 以 lint 隔離煙囪佐證:verilator 對同一份起點設計報
                # %Error-<RULE> 硬錯才算(只憑 class 不放行)。
                okl, why, flog = face_run('cid007-lint')
                done['cid007-lint'] = (okl, why)
                if okl and re.search(r'(?m)^  \| %Error-[A-Z0-9]+:', flog):
                    form = 'lint-hard-error'
        if (cls == 'compile-error' and form is None) or \
                (cls != 'compile-error' and cls not in ('validity', 'tb-fail', 'timeout', 'pass')):
            first = next((l.strip()[:200] for l in log.splitlines() if 'error' in l.lower()), '')
            return 'reject', 'smoke_%s' % (cls or 'unknown'), wall, first
        # D3:每支 face verifier 都必須跑到判決(已跑過的沿用;inherent 形也要過)
        for name, _fx in faces:
            if name in done:
                ok, why = done[name]
            else:
                ok, why, _flog = face_run(name)
            wall = round(time.time() - t0, 2)
            if not ok:
                return 'reject', 'smoke_face_%s' % name, wall, why
        if form:
            return 'ok-inherent', form, wall, ''
        return 'ok', cls, wall, ''
    finally:
        shutil.rmtree(tmp, ignore_errors=True)


def prune_stale(keep):
    """pack 目錄 = 產生器輸出的唯一真相:本輪未取的 cvdp_* 題目目錄移除。
    僅作用於目錄名尾碼為 cvdp 的輸出目錄(共用 stage 樹與此無關)。"""
    if os.path.basename(os.path.normpath(pack)) != 'cvdp':
        return 0
    n = 0
    for d in sorted(os.listdir(pack)):
        p = os.path.join(pack, d)
        if d.startswith('cvdp_') and d not in keep and os.path.isdir(p) \
                and not os.path.islink(p):
            shutil.rmtree(p)
            n += 1
    return n


def extractor_selftest():
    """S0:萃取器單元自檢(恆開)— 合成 runner 樣本對 transcribe() 斷言。

    樣本 = §1.2 F1 的每個形(參數漏接 / 複數 parameters / 註解中毒 / identifier
    清單 / var→key)+ 本輪新增形(list literal、空白形、多 decorator 笛卡兒、串接
    前綴、行內隨機、range deco、sweep 鍵 env、import test_runner、MODULE、plusargs、
    runner 私傳 env)+ SL3 決定性評估器形(① randint list comprehension ② 行內
    randint 單值 / 多值 ③ choice 條件鏈 ④ math.ceil(log2()) 名字鏈 ⑤ int(//)
    ⑥ pow(含 2**VAR + getrandbits)⑦ random tuple 對清單 ⑧ 迴圈建 list 負樣本 +
    白名單外負樣本)。SL3 正解樣本的期望值 = Random(SEED) 逐式先算後硬編碼,並斷言
    seeded_random notes;負樣本必須維持原桶拒收。SL3-B 另含 cid007 face 判準解析樣本
    (官方 synth.py 11 版的 MODE × STRICT_REGEX × ASSERT_RC 全部語義變體、lint 面、
    lint-only 白名單題、以及已知形外負樣本 = 必須維持 cid007_synthlint 並記 gap)。
    回失敗清單(空 = 全綠)。
    """
    TB_PLAIN = 'import cocotb\n@cocotb.test()\nasync def t(dut):\n    pass\n'
    ENV = ('SIM = icarus\nTOPLEVEL_LANG = verilog\nVERILOG_SOURCES = /code/rtl/top.sv\n'
           'TOPLEVEL = top\nMODULE = test_top\n')
    CTX = {'rtl/top.sv': 'module top(input logic clk); endmodule'}

    def case(name, tr, tb=TB_PLAIN, env=ENV, helpers=None, ctx=CTX, seeded=None, why=None,
             **want):
        files = {'src/.env': env, 'src/test_runner.py': tr, 'src/test_top.py': tb}
        files.update({'src/' + k: v for k, v in (helpers or {}).items()})
        notes = []
        t = transcribe({'id': 'syn_%s' % name, 'harness': {'files': files},
                        'input': {'context': ctx}}, notes)
        got = ({'reason': t['reason']} if not t['ok'] else
               {'params': t['params'], 'sweep': t['sweep'], 'shim': t['need_shim'],
                'extra_tests': t['extra_tests'], 'plusargs': t['plusargs']})
        if got != want:
            return '%s: want %r, got %r%s' % (
                name, want, got, '' if t['ok'] else ' [%s]' % t['note'])
        if seeded is not None:   # SL3:seeded_random notes = 已記差異的逐題留痕
            sn = [n[2] for n in notes if n[1] == 'seeded_random']
            if sn != seeded:
                return '%s: seeded notes want %r, got %r' % (name, seeded, sn)
        if why is not None:       # SL3:白名單外負樣本的 eval_unsolved note(卡點說明)
            wn = [' + '.join(n[2] for n in notes if n[1] == 'eval_unsolved')]
            if wn != why:
                return '%s: eval_unsolved want %r, got %r' % (name, why, wn)

    RUN = 'def runner(%s):\n    parameters = %s\n'
    fails = [x for x in [
        case('static-ints',
             'import os\nMODE = os.getenv("MODE", "2")\nEN = True\n'
             + RUN % ('WIDTH: int = 8',
                      '{"WIDTH": WIDTH, "EN": EN, "DEPTH": DEPTH, "MODE": MODE}')
             + 'DEPTH = 16\n',
             params={'WIDTH': 8, 'EN': 1, 'DEPTH': 16, 'MODE': 2}, sweep=None,
             shim=False, extra_tests=[], plusargs=''),
        case('multi-dict',
             'def runner(A: int = 4):\n    parameters = {}\n    parameter = {"A": A, "B": 3}\n',
             params={'A': 4, 'B': 3}, sweep=None, shim=False, extra_tests=[], plusargs=''),
        case('comment-poison',
             '# @pytest.mark.parametrize("W", [1, 2, 3])\n# parameters = {"W": "bad"}\n'
             'def runner(W: int = 4):\n    parameters = {"W": W}   # "X": "y"\n',
             params={'W': 4}, sweep=None, shim=False, extra_tests=[], plusargs=''),
        case('identifier-list',
             'w_values = [4, 8]\n@pytest.mark.parametrize("W", w_values)\n'
             'def test_x(W):\n    runner(W=W)\n' + RUN % ('W: int = 4', '{"W": W}'),
             params={}, sweep='W=4 W=8', shim=False, extra_tests=[], plusargs=''),
        case('var-to-key',
             'def runner():\n    for MODE in [0, 1]:\n        parameters = {"WIDTH": 8, "MODE": MODE}\n',
             params={'WIDTH': 8}, sweep='MODE=0 MODE=1', shim=False, extra_tests=[], plusargs=''),
        case('var-to-key-rename',
             'def runner():\n    for m in [0, 1]:\n        parameters = {"MODE": m}\n',
             params={}, sweep='MODE=0 MODE=1', shim=False, extra_tests=[], plusargs=''),
        case('var-to-key-item',
             'def runner():\n    parameters = {"WIDTH": 8}\n    for ACCUM_MODE in [0, 1]:\n'
             '        parameters["ACCUM_MODE"] = ACCUM_MODE\n',
             params={'WIDTH': 8}, sweep='ACCUM_MODE=0 ACCUM_MODE=1', shim=False,
             extra_tests=[], plusargs=''),
        case('list-literal-multi',
             '@pytest.mark.parametrize("W", [4, 6, 8])\ndef test_x(W):\n    runner(W=W)\n'
             + RUN % ('W: int = 4', '{"W": W}'),
             params={}, sweep='W=4 W=6 W=8', shim=False, extra_tests=[], plusargs=''),
        case('list-literal-single',
             '@pytest.mark.parametrize("W", [8])\ndef test_x(W):\n    runner(W=W)\n'
             + RUN % ('W: int = 4', '{"W": W}'),
             params={'W': 8}, sweep=None, shim=False, extra_tests=[], plusargs=''),
        case('parametrize-space',
             '@pytest.mark.parametrize ("W", [(8)])\ndef test_x(W):\n    runner(W=W)\n'
             + RUN % ('W: int = 4', '{"W": W}'),
             params={'W': 8}, sweep=None, shim=False, extra_tests=[], plusargs=''),
        case('multi-deco-cartesian',
             '@pytest.mark.parametrize("A", [1, 2])\n@pytest.mark.parametrize("B", [10, 20, 30])\n'
             '@pytest.mark.parametrize("test", range(5))\n'
             'def test_x(A, B, test):\n    runner(A=A, B=B)\n'
             + RUN % ('A: int = 1, B: int = 10', '{"A": A, "B": B}'),
             params={}, sweep='A=1,B=10 A=1,B=20 A=1,B=30 A=2,B=10 A=2,B=20 A=2,B=30',
             shim=False, extra_tests=[], plusargs=''),
        case('concat-prefix',
             'import random\nvals = [2] + [4] + [random.randint(2, 8) * 2 for _ in range(3)]\n'
             '@pytest.mark.parametrize("N", vals)\ndef test_x(N):\n    runner(N=N)\n'
             + RUN % ('N: int = 4', '{"N": N}'),
             params={}, sweep='N=2 N=4', shim=False, extra_tests=[], plusargs=''),
        case('concat-first-random',
             # SL3:首段隨機清單 = seeded 展開(單值 → 升為靜態 param;舊行為 ambig_sweep)
             'import random\nvals = [random.randint(2, 8)]\n'
             '@pytest.mark.parametrize("N", vals)\ndef test_x(N):\n    runner(N=N)\n'
             + RUN % ('N: int = 4', '{"N": N}'),
             params={'N': 2}, sweep=None, shim=False, extra_tests=[], plusargs='',
             seeded=['N=[2]']),
        case('concat-ident',
             'vals = [2] + more\nmore = [6]\n'
             '@pytest.mark.parametrize("N", vals)\ndef test_x(N):\n    runner(N=N)\n'
             + RUN % ('N: int = 4', '{"N": N}'),
             params={}, sweep='N=2 N=6', shim=False, extra_tests=[], plusargs=''),
        case('concat-unresolved-tail',
             'vals = [2] + [x * 2 for x in range(3)]\n'
             '@pytest.mark.parametrize("N", vals)\ndef test_x(N):\n    runner(N=N)\n'
             + RUN % ('N: int = 4', '{"N": N}'),
             reason='ambig_sweep'),
        case('inline-random',
             # SL3:行內隨機單值 = seeded 展開(升為靜態 param;舊行為 ambig_sweep)
             'import random\n@pytest.mark.parametrize("W", [random.randint(4, 8)])\n'
             'def test_x(W):\n    runner(W=W)\n' + RUN % ('W: int = 4', '{"W": W}'),
             params={'W': 4}, sweep=None, shim=False, extra_tests=[], plusargs='',
             seeded=['W=[4]']),
        case('tuple-single',
             '@pytest.mark.parametrize("A, B", [(8, 32)])\ndef test_x(A, B):\n    runner(A=A, B=B)\n'
             + RUN % ('A: int = 1, B: int = 2', '{"A": A, "B": B}'),
             params={'A': 8, 'B': 32}, sweep=None, shim=False, extra_tests=[], plusargs=''),
        case('tuple-multi',
             '@pytest.mark.parametrize("A, B", [(8, 32), (4, 16)])\ndef test_x(A, B):\n    runner(A=A, B=B)\n'
             + RUN % ('A: int = 1, B: int = 2', '{"A": A, "B": B}'),
             params={}, sweep='A=8,B=32 A=4,B=16', shim=False, extra_tests=[], plusargs=''),
        case('data-deco-feeds-param',
             '@pytest.mark.parametrize("N, seq", [(6, [1]), (8, [2])])\n'
             'def test_x(N, seq):\n    runner(N=N)\n' + RUN % ('N: int = 4', '{"N": N}'),
             reason='ambig_sweep'),
        case('data-deco-single-tuple',
             '@pytest.mark.parametrize("N, seq", [(6, [1])])\ndef test_x(N, seq):\n    runner(N=N)\n'
             + RUN % ('N: int = 4', '{"N": N}'),
             reason='ambig_sweep'),
        case('unresolved-ident-feeds-param',
             '@pytest.mark.parametrize("N", nothere)\ndef test_x(N):\n    runner(N=N)\n'
             + RUN % ('N: int = 4', '{"N": N}'),
             reason='ambig_sweep'),
        case('zip',
             'def runner():\n    for A, B in zip(la, lb):\n        parameters = {"A": A, "B": B}\n'
             'la = [1, 2]\nlb = [10, 20]\n',
             params={}, sweep='A=1,B=10 A=2,B=20', shim=False, extra_tests=[], plusargs=''),
        case('sweep-key-env-collapsed',
             'def runner():\n    for MODE in [0, 1]:\n        parameters = {"WIDTH": 8, "MODE": MODE}\n',
             tb='import os\nMODE = int(os.getenv("PARAM_MODE", "0"))\n' + TB_PLAIN,
             params={'WIDTH': 8, 'MODE': 0}, sweep=None, shim=False, extra_tests=[], plusargs=''),
        case('sweep-key-env-gap',
             'def runner():\n    for MODE in [0, 1]:\n        parameters = {"WIDTH": 8, "MODE": MODE}\n',
             tb='import os\nMODE = int(os.getenv("MODE"))\n' + TB_PLAIN,
             reason='sweep_env_gap'),
        case('runner-private-env',
             RUN % ('', '{}'),
             tb='import os\nseq = json.loads(os.getenv("TEST_SEQUENCE"))\n' + TB_PLAIN,
             reason='tb_env_gap'),
        case('import-test-runner-unused', RUN % ('', '{}'),
             tb='import cocotb\nimport test_runner\n' + TB_PLAIN,
             params={}, sweep=None, shim=True, extra_tests=[], plusargs=''),
        case('import-test-runner-used', RUN % ('', '{}'),
             tb='import cocotb\nimport test_runner\ntest_runner.run()\n' + TB_PLAIN,
             reason='tb_needs_runner'),
        case('helper-import', RUN % ('', '{}'),
             tb='import cocotb\nimport harness_library as h\n' + TB_PLAIN,
             helpers={'harness_library.py': 'def f():\n    return 1\n'},
             params={}, sweep=None, shim=False, extra_tests=[], plusargs=''),
        case('module-extra-test-dropped', RUN % ('', '{}'),
             helpers={'test_ring.py': TB_PLAIN},
             params={}, sweep=None, shim=False, extra_tests=['src/test_ring.py'], plusargs=''),
        case('module-extra-test-imported', RUN % ('', '{}'),
             tb='import cocotb\nfrom test_ring import helper\n' + TB_PLAIN,
             helpers={'test_ring.py': 'def helper():\n    return 1\n'},
             reason='module_extra_imported'),
        case('module-missing', RUN % ('', '{}'),
             env=ENV.replace('MODULE = test_top', 'MODULE = test_top, test_nope'),
             reason='module_missing'),
        case('plusargs-single',
             RUN % ('', '{}'),
             tb='import cocotb\n@cocotb.test()\nasync def t(dut):\n'
                '    v = int(cocotb.plusargs["encoder_in"])\n',
             params={}, sweep=None, shim=False, extra_tests=[], plusargs='encoder_in 0 4294967295'),
        case('plusargs-multi',
             RUN % ('', '{}'),
             tb='import cocotb\n@cocotb.test()\nasync def t(dut):\n'
                '    a = int(cocotb.plusargs["matrix_a"])\n'
                '    b = int(cocotb.plusargs["matrix_b"])\n',
             reason='plusargs_gap'),
        case('plusargs-with-sweep',
             'def runner():\n    for MODE in [0, 1]:\n        parameters = {"MODE": MODE}\n',
             tb='import cocotb\n@cocotb.test()\nasync def t(dut):\n'
                '    v = int(cocotb.plusargs["encoder_in"])\n',
             reason='plusargs_sweep'),
        # ── SL3 決定性評估器(seed 固定 RNG + 安全算式評估)— 期望值 = Random(SEED)
        #    逐式先算(官方語意:模組層清單依原始碼序、test 本體逐組態叫用)後硬編碼 ──
        case('seeded-randint-listcomp',     # ① identifier 清單 = randint list comprehension
             #                              #   (MSHR_0001 形;重複值照官方清單保留)
             'import random\n'
             'test_param = [(random.randint(1, 8) * 4) for _ in range(10)]\n'
             "@pytest.mark.parametrize('MSHR_SIZE', test_param)\n"
             'def test_allocator(MSHR_SIZE):\n    runner(MSHR_SIZE)\n'
             + RUN % ('MSHR_SIZE', "{'MSHR_SIZE': MSHR_SIZE}"),
             params={}, sweep='MSHR_SIZE=8 MSHR_SIZE=20 MSHR_SIZE=24 MSHR_SIZE=8 '
                     'MSHR_SIZE=4 MSHR_SIZE=16 MSHR_SIZE=12 MSHR_SIZE=8 MSHR_SIZE=20 '
                     'MSHR_SIZE=4',
             shim=False, extra_tests=[], plusargs='',
             seeded=['MSHR_SIZE=[8, 20, 24, 8, 4, 16, 12, 8, 20, 4]']),
        case('seeded-inline-random-single',  # ② 行內 randint 單值 → 固定 seed 的靜態 param
             'import random\n@pytest.mark.parametrize("W", [random.randint(4, 32)])\n'
             'def test_x(W):\n    runner(W=W)\n' + RUN % ('W: int = 4', '{"W": W}'),
             params={'W': 6}, sweep=None, shim=False, extra_tests=[], plusargs='',
             seeded=['W=[6]']),
        case('seeded-inline-random-multi',   # ② 行內 randint 多值 → sweep(pipeline_mac_0017 形)
             'import random\n'
             '@pytest.mark.parametrize("N", [random.randint(5, 32), random.randint(5, 32), '
             'random.randint(5, 24)])\n'
             'def test_x(N):\n    runner(N=N)\n' + RUN % ('N: int = 4', '{"N": N}'),
             params={}, sweep='N=7 N=14 N=15', shim=False, extra_tests=[], plusargs='',
             seeded=['N=[7, 14, 15]']),
        case('seeded-choice-cond-chain',     # ③ choice 條件鏈(hmac_register_0001 形)
             #                              #   × 2 decorator 笛卡兒積(值序 = 官方條件先評)
             'import random\n'
             'def runner(DATA_WIDTH: int = 32, ADDR_WIDTH: int = 4):\n'
             '    parameter = {"DATA_WIDTH": DATA_WIDTH, "ADDR_WIDTH": ADDR_WIDTH}\n'
             'random_data_widths = [8, 32, 64, random.choice([16, 128]) if '
             'random.choice([16, 128]) % 2 == 0 else random.choice([16, 128]) + 1]\n'
             'random_addr_widths = [4, 8, random.choice([2, 8]) if '
             'random.choice([2, 8]) % 2 == 0 else random.choice([2, 8]) + 1]\n'
             '@pytest.mark.parametrize("DATA_WIDTH", random_data_widths)\n'
             '@pytest.mark.parametrize("ADDR_WIDTH", random_addr_widths)\n'
             '@pytest.mark.parametrize("test", range(1))\n'
             'def test_data(DATA_WIDTH, ADDR_WIDTH, test):\n'
             '    runner(DATA_WIDTH=DATA_WIDTH, ADDR_WIDTH=ADDR_WIDTH)\n',
             params={}, sweep='DATA_WIDTH=8,ADDR_WIDTH=4 DATA_WIDTH=8,ADDR_WIDTH=8 '
                     'DATA_WIDTH=8,ADDR_WIDTH=2 DATA_WIDTH=32,ADDR_WIDTH=4 '
                     'DATA_WIDTH=32,ADDR_WIDTH=8 DATA_WIDTH=32,ADDR_WIDTH=2 '
                     'DATA_WIDTH=64,ADDR_WIDTH=4 DATA_WIDTH=64,ADDR_WIDTH=8 '
                     'DATA_WIDTH=64,ADDR_WIDTH=2 DATA_WIDTH=128,ADDR_WIDTH=4 '
                     'DATA_WIDTH=128,ADDR_WIDTH=8 DATA_WIDTH=128,ADDR_WIDTH=2',
             shim=False, extra_tests=[], plusargs='',
             seeded=['DATA_WIDTH=[8, 32, 64, 128]', 'ADDR_WIDTH=[4, 8, 2]']),
        case('derived-ceil-log2-chain',      # ④ math.ceil(log2()) 名字鏈(sync_lifo_0001 形;上游
             #                              #   指派帶行尾註解):依 sweep 變數 → 該維度的衍生鍵
             'import math\n'
             'def runner(DATA_WIDTH: int=0):\n'
             '    ADDR_WIDTH = math.ceil(math.log2(DATA_WIDTH))  # Calculate ADDR_WIDTH\n'
             '    parameter = {"DATA_WIDTH":DATA_WIDTH,"ADDR_WIDTH":ADDR_WIDTH}\n'
             '@pytest.mark.parametrize("DATA_WIDTH", [4,8,16,64,128])\n'
             'def test_areg_param(DATA_WIDTH):\n    runner(DATA_WIDTH = DATA_WIDTH)\n',
             params={}, sweep='DATA_WIDTH=4,ADDR_WIDTH=2 DATA_WIDTH=8,ADDR_WIDTH=3 '
                     'DATA_WIDTH=16,ADDR_WIDTH=4 DATA_WIDTH=64,ADDR_WIDTH=6 '
                     'DATA_WIDTH=128,ADDR_WIDTH=7',
             shim=False, extra_tests=[], plusargs='', seeded=[]),
        case('derived-ceil-log2-commented',  # ④ 同形的 8x3_priority_encoder_0013:dict 本體內行尾註解
             'import math\n'
             'def runner(N):\n'
             '    M = math.ceil(math.log2(N))  # Ensure M is an integer\n'
             '    parameters={"N": N, "M": M},  # Pass parameters dynamically\n'
             'test_param = [4, 8, 16]  # Example values for N\n'
             '@pytest.mark.parametrize("N", test_param)\n'
             'def test_apb(N):\n    runner(N)\n',
             params={}, sweep='N=4,M=2 N=8,M=3 N=16,M=4',
             shim=False, extra_tests=[], plusargs='', seeded=[]),
        case('derived-ceil-log2-two-step',   # ④ 兩步名字鏈(serial_in_parallel_out_0011 形):
             #                              #   衍生鍵併入所依賴的維度,其餘維度照笛卡兒積
             'import math\n'
             'def runner(DATA_WIDTH: int=0, SHIFT_DIRECTION: int = 0):\n'
             '    code_width = math.ceil(math.log2(DATA_WIDTH+1))\n'
             '    parameter = {"DATA_WIDTH":DATA_WIDTH, "SHIFT_DIRECTION": SHIFT_DIRECTION, '
             '"CODE_WIDTH": DATA_WIDTH + code_width}\n'
             '@pytest.mark.parametrize("DATA_WIDTH", [4,8,16])\n'
             '@pytest.mark.parametrize("SHIFT_DIRECTION", [0,1])\n'
             'def test_nbit(DATA_WIDTH,SHIFT_DIRECTION):\n'
             '    runner(DATA_WIDTH = DATA_WIDTH, SHIFT_DIRECTION = SHIFT_DIRECTION)\n',
             params={}, sweep='DATA_WIDTH=4,CODE_WIDTH=7,SHIFT_DIRECTION=0 '
                     'DATA_WIDTH=4,CODE_WIDTH=7,SHIFT_DIRECTION=1 '
                     'DATA_WIDTH=8,CODE_WIDTH=12,SHIFT_DIRECTION=0 '
                     'DATA_WIDTH=8,CODE_WIDTH=12,SHIFT_DIRECTION=1 '
                     'DATA_WIDTH=16,CODE_WIDTH=21,SHIFT_DIRECTION=0 '
                     'DATA_WIDTH=16,CODE_WIDTH=21,SHIFT_DIRECTION=1',
             shim=False, extra_tests=[], plusargs='', seeded=[]),
        case('derived-int-floordiv',         # ⑤ int(//)(serial_in_parallel_out_0014 形)
             'def runner(DATA_WIDTH: int=0):\n'
             '    WIDTH = int(DATA_WIDTH//2)\n'
             '    parameter = {"DATA_WIDTH":DATA_WIDTH, "CRC_WIDTH": WIDTH}\n'
             '@pytest.mark.parametrize("DATA_WIDTH", [5,8])\n'
             'def test_x(DATA_WIDTH):\n    runner(DATA_WIDTH = DATA_WIDTH)\n',
             params={}, sweep='DATA_WIDTH=5,CRC_WIDTH=2 DATA_WIDTH=8,CRC_WIDTH=4',
             shim=False, extra_tests=[], plusargs='', seeded=[]),
        case('derived-pow-static',           # ⑥ pow:靜態 2**N(N = 簽名預設)→ 靜態 param
             'def runner(N: int = 3):\n    SIZE = 2**N\n    parameters = {"SIZE": SIZE}\n',
             params={'SIZE': 8}, sweep=None, shim=False, extra_tests=[], plusargs='',
             seeded=[]),
        case('seeded-tuple-pairs',           # ⑦ random tuple 對清單(cascaded_adder_0001 形)
             'import random\n'
             "def runner(IN_DATA_NS, IN_DATA_WIDTH):\n    parameters = {'IN_DATA_NS': IN_DATA_NS , "
             "'IN_DATA_WIDTH': IN_DATA_WIDTH }\n"
             'test_param = [(random.randint(1, 500), random.randint(1, 500)) for _ in range(5)]\n'
             '@pytest.mark.parametrize("IN_DATA_NS ,IN_DATA_WIDTH", test_param )\n'
             'def test_tree_adder(IN_DATA_NS, IN_DATA_WIDTH):\n'
             '    runner(IN_DATA_NS, IN_DATA_WIDTH)\n',
             params={}, sweep='IN_DATA_NS=48,IN_DATA_WIDTH=157 IN_DATA_NS=176,IN_DATA_WIDTH=38 '
                     'IN_DATA_NS=452,IN_DATA_WIDTH=20 IN_DATA_NS=123,IN_DATA_WIDTH=85 '
                     'IN_DATA_NS=492,IN_DATA_WIDTH=465',
             shim=False, extra_tests=[], plusargs='',
             seeded=['IN_DATA_NS,IN_DATA_WIDTH=[48, 176, 452, 123, 492]']),
        case('seeded-tuple-pow-getrandbits',  # ⑥ 2**VAR + random.getrandbits(VAR):test 本體內
             #                              #   依 sweep 變數的衍生值,逐組態抽
             #                              #   (cascaded_adder_0025 形;清單先抽、組態序續抽)
             'import random\n'
             "def runner(IN_DATA_NS, IN_DATA_WIDTH, REG):\n    parameters = {'IN_DATA_NS': IN_DATA_NS , "
             "'IN_DATA_WIDTH': IN_DATA_WIDTH, 'REG' : REG }\n"
             'test_param = [(random.randint(1, 10), random.randint(1, 15)) for _ in range(3)]\n'
             '@pytest.mark.parametrize("NUM_STAGES ,IN_DATA_WIDTH", test_param )\n'
             'def test_tree_adder(NUM_STAGES, IN_DATA_WIDTH):\n'
             '    IN_DATA_NS = 2**NUM_STAGES\n'
             '    REG = random.getrandbits(NUM_STAGES)\n'
             '    runner(IN_DATA_NS, IN_DATA_WIDTH, REG)\n',
             params={}, sweep='IN_DATA_WIDTH=5,IN_DATA_NS=4,REG=0 IN_DATA_WIDTH=2,IN_DATA_NS=64,REG=61 '
                     'IN_DATA_WIDTH=4,IN_DATA_NS=2,REG=1',
             shim=False, extra_tests=[], plusargs='',
             seeded=['NUM_STAGES,IN_DATA_WIDTH=[2, 6, 1]', 'REG=[0, 61, 1]']),
        case('seeded-dup-config-fresh-draw',  # 重複的 sweep 組態:隨機衍生值逐次叫用各抽
             #                              #   (官方每次叫用 test 都重抽;不吃 memo)
             'import random\n'
             "def runner(IN_DATA_WIDTH, REG):\n    parameters = {'IN_DATA_WIDTH': IN_DATA_WIDTH, "
             "'REG': REG}\n"
             '@pytest.mark.parametrize("NUM_STAGES ,IN_DATA_WIDTH", [(2, 5), (2, 5), (1, 3)])\n'
             'def test_x(NUM_STAGES, IN_DATA_WIDTH):\n'
             '    REG = random.getrandbits(NUM_STAGES)\n'
             '    runner(IN_DATA_WIDTH, REG)\n',
             params={}, sweep='IN_DATA_WIDTH=5,REG=0 IN_DATA_WIDTH=5,REG=1 IN_DATA_WIDTH=3,REG=0',
             shim=False, extra_tests=[], plusargs='', seeded=['REG=[0, 1, 0]']),
        case('loop-built-list-ambig',        # ⑧ 負樣本:迴圈建 list = 自訂函式(白名單外;
             #                              #   modified_booth_mul_0002 / square_root_0003 形)
             #                              #   → 必須維持 ambig_sweep
             'def get_powers_of_two_pairs(iterations):\n'
             '    value = 4\n    pairs = []\n    for _ in range(iterations):\n'
             '        pairs.append(value)\n        value *= 2\n    return pairs\n'
             'pairs = get_powers_of_two_pairs(5)\n'
             '@pytest.mark.parametrize("WIDTH",pairs)\n'
             'def test(WIDTH):\n    runner(WIDTH)\n'
             + RUN % ('WIDTH', "{'WIDTH': WIDTH}"),
             reason='ambig_sweep', seeded=[],
             why=["pairs = [](空清單;首個同名指派) + 'WIDTH' 依賴無定義的名 ['WIDTH']"]),
        case('seeded-static-random-dict-value',  # data_bus_controller_0001 形:無 parametrize,
             #                                  #   單一隨機值 → 固定 seed 的靜態 param
             'import random\n@pytest.mark.tb\ndef test_x():\n'
             '    parameter = {"AFINITY": random.randint(0, 1)}\n',
             params={'AFINITY': 0}, sweep=None, shim=False, extra_tests=[], plusargs='',
             seeded=['AFINITY=[0]']),
        case('seeded-for-loop-list',        # for VAR in NAME:隨機 identifier 清單 → seeded 展開
             'import random\nwidths = [random.randint(1, 8) for _ in range(3)]\n'
             'def runner():\n    for W in widths:\n        parameters = {"WIDTH": 8, "W": W}\n',
             params={'WIDTH': 8}, sweep='W=2 W=5 W=6', shim=False, extra_tests=[], plusargs='',
             seeded=['W=[2, 5, 6]']),
        case('seeded-zip-lists',            # zip 清單隨機 → seeded 展開
             'import random\nla = [random.randint(1, 4) for _ in range(2)]\n'
             'lb = [random.randint(10, 40) for _ in range(2)]\n'
             'def runner():\n    for A, B in zip(la, lb):\n        parameters = {"A": A, "B": B}\n',
             params={}, sweep='A=1,B=20 A=3,B=12', shim=False, extra_tests=[], plusargs='',
             seeded=['A,B=[1, 3]']),
        case('derived-getenv-str-default',  # caesar_cipher_0024 形:getenv 預設 = str(算式),
             #                              #   多行 dict、行尾註解
             'import os\n'
             'PHRASE_WIDTH = os.getenv("PHRASE_WIDTH", "64")  # Default to 8 bits\n'
             'PHRASE_LEN = os.getenv("PHRASE_LEN", str(int(PHRASE_WIDTH) // 8))  # Default\n'
             'def test_runner():\n    os.environ["PHRASE_WIDTH"] = PHRASE_WIDTH\n'
             '    runner = get_runner(sim)\n'
             '    runner.build(\n        always=True,\n'
             '        parameters={\n'
             '            "PHRASE_WIDTH": PHRASE_WIDTH,\n'
             '            "PHRASE_LEN": PHRASE_LEN\n'
             '        }\n    )\n',
             params={'PHRASE_LEN': 8, 'PHRASE_WIDTH': 64}, sweep=None, shim=False,
             extra_tests=[], plusargs='', seeded=[]),
        case('helper-scope-assign-not-picked-up',  # 負樣本:helper 內的同名指派不是 build 參數的定義
             'import random\n' + RUN % ('W', '{"W": W}') +
             'def helper():\n    W = random.randint(1, 9)\n    return W\n'
             'def test_x():\n    runner(helper())\n',
             reason='bad_params', seeded=[],
             why=["'W' 依賴無定義的名 ['W']"]),
        case('custom-fn-random-tuple-unpack',   # 負樣本:montgomery_0001 形(自訂函式 + tuple 解包)
             'import random\n'
             "def runner(N, R, R_INVERSE):\n    parameters = {'N':N, 'R':R, 'R_INVERSE': R_INVERSE}\n"
             'def pick():\n    while True:\n        N = random.randint(3, 1000)\n'
             '        R = 2**random.randint(2,10)\n        return N, R, R % 7\n'
             'def test_redc():\n    for _ in range(5):\n        N, R, R_INVERSE = pick()\n'
             '        runner(N, R, R_INVERSE)\n',
             reason='bad_params', seeded=[],
             why=["'N' 依賴無定義的名 ['N']"]),
        case('dict-list-custom-fn',         # 負樣本:sprite_0004 形(dict 清單由自訂函式產生)
             'import random\n'
             'def runner(A):\n    parameters = {"A": A}\n'
             'def gen():\n    return {"A": random.randint(1, 4), "B": 2}\n'
             'random_parameters = [gen() for _ in range(5)]\n'
             '@pytest.mark.parametrize("param_set", random_parameters)\n'
             'def test_data(param_set):\n    runner(param_set["A"])\n',
             reason='bad_params', seeded=[],
             why=["random_parameters = [gen() for _ in range(5)](非整數清單) + "
                  "'A' 依賴無定義的名 ['A']"]),
        case('itertools-product-ambig',     # 負樣本:prim_max_0001 形(list(product(…))= 白名單外)
             'from itertools import product\n'
             'na = [4, 8]\nwb = [8, 16]\n'
             'parameter_combinations = list(product(na, wb))\n'
             '@pytest.mark.parametrize("NumSrc, Width", parameter_combinations)\n'
             'def test_x(NumSrc, Width):\n    runner(NumSrc=NumSrc, Width=Width)\n'
             + RUN % ('NumSrc: int = 4, Width: int = 8',
                      '{"NumSrc": NumSrc, "Width": Width}'),
             reason='ambig_sweep', seeded=[],
             why=["parameter_combinations = list(product(na, wb))(非清單字面 / 不可解)"]),
        case('unsafe-expr-banned',          # 負樣本:粗篩(__ 子字串)→ 不可解,不進 eval
             'import random\n'
             + RUN % ('', '{"W": (1).__class__}'),
             reason='bad_params', seeded=[]),
    ] if x]

    # ── SL3-B:cid007 face 判準解析樣本 — 官方 synth.py 11 版 / lint.py 4 版的全部語義
    #    變體(已知形,逐題代碼解析)+ 已知形外負樣本(必須維持 cid007_synthlint 拒收、gap
    #    記明)。合成樣本照官方結構逐行拼(synth.py 的改善段 = 迴圈條件 × 聚合 × 門檻來源)。
    TCL = ('read_verilog -sv /code/rtl/*.sv\nhierarchy -check -top top\n'
           'check -noinit -initdrv -assert\nproc; opt; fsm; opt; memory; opt\n'
           'techmap; opt\nsynth -top top\nclean\nwrite_verilog -noattr /code/rundir/netlist.v\n')
    LINT_PY = ('import subprocess\n\ndef test_lint():\n    cmd = "%s"\n'
               '    assert subprocess.run(cmd, shell=True).returncode == 0, '
               '"Linting return errors."\n' % _LINT_CMD)
    VLT = '`verilator_config\nlint_off -rule DECLFILENAME\n'
    FENV = ENV + 'IMPROVEMENTS = cells wires\nCELLS = 10\nWIRES = 12\nPERCENT_CELLS = 5\n'

    def compose(second, target):
        return ('services:\n  sanity:\n    image: __OSS_SIM_IMAGE__\n'
                '    command     : pytest /src/test_runner.py -s -v '
                '-o cache_dir=/rundir/harness/.cache\n\n'
                '  %s:\n    image: __OSS_SIM_IMAGE__\n    command: pytest /src/%s -s -v\n'
                % (second, target))

    def synth_py(mode='percent', strict=True, rc=False, off=False, scripts=False):
        """合成官方形 synth.py:mode ∈ percent | any-pct | any;strict = 正則 error 掃描
        (否則子串);rc = `X = synth()` 後緊接 assert;off = 改善段整段註解掉(none);
        scripts = tcl 掛 /code/scripts(未接線殘留那兩版的 cmd 形)。"""
        code = ['import os', 'import re', 'import subprocess', '', 'def synth():',
                '    cmd = "yosys -s %s -l /code/rundir/synth.log"' % (
                    '/code/scripts/synth.tcl' if scripts else '/src/synth.tcl'),
                '    return subprocess.run(cmd, shell=True).returncode', '',
                'def parse_yosys_log(log_path):', '    stats = {}', '    has_error = False',
                "    with open(log_path, 'r') as file:", '        for line in file:']
        code.append(r"            if re.search(r'\berror\b[:;.\s]', line.lower()):"
                    if strict else '            if "error" in line.lower():')
        code += ['                has_error = True', '    return stats, has_error', '',
                 'def test_yosys():', '    log_file = "/code/rundir/synth.log"',
                 '    stats_after, error_after = parse_yosys_log(log_file)']
        code[-1:-1] = (['    synth_error = synth()',
                        '    assert synth_error == 0, "Error to run synthesis"']
                       if rc else ['    synth()'])
        cond, body = {'percent': (_SYNTH_THR, 'improvement_status[key] = True'),
                      'any-pct': (_SYNTH_THR, 'improvement_found = True'),
                      'any': (_SYNTH_NOTHR, 'improvement_found = True')}[mode]
        tail = ['    improvs = os.environ.get("IMPROVEMENTS")', '    improvs = improvs.split(" ")',
                '    improvement_status = {}', '    improvement_found = False',
                '    for key in improvs:', '        up_key = str(key).upper()',
                '        value_before = int(os.environ.get(up_key))',
                '        value_after = stats_after[f"Number of {key}"]',
                '        difference = value_after - value_before',
                '        percent_limit = int(os.environ.get(f"PERCENT_{up_key}", "0"))',
                '        variation = ((value_before - value_after) / value_before) * 100',
                '        if %s:' % cond, '            %s' % body]
        if mode == 'percent':
            tail.append('    improvement_found = all(improvement_status.values())')
        tail.append('    assert improvement_found, "Optimization failed."')
        if off:
            tail = ['    #' + l[4:] for l in tail]
        return '\n'.join(code + tail) + '\n'

    def fcheck(name, files, ctx=CTX, tid=None, faces=None, axes=None, reason=None, gap=None,
               lint_only=False, entries=None, out_has=(), yaml_has=()):
        """face 樣本斷言:reason/gap = 期望拒收(原桶 + gap 明細;gap '' = 只比歸類);
        faces/axes/lint_only/entries = 期望收題(verifier 名單 / synth 面軸 / 僅 lint 面 /
        task.yaml 條目序);out_has / yaml_has = 輸出檔 / task.yaml 必含的內容。"""
        row = {'id': tid or 'syn_%s' % name, 'harness': {'files': files},
               'input': {'context': ctx, 'prompt': 'face sample prompt'},
               'categories': ['cid007', 'easy']}
        t = transcribe(row, [])
        if reason is not None:
            gap_ok = gap == '' or any(gap in g for g in t.get('gaps', []))
            if t['ok'] or t['reason'] != reason or not gap_ok:
                return '%s: want reject %s[%s], got %s' % (
                    name, reason, gap, 'ok' if t['ok'] else '%s %s' % (t['reason'], t['note']))
            return None
        if not t['ok']:
            return '%s: want ok, got %s [%s]' % (name, t['reason'], t['note'])
        got = [n for n, _fx in t['faces']]
        if got != faces or t['lint_only'] != lint_only:
            return '%s: want faces %s lint_only=%s, got %s lint_only=%s' % (
                name, faces, lint_only, got, t['lint_only'])
        out, _hidden = build_task(row, t)
        y = out['task.yaml']
        ents = re.findall(r'(?m)^  - name: (\S+)', y)
        if ents != (entries or ([] if lint_only else ['cocotb2']) + faces):
            return '%s: verifier 條目 want %s, got %s' % (name, entries, ents)
        if any(p in out for p in ('private/tb/synth.py', 'private/tb/lint.py')):
            return '%s: face 腳本誤進 private/tb' % name
        if any(p not in out for p in out_has) or any(s not in y for s in yaml_has):
            return '%s: 輸出缺 %s / task.yaml 缺 %s' % (
                name, [p for p in out_has if p not in out], [s for s in yaml_has if s not in y])
        for n in faces:
            oo, _h = build_task(row, t, only=n)      # 隔離煙囪用的單條目形
            if re.findall(r'(?m)^  - name: (\S+)', oo['task.yaml']) != [n]:
                return '%s: only=%s 的條目不唯一' % (name, n)
        if 'cid007-synth' in faces:
            fx = t['faces'][0][1]
            got_ax = {'mode': fx['mode'], 'strict_regex': fx['strict_regex'],
                      'assert_rc': fx['assert_rc'], 'pct': fx['pct'], 'keys': fx['keys']}
            if got_ax != axes:
                return '%s: axes want %r, got %r' % (name, axes, got_ax)
            if (re.search(r'/code/|/src/', fx['tcl'])
                    or 'read_verilog -sv rtl/*.sv' not in fx['tcl']
                    or 'write_verilog -noattr rundir/netlist.v' not in fx['tcl']):
                return '%s: synth.tcl 路徑改寫不全:%r' % (name, fx['tcl'][:200])
            if out.get('private/face/synth.tcl') != fx['tcl'] \
                    or out.get('private/face/before/top.sv') != CTX['rtl/top.sv']:
                return '%s: private/face 的 synth.tcl / before 快照不符' % name
            j = out['private/face/synth.judge']
            want_j = ['MODE=%s' % axes['mode'], 'STRICT_REGEX=%d' % axes['strict_regex'],
                      'ASSERT_RC=%d' % axes['assert_rc'], 'TOP=top', 'SRCS=rtl/*.sv',
                      'TOPFILE=top.sv']
            if any(not re.search(r'(?m)^%s$' % re.escape(w), j) for w in want_j) \
                    or '#   OFFICIAL_CELLS=10' not in j or '#   OFFICIAL_WIRES=12' not in j:
                return '%s: synth.judge 缺 %s / OFFICIAL_* 註解:%s' % (name, want_j, j)
        if 'cid007-lint' in faces and out.get('private/face/lint_config.vlt') != VLT:
            return '%s: lint_config.vlt 非原樣' % name
        return None

    def synth_files(**over):
        files = {'src/.env': FENV, 'src/test_runner.py': RUN % ('', '{}'),
                 'src/test_top.py': TB_PLAIN, 'docker-compose.yml': compose('synth', 'synth.py'),
                 'src/synth.py': synth_py(), 'src/synth.tcl': TCL}
        for k, v in over.items():
            if v is None:
                files.pop(k, None)
            else:
                files[k] = v
        return files

    def lint_files(**over):
        files = {'src/.env': ENV, 'src/test_runner.py': RUN % ('', '{}'),
                 'src/test_top.py': TB_PLAIN, 'docker-compose.yml': compose('lint', 'lint.py'),
                 'src/lint.py': LINT_PY, 'src/lint_config.vlt': VLT}
        for k, v in over.items():
            if v is None:
                files.pop(k, None)
            else:
                files[k] = v
        return files

    PCT = {'mode': 'percent', 'strict_regex': 1, 'assert_rc': 0, 'keys': ['cells', 'wires']}
    fails += [x for x in [
        fcheck('face-percent-all-strict',       # 36a91ca1 形:每鍵都須達門檻、正則掃 error、不 assert rc
               synth_files(), faces=['cid007-synth'],
               axes=dict(PCT, pct={'cells': 5, 'wires': 0})),
        fcheck('face-percent-all-strict-rc',    # 32fd3a9e 形:`synth_error = synth()` 後緊接 assert
               synth_files(**{'src/synth.py': synth_py(rc=True)}), faces=['cid007-synth'],
               axes=dict(PCT, assert_rc=1, pct={'cells': 5, 'wires': 0})),
        fcheck('face-any-pct-loose',            # 74f68ba9 / 3d229408 / bff61b77 / f12f5dd0 形:
               synth_files(**{'src/synth.py': synth_py('any-pct', strict=False)}),   # 任一鍵達門檻
               faces=['cid007-synth'],
               axes={'mode': 'any-pct', 'strict_regex': 0, 'assert_rc': 0,
                     'keys': ['cells', 'wires'], 'pct': {'cells': 5, 'wires': 0}}),
        fcheck('face-any-loose-scripts',        # 5735aa24 / 97267fc7 形:任一鍵下降、子串掃 error
               synth_files(**{'src/synth.py': synth_py('any', strict=False, scripts=True)}),
               faces=['cid007-synth'],
               axes={'mode': 'any', 'strict_regex': 0, 'assert_rc': 0,
                     'keys': ['cells', 'wires'], 'pct': {'cells': 5, 'wires': 0}}),
        fcheck('face-none-commented',           # e274c9ae 形:改善段整段註解掉 = 只看 log 無 error
               synth_files(**{'src/synth.py': synth_py(off=True)}), faces=['cid007-synth'],
               axes={'mode': 'none', 'strict_regex': 1, 'assert_rc': 0,
                     'keys': ['cells', 'wires'], 'pct': {}}),
        fcheck('face-lint-with-tb',             # lint 面 + sim 面:條目序 cocotb2 → cid007-lint
               lint_files(), faces=['cid007-lint']),
        fcheck('face-lint-leftover-synth',      # v1.1.0 實測 9 題形:compose 只跑 lint,
               lint_files(**{'src/synth.py': synth_py('any', strict=False, scripts=True),   # src/ 的
                             'src/Dockerfile.synth': 'FROM x\n'}),                          # synth.py 是殘留
               faces=['cid007-lint']),
        fcheck('face-file-unwired',             # compose 無 synth / lint service = 非 face 題
               {'src/.env': ENV, 'src/test_runner.py': RUN % ('', '{}'),
                'src/test_top.py': TB_PLAIN,
                'docker-compose.yml': compose('direct', 'test_runner.py'),
                'src/synth.py': synth_py()},
               faces=[]),
        fcheck('face-lint-only-notb',           # MODULE 非 test_ 前綴的白名單題:僅 lint 面
               lint_files(**{'src/.env': ENV.replace('MODULE = test_top', 'MODULE = ctrl'),
                             'src/ctrl.py': TB_PLAIN, 'src/test_top.py': None}),
               tid='cvdp_copilot_car_parking_management_0031', faces=['cid007-lint'], lint_only=True),
        fcheck('face-lint-only-notb-deps',      # 同上的多檔形(elevator_control_0033 形):deps → srcs
               lint_files(**{'src/.env': ENV.replace(
                   'VERILOG_SOURCES = /code/rtl/top.sv',
                   'VERILOG_SOURCES = /code/rtl/sub.sv /code/rtl/top.sv').replace(
                   'MODULE = test_top', 'MODULE = ctrl'),
                   'src/ctrl.py': TB_PLAIN, 'src/test_top.py': None}),
               ctx={'rtl/top.sv': 'module top(input logic clk); endmodule',
                    'rtl/sub.sv': 'module sub; endmodule'},
               tid='cvdp_copilot_elevator_control_0033', faces=['cid007-lint'], lint_only=True,
               out_has=['public/deps/sub.sv'], yaml_has=['    srcs: public/deps/sub.sv']),
        # 負樣本:已知形外 / 官方自身不可跑 → 維持原桶拒收
        fcheck('face-lint-only-notb-outside-whitelist',
               lint_files(**{'src/.env': ENV.replace('MODULE = test_top', 'MODULE = ctrl'),
                             'src/ctrl.py': TB_PLAIN, 'src/test_top.py': None}),
               reason='no_tb', gap=''),
        fcheck('face-tcl-missing', synth_files(**{'src/synth.tcl': None}),
               reason='cid007_synthlint', gap='synth_tcl_missing'),
        fcheck('face-top-mismatch', synth_files(**{'src/synth.tcl': TCL.replace(
            'hierarchy -check -top top', 'hierarchy -check -top other')}),
            reason='cid007_synthlint', gap='synth_top_mismatch'),
        fcheck('face-baseline-bad', synth_files(**{'src/.env': FENV.replace('CELLS = 10', 'CELLS = x')}),
               reason='cid007_synthlint', gap='synth_baseline'),
        fcheck('face-improve-cond-unknown',
               synth_files(**{'src/synth.py': synth_py('any').replace(
                   'if difference < 0:', 'if difference <= 0:')}),
               reason='cid007_synthlint', gap='synth_improvement 未知形'),
        fcheck('face-improve-agg-unknown',
               synth_files(**{'src/synth.py': synth_py().replace(
                   '    improvement_found = all(improvement_status.values())\n', '')}),
               reason='cid007_synthlint', gap='synth_improvement 未知形'),
        fcheck('face-improve-form-unknown',   # 改善段有作用,但構成行的官方形被改(降幅分母)
               synth_files(**{'src/synth.py': synth_py().replace(
                   'variation = ((value_before - value_after) / value_before) * 100',
                   'variation = ((value_before - value_after) / value_after) * 100')}),
               reason='cid007_synthlint', gap='synth_variation 形未知'),
        fcheck('face-stats-lookup-unknown',   # stats 查鍵的寫法換形(語義可能同、但不猜)
               synth_files(**{'src/synth.py': synth_py().replace(
                   'value_after = stats_after[f"Number of {key}"]',
                   'value_after = stats_after["Number of " + key]')}),
               reason='cid007_synthlint', gap='synth_stats 形未知'),
        fcheck('face-scan-unknown',
               synth_files(**{'src/synth.py': synth_py().replace(
                   "if re.search(r'\\berror\\b[:;.\\s]', line.lower()):", 'if "ERROR" in line.upper():')}),
               reason='cid007_synthlint', gap='synth_error_scan 未知形'),
        fcheck('face-lint-cmd-unknown', lint_files(**{'src/lint.py': LINT_PY.replace('-Wall ', '')}),
               reason='cid007_synthlint', gap='lint_cmd_unknown'),
        fcheck('face-lint-sources-empty', lint_files(**{'src/.env': ENV.replace(
            'VERILOG_SOURCES = /code/rtl/top.sv', 'VERILOG_SOURCES = ')}),
            reason='cid007_synthlint', gap='lint_sources_empty'),
        fcheck('face-compose-unknown',
               synth_files(**{'docker-compose.yml': compose('synth', 'other.py')}),
               reason='cid007_synthlint', gap='compose_synth'),
    ] if x]
    return fails


# ── S0:萃取器單元自檢(恆開)────────────────────────────────────────────────
_fails = extractor_selftest()
if _fails:
    print('萃取器單元自檢失敗(%d 個樣本不符)— 萃取器自身壞,產出不可信:' % len(_fails),
          file=sys.stderr)
    for x in _fails:
        print('  FAIL ' + x, file=sys.stderr)
    sys.exit(3)

stats = {'total': len(rows), 'no_tb': 0, 'cid007_synthlint': 0, 'ref_leak': 0,
         'bad_params': 0, 'top_ambig': 0, 'multi_src_gap': 0, 'tb_env_gap': 0,
         'ambig_sweep': 0, 'taken': 0, 'buckets': {}, 'with_deps': 0,
         'param_sweep': 0, 'plusargs': 0, 'env_gap_names': {}}
for k in NEW_REASONS:
    stats[k] = 0
stats.update({'selftest_unit': 'PASS', 'smoke_reject': 0, 'module_extra_dropped': 0,
              'tb_shim': 0, 'sweep_env_collapsed': 0, 'nondet_tail': 0,
              'face_synth': 0, 'face_lint': 0, 'face_both': 0, 'face_only_lint': 0})
rows_by_id = {r['id']: r for r in rows}
notes = []            # (題名, 類, 說明)— SL2 新歸類與已記差異的逐題明細
picks = {}
smoke = {'ok': 0, 'ok-inherent': 0, 'reject': 0, 'unverified': 0, 'seconds': 0.0,
         'inherent': {}, 'detail': [], 'face_isolated': {}}

for r in rows:
    t = transcribe(r, notes)
    if not t['ok']:
        stats[t['reason']] += 1
        for n in t['gap']:
            stats['env_gap_names'][n] = stats['env_gap_names'].get(n, 0) + 1
        if (t['reason'] not in OLD_REASONS or len(t['reasons']) > 1
                or t.get('gaps')):   # cid007 face 提取的 gap 逐題留痕
            notes.append((r['id'], t['reason'], t['note']))
        continue
    if SELFTEST:
        if ONLY is None or ONLY.search(r['id']):
            # 動態自檢於 scratch 副本;失敗 = 拒收(不進 picks)
            out, _hidden = build_task(r, t)
            verdict, cls, secs, note = selftest_task(r, out, t)
            smoke['seconds'] += secs
            smoke['detail'].append({'id': r['id'], 'verdict': verdict, 'class': cls,
                                    'seconds': secs, 'note': note})
            if verdict == 'reject':
                stats['smoke_reject'] += 1
                notes.append((r['id'], cls, note))
                continue
            smoke[verdict] += 1
            if verdict == 'ok-inherent':
                smoke['inherent'][cls] = smoke['inherent'].get(cls, 0) + 1
        else:
            smoke['unverified'] += 1
    cid, diff = r['categories'][0], r['categories'][1]
    picks.setdefault((cid, diff), []).append(t)

chosen = []
for bucket in sorted(picks):
    chosen += sorted(picks[bucket], key=lambda t: t['id'])[:per_bucket]
    stats['buckets']['%s/%s' % bucket] = min(len(picks[bucket]), per_bucket)
for t in chosen:
    out, _hidden = build_task(rows_by_id[t['id']], t)
    write_task(out, os.path.join(pack, t['id']))
    stats['with_deps'] += bool(t['deps'])
    stats['param_sweep'] += bool(t['sweep'])
    stats['plusargs'] += bool(t['plusargs'])
    stats['tb_shim'] += t['need_shim']
    stats['sweep_env_collapsed'] += bool(t['collapsed'])
    stats['module_extra_dropped'] += bool(t['extra_tests'])
    if t['collapsed']:
        notes.append((t['id'], 'sweep_env_collapsed', ','.join(t['collapsed'])))
    if t['extra_tests']:
        notes.append((t['id'], 'module_extra_dropped',
                      ' '.join(os.path.basename(n) for n in t['extra_tests'])))
    # SL3-B:cid007 face 面 — 形態與已記差異逐題留痕(判準軸 = private/face/synth.judge)
    stats['face_synth'] += any(n == 'cid007-synth' for n, _fx in t['faces'])
    stats['face_lint'] += any(n == 'cid007-lint' for n, _fx in t['faces'])
    stats['face_both'] += len(t['faces']) == 2
    for name, fx in t['faces']:
        if name == 'cid007-synth':
            notes.append((t['id'], 'face_synth', 'mode=%s regex=%s rc_assert=%d keys=%s pct=%s '
                          'official=%s(僅供查;基線 = 當場重綜合 before)' % (
                              fx['mode'], 'strict' if fx['strict_regex'] else 'substring',
                              fx['assert_rc'], ','.join(fx['keys']) or '-',
                              ','.join('%s=%d' % (k, v) for k, v in fx['pct'].items()) or '-',
                              ','.join('%s=%d' % (k, v) for k, v in fx['official'].items()) or '-')))
        else:
            notes.append((t['id'], 'face_lint', 'verilator --lint-only -Wall + lint_config.vlt 原樣'
                          '(版本差異 = 已記差異)'))
    if t['lint_only']:
        stats['face_only_lint'] += 1
        notes.append((t['id'], 'face_only_lint', 'MODULE=%s 非 test_ 前綴 → sim 面未轉錄'
                      '(cocotb2 的 test_*.py glob 模組面不收)= 已記差異' % t['module']))
    stats['taken'] += 1
chosen_ids = {t['id'] for t in chosen}
stats['nondet_tail'] = len({n[0] for n in notes
                            if n[1] == 'nondet_tail' and n[0] in chosen_ids})
notes = [n for n in notes if n[1] not in ('nondet_tail', 'seeded_random')
         or n[0] in chosen_ids]
pruned = prune_stale(chosen_ids)

if SELFTEST:
    smoke['seconds'] = round(smoke['seconds'], 2)
    rep = os.path.join(REPO, '_builds', 'cvdp-selftest')
    os.makedirs(rep, exist_ok=True)
    with open(os.path.join(rep, 'selftest.json'), 'w') as f:
        json.dump({'smoke': smoke, 'notes': notes, 'pruned': pruned,
                   'pack': pack, 'budget': SMOKE_BUDGET}, f, ensure_ascii=False, indent=1)

print('CVDP 轉錄統計:', json.dumps(stats, ensure_ascii=False))
print('SL2 自檢:單元樣本 PASS;pruned_stale=%d%s' % (
    pruned, (';動態自檢 ' + json.dumps({k: v for k, v in smoke.items() if k != 'detail'},
                                       ensure_ascii=False)) if SELFTEST else '(未開啟)'))
for tid, kind, note in notes:
    print('  SL2 %-46s %-26s %s' % (tid[13:], kind, note))
PYEOF

echo "taskpacks:"
ls "$PACK" | wc -l
