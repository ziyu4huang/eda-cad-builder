#!/usr/bin/env bash
# make_cvdp_taskpack.sh —(網路機)抓 CVDP dataset → 轉錄 committed taskpack。
# 鐵則 3 慣例(同 make_asap7_pnr_fixture.sh):來源快取
# vendor/src/cvdp-fixture/(audit 對 *-fixture 免 MANIFEST),離線端零觸網;
# 成品(轉錄 taskpack)commit 進 repo。
# 用法:tools/make_cvdp_taskpack.sh [PER_BUCKET]   # 每 (cid,difficulty) 桶取前 N
#       題;全量 = tools/make_cvdp_taskpack.sh 999(2026-12-13 AB2 = 999)
# 選題 = 決定性:桶內按 id 排序取前 N 個通過過濾的題 — 同 cache 重跑必產同 pack。
# 過濾(nonagentic no_commercial 面;cid007 synth/lint 另立 verifier 再收):
#   1. harness 有 cocotb TB(官方 .env MODULE 清單;無 MODULE 欄 = 全部 test_*.py);
#      無 synth.py/lint.py/Dockerfile.synth
#   2. reference 必為空(官方抽掉;非空 = 汙染,拒收)
#   3. build parameters 可全萃為整數(test_runner 的 parameter/parameters = {…};
#      預設值來源 = 函式簽名 / os.getenv 預設 / parametrize 單值 / plain 常數
#      指派(int 與 bool)/ sweep 變數佔位;不可解 = 拒收不靜默丟參數)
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
#      = 已記差異,nondet_tail);行內隨機清單、餵 build 參數卻解不出整數的
#      decorator(資料向量 / 不可解)→ ambig_sweep
#   S4 sweep 鍵不得由 TB 以 env 讀取(cocotb2 driver 只匯出靜態 params 的 env;
#      實測 sweep 鍵不匯出):有整數預設值 → 坍縮為該預設值(單一組態,
#      sweep_env_collapsed = 已記差異);無預設值 → sweep_env_gap
#   S5 plusargs 面:verifier 只支援單一 plusarg sweep 且與 param_sweep 互斥 —
#      TB 讀多個 plusargs → plusargs_gap;與 param_sweep 併存 → plusargs_sweep
#   動態(SELFTEST=1;需 stage python + _variants/cocotb2 + iverilog 已建置):
#   D1 TB 動態 import(cocotb2 variant 環境,暖機後):ModuleNotFoundError → tb_import
#   D2 stub 煙囪(stub-copy 跑 cocotb2 verifier,預算 SELFTEST_BUDGET 秒;class 由
#      ab.py 判):harness-error → smoke_harness-error;compile-error 只放行「stub
#      本質不可編譯」兩形 = 題目要求改名/新增 top(top-rename)或引入參數
#      (param-introduce)— 編譯錯誤僅此一形才放行,計 smoke_inherent;其餘 →
#      smoke_compile-error。validity(無起點檔)/ tb-fail / timeout / pass = sim 有跑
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
import os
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


def _resolve_list(tr_code, name, notes=None, tid=''):
    """NAME = [整數…] 指派的解析 → 整數清單。

    右值為頂層 `+` 串接形時逐段解析:list literal 整數段 / 另一個可解的 identifier
    清單 → 串接;之後若接 **隨機尾段**(上游「最小值 + 預設值 + 隨機」慣用:
    `[2] + [4] + [random…]`)→ 取決定性前綴,尾段不入面(記 nondet 尾段差異);
    尾段不隨機卻解不出(靜默丟參數)→ 'NONDET' 拒收。首個 list literal 內含
    random = 官方自身不可重現 → 'NONDET';其餘不可解 = None。
    """
    m = re.search(r'^[ \t]*%s\s*=[ \t]*' % re.escape(name), tr_code, re.M)
    if not m:
        return None
    out = []
    for i, t in enumerate(_split_top(_rhs(tr_code, m.end()), sep='+')):
        ml = re.fullmatch(r'\[([^\]]*)\]', t)
        if ml is not None:
            body = ml.group(1)
            if 'random' in body:
                if i == 0:
                    return 'NONDET'
                if notes is not None:
                    notes.append((tid, 'nondet_tail', name))
                break                      # 隨機尾段:決定性前綴照收
            elif body.strip():
                lits = _lits(body)
                if not (lits and all(_int(v) is not None for v in lits)):
                    return 'NONDET' if i else None
                out += [int(v) for v in lits]
        elif re.fullmatch(r'\w+', t):      # 串接另一個 identifier 清單
            sub = _resolve_list(tr_code, t, None, tid)
            if not sub or sub == 'NONDET':
                return 'NONDET' if i else None
            out += sub
        else:
            return 'NONDET'                 # 不可解的尾段(非隨機)= 靜默丟參數 → 拒收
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


def deco_dim(tr_code, args, spec, notes, tid):
    """單一 decorator → (狀態, 組態維度)。維度 = 對位 args 的值 tuple 清單。

    'ok'         整數面(單筆 = 官方單一組態 → defaults;多筆 = sweep 維度)
    'skip'       不構成整數面:range(n) 重複執行 deco / 整數以外的資料向量
    'unresolved' identifier 指向不可解的清單
    'AMBIG'      random(官方逐 run 變)或契約外
    """
    if args is None:
        return 'skip', None
    if re.match(r'range\s*\(', spec):
        return 'skip', None
    if spec.startswith('['):
        body = spec[1:spec.rfind(']')]
        if 'random' in body:
            return 'AMBIG', None          # 行內隨機清單 = 官方自身不可重現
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
    vals = _resolve_list(tr_code, spec, notes, tid)   # identifier 清單
    if vals == 'NONDET':
        return 'AMBIG', None
    if not vals:
        return 'unresolved', None
    if len(args) == 1:
        return 'ok', [(v,) for v in vals]
    return ('AMBIG', None) if len(vals) > 1 else ('skip', None)   # 多參數 identifier 清單 = 契約外


def parametrize(tr_code, bp, notes, tid):
    """官方 parametrize / for 迴圈 → (單值組態 defaults, sweep 維度清單 | 'AMBIG')。

    維度 = (參數名清單, 值 tuple 清單);多個 parametrize decorator = pytest 笛卡兒積
    (逐 decorator 一個維度)。只收餵進 build 參數面的 decorator 名(bp);值一律來自
    committed 決定性清單,random 設定(官方逐 run 變)= 'AMBIG' 拒收。餵 build 參數的
    decorator 若解不出整數(資料向量 / 不可解)= 靜默丟參數 → 同樣 'AMBIG'。
    支援:parametrize 單參數 / 多參數 tuple(list literal 或 identifier 清單)、
    for VAR in […]/NAME、for A, B in zip(L1, L2)。
    """
    defaults, dims = {}, []
    for args, spec in deco_specs(tr_code):
        st, dim = deco_dim(tr_code, args, spec, notes, tid)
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
            dims.append(([args[i] for i in keep], sub))
    m = re.search(r'for\s+(\w+)\s+in\s+(\[([^\]]*)\]|\w+)\s*:', tr_code)
    if m:
        var, s, lit = m.group(1), m.group(2), m.group(3)
        if lit is not None:
            vals = _lits(lit)
            vals = [int(v) for v in vals] \
                if vals and all(_int(v) is not None for v in vals) else None
        else:
            vals = _resolve_list(tr_code, s, notes, tid)
            if vals == 'NONDET':
                return defaults, 'AMBIG'
        if vals and len(vals) > 1 and var in bp:
            dims.append(([var], [(v,) for v in vals]))
    mz = re.search(r'for\s+(\w+(?:\s*,\s*\w+)+)\s+in\s+zip\(([^)]*)\)\s*:', tr_code)
    if mz:
        vars_ = [v.strip() for v in mz.group(1).split(',')]
        lists = [l.strip() for l in mz.group(2).split(',')]
        if len(vars_) == len(lists) and all(v in bp for v in vars_):
            cols, ok = [], True
            for ln in lists:
                vals = _resolve_list(tr_code, ln, notes, tid)
                if vals in (None, 'NONDET'):
                    ok = False
                    break
                cols.append(vals)
            if not ok:
                return defaults, 'AMBIG'   # 餵 build 參數的 zip 清單不可解
            if len({len(c) for c in cols}) == 1 and len(cols[0]) > 1:
                dims.append((vars_, [tuple(c[i] for c in cols)
                                     for i in range(len(cols[0]))]))
    return defaults, dims


def runner_params(tr, extra_defaults, dims):
    """test_runner 的 parameter/parameters = {…} → 靜態 int 參數面。

    預設值來源:函式簽名(K: int = v)、os.getenv 預設、parametrize 單值、
    plain 常數指派(int/bool)。任何值不可解為整數 → (None, 理由)(整題拒收;
    靜默丟參數 = TB 與 DUT 參數面錯位)。kv 值 = sweep 變數名 → 該鍵改由
    sweep 逐值注入(var→key 轉位)。多 dict 本體逐候選解析,取鍵數最多者;
    空 dict 本體(`parameter={}`)= 官方無參數 build。
    回 (params | None, 理由, 維度清單[參數名已轉為鍵])。
    """
    tr_code = re.sub(r'(?m)^\s*#.*$', '', tr)   # 整行註解不出現在萃取面
    defaults = dict(re.findall(r'(\w+)\s*:\s*\w+\s*=\s*([\w.]+)', tr_code))
    defaults.update(re.findall(
        r'(\w+)\s*=\s*os\.getenv\(\s*["\']\w+["\']\s*,\s*["\']?([\w.]+)["\']?',
        tr_code))
    for k, v in re.findall(r'^\s*(\w+)\s*=\s*(-?\d+)\s*(?:#.*)?$', tr_code, re.M):
        defaults[k] = v
    for k, v in re.findall(r'^\s*(\w+)\s*=\s*(True|False)\s*(?:#.*)?$', tr_code, re.M):
        defaults[k] = '1' if v == 'True' else '0'
    defaults.update({k: str(v) for k, v in extra_defaults.items()})
    sweep_vars = {a for args, _ in dims for a in args}
    bodies = [b for b in re.findall(r'parameters?\s*=\s*\{([^}]*)\}', tr_code, re.S)
              if b.strip()]
    items = re.findall(r'parameters?\[\s*["\'](\w+)["\']\s*\]\s*=\s*(\w+)', tr_code)
    parsed, reasons, bindings = None, [], {}
    if not bodies and not items:
        return {}, [], dims
    for body in bodies:
        params, bad, saw_kv = {}, False, False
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
                    bad = True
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
        if not bad and saw_kv and (parsed is None or len(params) > len(parsed)):
            parsed = params
    if parsed is None and bodies:
        return None, reasons, None
    parsed = dict(parsed or {})
    for k, v in items:          # parameters["K"] = VAR(迴圈內逐值指派)
        if v in sweep_vars:
            bindings[v] = k
        elif re.fullmatch(r'-?\d+', v):
            parsed[k] = int(v)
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


def transcribe(r, notes):
    """單題靜態轉錄分析。

    回 dict:ok=False → reason(歸類鍵;多因並存取 REASONS 序先者)+ note(全部成因);
    ok=True → top / deps / params / sweep(str | None)/ py_names(進 private/tb 的
    harness 檔)/ need_shim / extra_tests(MODULE 外上游 test 檔)/ plusargs /
    collapsed(S4 坍縮鍵)。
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
    if not tb_names:
        bad('no_tb')
    if any(n.endswith(('synth.py', 'lint.py', 'Dockerfile.synth')) for n in files):
        bad('cid007_synthlint')   # 綜合/lint 題型:另立 verifier 再收
    out = r.get('output') or {}
    if (out.get('response') or '').strip() or any(
            (v or '').strip() for v in (out.get('context') or {}).values()):
        bad('ref_leak')   # reference 非空 = 官方形態變了,拒收(汙染防線)
    if bad_mods:
        bad('module_missing', ','.join(bad_mods))
    py_names = sorted(n for n in files if n.startswith('src/') and n.endswith('.py')
                      and n != 'src/test_runner.py' and n not in extra_tests)
    need_shim, bad_use, import_errs = tb_import_closure(files, py_names)
    if bad_use:
        bad('tb_needs_runner')
    if import_errs:
        bad('module_extra_imported', ','.join(import_errs))
    # 規則 3:參數面(可全萃為整數才收)
    bp = _build_names(tr_code)
    pdef, dims = parametrize(tr_code, bp, notes, tid)
    if dims == 'AMBIG':
        bad('ambig_sweep')   # 不可重現(random)或契約外的多組態面
        dims = []
    params, _reasons, dims = runner_params(tr, pdef, dims)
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
        return {'ok': False, 'reason': order[0], 'gap': gap,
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
    return {'ok': True, 'id': tid, 'top': top, 'deps': deps, 'params': params,
            'sweep': sweep, 'py_names': py_names, 'need_shim': need_shim,
            'extra_tests': extra_tests, 'plusargs': plusargs,
            'collapsed': collapsed, 'gap': gap, 'ctx': ctx,
            'ctx_roots': sorted({m for v in ctx.values() for m in ROOT_RE.findall(v)})}


def build_task(r, t):
    """組 taskpack 檔案表 {相對路徑: 內容}(尚未落盤)+ hidden 清單。"""
    files = r['harness']['files']
    tid, top, deps = t['id'], t['top'], t['deps']
    params, sweep, ctx = t['params'], t['sweep'], t['ctx']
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
    task_yaml = f"""# CVDP 轉錄題(鐵則 3;tools/make_cvdp_taskpack.sh 產生)— 來源 {tid}
# 授權:dataset 非代碼 CC BY 4.0 / TB 代碼 Apache-2.0(見 NOTICE.md);
# reference 官方抽空,評分 = cocotb TB pass/fail(results.xml 機判,seed 固定)。
task: {tid}
bench: cvdp
profile: core
budget:
  seconds: 300
verifiers:
  - name: cocotb2
    tb: private/tb
    top: {top}
    dut: solution/*.sv
    expect: "^PASS tests="{extra_lines}
validity:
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


def selftest_task(out, t):
    """動態自檢(D1 + D2),於 scratch 副本上跑(pack 目錄不落任何副產物)。

    回 (verdict, class, 秒數, 說明):verdict ∈ ok / ok-inherent / reject。
    class:ok → ab.py 的 class;ok-inherent → top-rename | param-introduce;
    reject → tb_import / smoke_compile / smoke_harness_error / smoke_no_result。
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
        # D1:TB 動態 import(cocotb2 variant 環境)
        env = dict(os.environ)
        env['PYTHONPATH'] = VARIANT
        mods = [os.path.basename(p)[:-3] for p in out
                if re.match(r'private/tb/test_[^/]*\.py$', p)]
        _, o = run_group([STAGE_PY, '-c', IMPORT_PROBE,
                          os.path.join(d, 'private', 'tb')] + mods, 60, env)
        miss = [l for l in o.splitlines()
                if l.startswith('IMPORT_FAIL') and 'ModuleNotFoundError' in l]
        if miss:
            return 'reject', 'tb_import', round(time.time() - t0, 2), miss[0][:200]
        # D2:stub 煙囪(= 分數檔 stub-copy agent,短預算)
        res = os.path.join(tmp, 'res')
        run_group([STAGE_PY, AB, 'run', d, '--cmd', STUB, '--agent', 'sl2-smoke',
                   '--results', res], SMOKE_BUDGET + 60)
        wall = round(time.time() - t0, 2)
        runs = sorted(glob.glob(os.path.join(res, '*', t['id'], 'sl2-smoke', '*',
                                             'result.json')))
        if not runs:
            return 'reject', 'smoke_no_result', wall, 'ab.py 未產 result.json'
        with open(runs[-1]) as f:
            cls = json.load(f).get('class')
        logp = os.path.join(os.path.dirname(runs[-1]), 'log-cocotb2.txt')
        log = ''
        if os.path.isfile(logp):
            with open(logp, errors='replace') as f:
                log = f.read()
        if cls in ('validity', 'tb-fail', 'timeout', 'pass'):
            return 'ok', cls, wall, ''
        if cls == 'compile-error':
            keys = set(t['params']) | {kv.split('=')[0] for s in (t['sweep'] or '').split()
                                       for kv in s.split(',')}
            form = inherent_form(log, t['top'], t['ctx_roots'], keys)
            if form:
                return 'ok-inherent', form, wall, ''
        first = next((l.strip()[:200] for l in log.splitlines() if 'error' in l.lower()), '')
        return 'reject', 'smoke_%s' % (cls or 'unknown'), wall, first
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
    runner 私傳 env)。回失敗清單(空 = 全綠)。
    """
    TB_PLAIN = 'import cocotb\n@cocotb.test()\nasync def t(dut):\n    pass\n'
    ENV = ('SIM = icarus\nTOPLEVEL_LANG = verilog\nVERILOG_SOURCES = /code/rtl/top.sv\n'
           'TOPLEVEL = top\nMODULE = test_top\n')
    CTX = {'rtl/top.sv': 'module top(input logic clk); endmodule'}

    def case(name, tr, tb=TB_PLAIN, env=ENV, helpers=None, ctx=CTX, **want):
        files = {'src/.env': env, 'src/test_runner.py': tr, 'src/test_top.py': tb}
        files.update({'src/' + k: v for k, v in (helpers or {}).items()})
        t = transcribe({'id': 'syn_%s' % name, 'harness': {'files': files},
                        'input': {'context': ctx}}, [])
        got = ({'reason': t['reason']} if not t['ok'] else
               {'params': t['params'], 'sweep': t['sweep'], 'shim': t['need_shim'],
                'extra_tests': t['extra_tests'], 'plusargs': t['plusargs']})
        if got != want:
            return '%s: want %r, got %r%s' % (
                name, want, got, '' if t['ok'] else ' [%s]' % t['note'])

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
             'import random\nvals = [random.randint(2, 8)]\n'
             '@pytest.mark.parametrize("N", vals)\ndef test_x(N):\n    runner(N=N)\n'
             + RUN % ('N: int = 4', '{"N": N}'),
             reason='ambig_sweep'),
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
             'import random\n@pytest.mark.parametrize("W", [random.randint(4, 8)])\n'
             'def test_x(W):\n    runner(W=W)\n' + RUN % ('W: int = 4', '{"W": W}'),
             reason='ambig_sweep'),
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
              'tb_shim': 0, 'sweep_env_collapsed': 0, 'nondet_tail': 0})
rows_by_id = {r['id']: r for r in rows}
notes = []            # (題名, 類, 說明)— SL2 新歸類與已記差異的逐題明細
picks = {}
smoke = {'ok': 0, 'ok-inherent': 0, 'reject': 0, 'unverified': 0, 'seconds': 0.0,
         'inherent': {}, 'detail': []}

for r in rows:
    t = transcribe(r, notes)
    if not t['ok']:
        stats[t['reason']] += 1
        for n in t['gap']:
            stats['env_gap_names'][n] = stats['env_gap_names'].get(n, 0) + 1
        if t['reason'] not in OLD_REASONS or len(t['reasons']) > 1:
            notes.append((r['id'], t['reason'], t['note']))
        continue
    if SELFTEST:
        if ONLY is None or ONLY.search(r['id']):
            # 動態自檢於 scratch 副本;失敗 = 拒收(不進 picks)
            out, _hidden = build_task(r, t)
            verdict, cls, secs, note = selftest_task(out, t)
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
    stats['taken'] += 1
chosen_ids = {t['id'] for t in chosen}
stats['nondet_tail'] = len({n[0] for n in notes
                            if n[1] == 'nondet_tail' and n[0] in chosen_ids})
notes = [n for n in notes if n[1] != 'nondet_tail' or n[0] in chosen_ids]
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
