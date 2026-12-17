#!/usr/bin/env python3
"""adb_transcribe.py — ADB(Analog Design Bench)taskpack 轉錄核心(鐵則 3)。

驅動 = tools/make_adb_taskpack.sh;本模組做純函式轉錄 + 可 import 的單元自檢。

官方 verifier 在容器內跑,腳本寫死容器絕對路徑。本轉錄把官方 verifier image 的內容
(該題 tests/Dockerfile 的 COPY 行 = 唯一真相)鏡像進 taskpack private/,並只改「路徑」:

    容器                                 taskpack / harness
    /tests/test.sh                   ↔  private/gate.sh(路徑 token 改寫)
    /app/analog_arena_tests/*        ↔  private/*(verify.py → checks.py)
    /usr/local/bin/<tool>            ↔  private/bin/<tool>
    /app/circuit.spi                 ↔  solution/circuit.spi      $ADB_SOLUTION
    /logs/verifier                   ↔  scratch out               $ADB_OUT
    /root                            ↔  scratch home              $ADB_HOME
    /opt/sky130/continuous/…lib.spice ↔ stage PDK continuous lib  $ADB_MODEL
    /opt/sky130/pdk/sky130A          ↔  stage PDK root            $ADB_PDK_ROOT
    /opt/analog-arena/check_circuit.py ↔ verifiers/adb/           $ADB_CHECKER

兩種改寫,同一條原則 — 只動「值位置」的路徑,其餘位元組原樣:
  * Python(AST 定位):整個字串常量 = 容器路徑(或其子路徑)、且不在 dict key /
    f-string 字面段的節點 → 換成 env 運算式;bench 原文替換鍵、正則 needle
    (字串「含」容器路徑但不是以它開頭)保留原文並計數。
  * shell(字元掃描、引號感知):路徑 token → "$VAR";在單引號內以 '"$VAR"' 接回
    (官方 test.sh 的 trap '…' 字串)。
改寫後一律殘路徑掃描 fail-closed:還有以容器前綴開頭的字串 → 拒收(residual_path),
不靜默帶著壞路徑出廠(動態面另由產生器雙向自檢把關:官方解必 PASS、starter 必 FAIL)。
"""
import argparse
import ast
import hashlib
import json
import os
import re
import shlex
import stat
import sys

IMAGE = 'ghcr.io/arcadia-1/analog-arena-sky130-tools@sha256:668783dd8cbcd5ebce5264785803ce73a9466e79dbe4c98cdf4566348a33437a'

# ── Python 改寫表(長前綴優先)。kind:'file' = 字串須恰等於根;'dir' = 根或其子路徑 ──
# (容器根, env 變數, kind)
PY_ROOTS = [
    ('/app/analog_arena_tests', None, 'dir'),            # → 本目錄(_HERE)
    ('/app/circuit.spi', 'ADB_SOLUTION', 'file'),
    ('/logs/verifier', 'ADB_OUT', 'dir'),
    ('/opt/sky130/continuous/sky130.lib.spice', 'ADB_MODEL', 'file'),
    ('/opt/sky130/pdk/sky130A', 'ADB_PDK_ROOT', 'dir'),
    ('/opt/analog-arena/check_circuit.py', 'ADB_CHECKER', 'file'),
    ('/opt/ngspice/bin/ngspice', 'ADB_NGSPICE', 'file'),
    ('/usr/local/bin/ngspice', 'ADB_NGSPICE', 'file'),
]
PY_PREFIXES = ('/app/', '/logs/', '/opt/', '/usr/local/bin', '/root')
PY_MARK = '  # 轉錄改動'

# ── shell 改寫表(長前綴優先):test.sh 裡的路徑 token → "$VAR"<其餘路徑> ──
SH_ROOTS = [
    ('/app/analog_arena_tests/verify.py', 'ADB_CHECKS'),
    ('/app/analog_arena_tests', 'ADB_TESTS'),
    ('/app/circuit.spi', 'ADB_SOLUTION'),
    ('/logs/verifier', 'ADB_OUT'),
    ('/opt/analog-arena/check_circuit.py', 'ADB_CHECKER'),
    ('/root', 'ADB_HOME'),
    ('/tmp', 'ADB_TMP'),
]
SH_MARKERS = ('/app/', '/logs/', '/opt/', '/root', '/tmp/', '/usr/local/bin')
SH_PATH_CHARS = set('ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789_./-')


class Residual(Exception):
    """無法安全轉錄(殘路徑 / 未知形態)— fail-closed:該題拒收,不出廠。"""


# 動態自檢不過的題(fail-closed:官方解在真 verifier 管線下、在題目限定的平台上必 PASS)。
# 表內題不產出;tools/make_adb_taskpack.sh --selftest 會把本平台的表內題產到暫存目錄重跑正控 —
# 必須仍 FAIL;若 PASS = 表過期(工具鏈 / 平台換了)→ 必須除名,不可靜默留著。
# 目前為空:2026-12-17 的 needs-fftw(gilbert-cell-mixer:官方 ngspice binary 連 libfftw3,本 suite
# 無 FFTW → `fft` 頻譜行為不同)已因 vendor fftw + ngspice --with-fftw3 回收(正控 7/7,
# 確定性檢查與官方 reference 逐位數相同)。
DYNAMIC_REJECT = {}

# 平台限定的題:官方參考解只在列出的平台過正控 → task.yaml `platforms:`,其他平台 = SKIP
# (不計分;ab.py 平台閘)。--selftest 在非支援平台以 --allow-platform 強制重跑正控,必須仍
# FAIL(PASS = 限定過期 → 把題目從這張表除名);在支援平台走一般雙向自檢(必 PASS / FAIL)。
# 證據 2026-12-17(ngspice-47;ngspice-46 同值 → 與版本無關):官方數字定義在 Linux/glibc;macOS
# 的 libc 亂數流(.option seed 的 MC 樣本)與 libm 收斂路徑不同 → 官方參考解在 macOS 為邊際不過。
PLATFORM_ONLY = {
    'sky130-fd-two-stage-miller-opamp-gain60-pm60-noise50uv-pvt': (
        ('linux',), 'supply_rejection MC worst 38.62dB(min 40;官方 40.38dB);Linux PASS 11/11'),
    'sky130-high-psrr-bandgap-reference-pvt': (
        ('linux',), 'fs/-40C 的 DC 解落到另一態(0.940V;官方 1.145..1.153V);Linux PASS 5/5'),
    'sky130-pll-charge-pump-pvt': (
        ('linux',), 'tt_mm_up_dn_matching 2.449%(limit 2;官方 1.136%);Linux PASS 6/6'),
}


def tabled_for(platform=None):
    """本平台適用的動態拒收題 {名稱: (kind, 證據)}。"""
    plat = platform or sys.platform
    return dict((n, (v[1], v[2])) for n, v in DYNAMIC_REJECT.items() if plat in v[0])


def sha256(data):
    if isinstance(data, str):
        data = data.encode('utf-8')
    return hashlib.sha256(data).hexdigest()


# ── Python:AST 定位改寫 ========================================================
def _match_root(value):
    """回 (root, var, kind, rel) 或 None;rel = 根底下的相對路徑('' 或 '/a/b')。"""
    v = value.rstrip('/')
    for root, var, kind in PY_ROOTS:
        if v == root:
            return root, var, kind, ''
        if kind == 'dir' and v.startswith(root + '/'):
            return root, var, kind, v[len(root):]
    return None


def _py_expr(var, rel, q='"'):
    """容器路徑 → host 運算式;q = 運算式內部要用的引號(f-string 內須與外層引號不同)。
    rel 一進來就去掉頭斜線:os.path.join(base, "/x") 的第二段是絕對路徑會丟掉 base。"""
    rel = rel.lstrip('/')
    if var is None:                                    # /app/analog_arena_tests → 本目錄
        return '_HERE' if not rel else 'os.path.join(_HERE, %s%s%s)' % (q, rel, q)
    if not rel:
        return '_env(%s%s%s)' % (q, var, q)
    return 'os.path.join(_env(%s%s%s), %s%s%s)' % (q, var, q, q, rel, q)


# needle 位置 = 呼叫的第一個引數是「要被搜尋 / 比對的舊字串」的方法與 re 函式
_NEEDLE_ATTRS = ('replace', 'find', 'rfind', 'index', 'rindex', 'count', 'startswith',
                 'endswith', 'split', 'rsplit', 'sub', 'subn', 'match', 'fullmatch', 'search',
                 'findall', 'finditer', 'compile')


# deck 指令形態的 f-string:`.include "<路徑>"` / `.lib "<路徑>" <section>`(路徑被引號包在 deck 文字裡)
_DECK_DIRECTIVE = re.compile(r'\s*\.\w+\s+(["\'])')
# 路徑以外的文字標記(路徑拼接 f-string 的字面段只有分隔符與檔名;出現這些 = 路徑被嵌進別種文字)
_TEXT_MARK = re.compile(r'[^\w./\\-]')


def _const_path(node):
    """<字串常量> 或 Path(<字串常量>) → 容器路徑字串;其他 → None。"""
    if isinstance(node, ast.Call) and isinstance(node.func, ast.Name) and node.func.id == 'Path' \
            and len(node.args) == 1 and not node.keywords:
        node = node.args[0]
    if isinstance(node, ast.Constant) and isinstance(node.value, str) and _match_root(node.value):
        return node.value
    return None


def _module_consts(tree):
    """module 層、全檔只綁定一次的名稱 → 容器路徑字串(直接常量 / Path(常量) / 別名鏈 /
    元組解包)。名稱若在檔內任何地方另被綁定(函式內賦值、for / with、參數)→ 非常數,
    不列入(其使用位置一律不改)。"""
    import collections
    binds = collections.Counter()
    for node in ast.walk(tree):
        if isinstance(node, ast.Name) and isinstance(node.ctx, (ast.Store, ast.Del)):
            binds[node.id] += 1
        elif isinstance(node, ast.arg):
            binds[node.arg] += 1
    consts = {}

    def bind(target, value):
        if isinstance(target, ast.Name) and binds[target.id] == 1:
            p = _const_path(value)
            if p:
                consts[target.id] = p
            elif isinstance(value, ast.Name) and consts.get(value.id):
                consts[target.id] = consts[value.id]          # 別名:M = N
        elif isinstance(target, ast.Tuple) and isinstance(value, ast.Tuple) and \
                len(target.elts) == len(value.elts):
            for t, v in zip(target.elts, value.elts):
                bind(t, v)

    for stmt in tree.body:
        if isinstance(stmt, ast.Assign):
            for t in stmt.targets:
                bind(t, stmt.value)
    return consts


def rewrite_python(src, label='src'):
    """回 (new_src, stats)。stats = {edits, needles, sha_src}。

    角色分析(同一個容器路徑常量在官方 verifier 裡有雙重身分 — 容器內兩者字串相同,
    離開容器必須按「使用位置」分角色):
      * 定義 / 路徑位置(檔案路徑、替換後的新文字、引數)→ host 運算式;
      * needle 位置(.replace 舊值、re.* pattern、dict key、`in` 左側)的名稱使用
        → 換回容器路徑「字面值」(bench 原文裡寫的就是它);字面常量在 needle 位置 → 原文;
      * f-string 字面段(路徑位置)→ '{_env("X")}' 拼接。
    """
    tree = ast.parse(src)
    raw = src.encode('utf-8')
    starts, pos = [], 0
    for l in raw.split(b'\n'):
        starts.append(pos)
        pos += len(l) + 1

    def ab(ln, col):
        return starts[ln - 1] + col

    def parents(tree_):
        p = {}
        for node in ast.walk(tree_):
            for child in ast.iter_child_nodes(node):
                p[id(child)] = node
        return p

    def needle_roots_of(tree_):
        roots = set()
        for node in ast.walk(tree_):
            if isinstance(node, ast.Dict):
                roots.update(id(k) for k in node.keys if k is not None)
            elif isinstance(node, ast.Compare):
                if any(isinstance(op, (ast.In, ast.NotIn)) for op in node.ops):
                    roots.add(id(node.left))
            elif isinstance(node, ast.Call) and node.args:
                f = node.func
                attr = f.attr if isinstance(f, ast.Attribute) else (f.id if isinstance(f, ast.Name) else None)
                if attr in _NEEDLE_ATTRS:
                    roots.add(id(node.args[0]))
        return roots

    def in_root(node, p, roots):
        cur = node
        while cur is not None:
            if id(cur) in roots:
                return True
            cur = p.get(id(cur))
        return False

    def deck_fstrings(tree_, p, roots, consts_):
        """needle 的第三種形態:常量在 f-string 內、f-string 當 needle 傳進 helper
        (`replace_once(text, old, new)` — 語法上不是 .replace / dict key / in)。
        引數位置的 f-string 若是 deck 指引形態(`.include "{路徑}"`)= deck 文字裡的 needle → 整個
        f-string 當 needle(名稱使用 → 容器路徑字面值;字面段原文)。引數位置含容器路徑、字面段
        帶文字標記、卻不是 deck 指引形態 = 形態不明 → fail-closed(bad)。
        純路徑拼接(`open(f"{ROOT}/x.txt")`)不在兩者之內 → 照路徑位置處理。"""
        ids, bad_ = set(), []
        for js in (n for n in ast.walk(tree_) if isinstance(n, ast.JoinedStr)):
            top = js                       # 隱式串接 / 巢狀 f-string:以最外層節點的語境為準
            while isinstance(p.get(id(top)), (ast.BinOp, ast.JoinedStr, ast.FormattedValue)):
                top = p[id(top)]
            if not isinstance(p.get(id(top)), ast.Call) or in_root(top, p, roots):
                continue
            lits = [v.value for v in js.values if isinstance(v, ast.Constant) and isinstance(v.value, str)]
            names = [v.value.id for v in js.values if isinstance(v, ast.FormattedValue)
                     and isinstance(v.value, ast.Name) and v.value.id in consts_]
            # 容器路徑字面值:字面段,或改寫後嵌在 {} 內的名稱替換結果(殘路徑掃描用同一函式)
            has_path = any(isinstance(n, ast.Constant) and isinstance(n.value, str)
                           and any(x in n.value for x in PY_PREFIXES) for v in js.values for n in ast.walk(v))
            if not names and not has_path:
                continue
            if any(_DECK_DIRECTIVE.match(l) for l in lits):
                ids.add(id(js))
            elif any(_TEXT_MARK.search(l) for l in lits):
                bad_.append((js.lineno, 'ambiguous_fstring: %r' % ((lits or names)[0])[:60]))
        return ids, bad_

    parent = parents(tree)
    needle_roots = needle_roots_of(tree)

    def in_needle(node):
        return in_root(node, parent, needle_roots)

    def outer_quote(js):                 # f-string 外層引號(自起點往後找;前綴 f/rf 是字母)
        seg = raw[ab(js.lineno, js.col_offset):ab(js.lineno, js.col_offset) + 4]
        for ch in seg.decode('utf-8', 'replace'):
            if ch in '\'"':
                return ch
        return '"'

    consts = _module_consts(tree)
    deck_js, bad = deck_fstrings(tree, parent, needle_roots, consts)
    spans = []
    n_edits = n_needles = 0
    marked = set()

    def in_deck(node):                     # 名稱使用是否位於「helper 引數位置的 deck 文字 f-string」內
        cur = node
        while cur is not None and not isinstance(cur, ast.JoinedStr):
            cur = parent.get(id(cur))
        return cur is not None and id(cur) in deck_js

    def add(node, text, tag=''):
        if not text.isascii():
            raise Residual('%s: non_ascii_rewrite %s' % (label, tag))
        spans.append((ab(node.lineno, node.col_offset), ab(node.end_lineno, node.end_col_offset),
                      text.encode('utf-8')))
        ln = node.lineno                        # 行尾標記(單行節點;續行尾不加)
        if tag and node.end_lineno == ln and ln not in marked:
            line = raw[starts[ln - 1]:starts[ln - 1] + len(raw.split(b'\n')[ln - 1])]
            if not line.rstrip().endswith(b'\\'):
                end = starts[ln - 1] + len(raw.split(b'\n')[ln - 1])
                spans.append((end, end, PY_MARK.encode('utf-8')))
                marked.add(ln)

    # A. 路徑字面常量(非 f-string 字面段)
    for node in ast.walk(tree):
        if isinstance(parent.get(id(node)), ast.JoinedStr):
            continue
        if not (isinstance(node, ast.Constant) and isinstance(node.value, str)):
            continue
        v = node.value
        if not any(p in v for p in PY_PREFIXES):
            continue
        if not v.startswith(PY_PREFIXES):
            n_needles += 1                         # 「含」路徑的替換鍵 / 正則 needle 文字
            continue
        if in_needle(node):
            n_needles += 1                         # needle 位置的路徑字面值:原文
            continue
        m = _match_root(v)
        if m is None:
            bad.append((node.lineno, 'unknown_path: %r' % v[:80]))
            continue
        add(node, _py_expr(m[1], m[3]), tag='edit')
        n_edits += 1
    # B. needle 位置的名稱使用 → 容器路徑字面值(f-string 內引號須與外層不同)
    for node in ast.walk(tree):
        if isinstance(node, ast.Name) and isinstance(node.ctx, ast.Load) and \
                node.id in consts and (in_needle(node) or in_deck(node)):
            q, cur = '"', parent.get(id(node))
            while cur is not None and not isinstance(cur, ast.JoinedStr):
                cur = parent.get(id(cur))
            if cur is not None:
                q = "'" if outer_quote(cur) == '"' else '"'
            add(node, '%s%s%s' % (q, consts[node.id], q), tag='edit')
            n_edits += 1
    # C. f-string 字面段(路徑位置)→ {_env("X")} 拼接;needle 位置者 / deck 文字 f-string 者原文
    def n_path_lits(js):
        return sum(1 for p in js.values if isinstance(p, ast.Constant)
                   and isinstance(p.value, str) and any(x in p.value for x in PY_PREFIXES))

    for js in (n for n in ast.walk(tree) if isinstance(n, ast.JoinedStr)):
        if in_needle(js) or id(js) in deck_js:
            n_needles += n_path_lits(js)
            continue
        q_in = "'" if outer_quote(js) == '"' else '"'
        for part in js.values:
            if not (isinstance(part, ast.Constant) and isinstance(part.value, str)):
                continue
            v = part.value
            if not v.startswith(PY_PREFIXES):
                continue
            root = next((r for r, _var, _k in PY_ROOTS
                         if v.rstrip('/') == r or (r and v.startswith(r + '/'))), None)
            if root is None or any(c in v[len(root):] for c in '{}\'"\\'):
                bad.append((js.lineno, 'fstring_path: %r' % v[:60]))
                continue
            var = dict((r, x) for r, x, _k in PY_ROOTS)[root]
            tail = v[len(root):]                  # 根之後的字面文字;尾斜線原樣接回
            rep = '_HERE' if var is None else '_env(%s%s%s)' % (q_in, var, q_in)
            if tail.strip('/'):                   # 根底下還有字面相對路徑 → join(去頭斜線)
                rep = 'os.path.join(%s, %s%s%s)' % (rep, q_in, tail.lstrip('/'), q_in)
                tail = '/'
            add(part, '{' + rep + '}' + tail)
            n_edits += 1
    if bad:
        raise Residual('%s: %s' % (label, '; '.join('L%d %s' % b for b in bad[:6])))

    # 表頭 + import os / _HERE / _env:插在 docstring 與 __future__ import 之後
    body_stmts = tree.body
    i = 0
    if body_stmts and isinstance(body_stmts[0], ast.Expr) and \
            isinstance(getattr(body_stmts[0], 'value', None), ast.Constant) and \
            isinstance(body_stmts[0].value.value, str):
        i = 1
    while i < len(body_stmts) and isinstance(body_stmts[i], ast.ImportFrom) and \
            body_stmts[i].module == '__future__':
        i += 1
    insert_at = len(starts)
    if i < len(body_stmts):
        first = body_stmts[i]
        insert_at = min([first.lineno] + [d.lineno for d in getattr(first, 'decorator_list', [])]) - 1
    header = [
        '# ── 轉錄(鐵則 3;tools/make_adb_taskpack.sh;AST 角色分析改寫,其餘原文)─',
        '# 容器絕對路徑 → harness env(/app/circuit.spi→$ADB_SOLUTION、/logs/verifier→$ADB_OUT、',
        '# /app/analog_arena_tests→本目錄、/opt/sky130/continuous/sky130.lib.spice→$ADB_MODEL、',
        '# /opt/sky130/pdk/sky130A→$ADB_PDK_ROOT、ngspice 二進位→$ADB_NGSPICE)。',
        '# 路徑位置改寫 %d 處(行尾「轉錄改動」);needle 位置(替換鍵 / 正則 / dict key)'
        '保留容器路徑原文 %d 處。來源 sha256:%s' % (n_edits, n_needles, sha256(src)[:16]),
    ]
    if n_edits:
        header += ['import os', '_HERE = os.path.dirname(os.path.abspath(__file__))',
                   '_env = os.environ.__getitem__']
    spans.append((starts[insert_at] if insert_at < len(starts) else len(raw),
                  starts[insert_at] if insert_at < len(starts) else len(raw),
                  ''.join(l + '\n' for l in header).encode('utf-8')))

    spans.sort(key=lambda sp: sp[0], reverse=True)     # 由後至前,偏移不互相影響
    out = raw
    for s0, e0, rep in spans:
        out = out[:s0] + rep + out[e0:]
    out_src = out.decode('utf-8')
    try:                                               # 改寫後語法必須仍合法
        new_tree = ast.parse(out_src)
    except SyntaxError as e:
        raise Residual('%s: rewrite_syntax: %s' % (label, e))
    new_parent = parents(new_tree)                    # 殘路徑掃描(fail-closed):路徑位置
    new_roots = needle_roots_of(new_tree)             # 不得還有容器路徑開頭的字串
    new_deck, _ = deck_fstrings(new_tree, new_parent, new_roots, {})

    def still_needle(node):
        return in_root(node, new_parent, new_roots | new_deck)

    for node in ast.walk(new_tree):
        if isinstance(node, ast.Constant) and isinstance(node.value, str) \
                and node.value.startswith(PY_PREFIXES) and not still_needle(node):
            raise Residual('%s: residual_path L%d %r' % (label, node.lineno, node.value[:80]))
    return out_src, {'edits': n_edits, 'needles': n_needles, 'sha_src': sha256(src)}


# ── shell(test.sh → gate.sh):字元掃描、引號感知 ==================================
def _sh_hit(s, i):
    for root, var in SH_ROOTS:
        if s.startswith(root, i):
            j = i + len(root)
            while j < len(s) and s[j] in SH_PATH_CHARS:
                j += 1
            return j, var, root
    return None


def _sh_seg(seg, splice):
    """引號區段內的路徑 token 改寫;splice = 單引號內(以 '"$VAR"' 接回)。"""
    out, i, n = [], 0, 0
    while i < len(seg):
        hit = _sh_hit(seg, i)
        if hit:
            end, var, root = hit
            # 單引號內無展開:'(閉) "$VAR" '(重開)。段首時段以 ' 起頭 = 空字串 '' + 展開,
            # 語法正確;主迴圈會再省去那個「開即閉」的引號
            out.append(("'" if splice else "") + '"$%s"' % var
                       + ("'" if splice else "") + seg[i + len(root):end])
            n += 1
            i = end
            continue
        out.append(seg[i])
        i += 1
    return ''.join(out), n


def rewrite_shell(src, tools=(), label='gate.sh'):
    """tools = Dockerfile COPY 到 /usr/local/bin 的檔名(bare 呼叫 → 絕對路徑)。"""
    out, i, n = [], 0, 0
    while i < len(src):
        c = src[i]
        if c == "'" or c == '"':
            j = i + 1
            while j < len(src) and src[j] != c:
                j += 2 if (c == '"' and src[j] == '\\') else 1
            if j >= len(src):
                raise Residual('%s: unterminated quote at offset %d' % (label, i))
            seg, k = _sh_seg(src[i + 1:j], splice=(c == "'"))
            if c == "'" and seg.startswith("'"):       # 路徑在段首:省去開即閉的 ''
                out.append(seg[1:] + c)
            else:
                out.append(c + seg + c)
            n += k
            i = j + 1
            continue
        if c == '\\':                                  # 跳脫 / 續行:原樣
            out.append(src[i:i + 2])
            i += 2
            continue
        hit = _sh_hit(src, i)
        if hit:
            end, var, root = hit
            out.append('"$%s"%s' % (var, src[i + len(root):end]))
            n += 1
            i = end
            continue
        if c.isalpha() and (i == 0 or src[i - 1] in ' \t\n;&|('):
            bare = _sh_bare(src, i, tools)
            if bare:
                out.append('"$%s"' % bare[1])
                n += 1
                i += len(bare[0])
                continue
        out.append(c)
        i += 1
    out_src = ''.join(out)
    for pref in SH_MARKERS:                           # 殘路徑掃描(fail-closed)
        if pref in out_src:
            ln = next(k + 1 for k, l in enumerate(out_src.splitlines()) if pref in l)
            raise Residual('%s: residual_path %s (L%d)' % (label, pref, ln))
    return out_src, {'edits': n, 'sha_src': sha256(src)}


def _sh_bare(src, i, tools):
    for name, var in tools:
        if src.startswith(name, i):
            j = i + len(name)
            if j >= len(src) or src[j] in ' \t\n':
                return name, var
    return None


# ── Dockerfile COPY → private/ 鏡像 =============================================
def parse_dockerfile_copies(text):
    """回 [(srcs, dest)]。只認單行、無旗標的 COPY(本 dataset 50/50 皆如此)。"""
    out = []
    for raw in text.splitlines():
        s = raw.strip()
        if s.startswith('ADD '):
            raise Residual('Dockerfile: ADD 不支援')
        if not s.startswith('COPY '):
            continue
        toks = shlex.split(s)
        if any(t.startswith('--') for t in toks[1:]) or len(toks) < 3:
            raise Residual('Dockerfile: COPY 形態不支援:%s' % s[:80])
        out.append((toks[1:-1], toks[-1]))
    if not out:
        raise Residual('Dockerfile: 無 COPY')
    return out


def _read(path, mode='r'):
    with open(path, encoding='utf-8', errors='replace') if mode == 'r' else open(path, 'rb') as f:
        return f.read()


def _walk_files(d):
    for dp, _dn, fn in sorted(os.walk(d)):
        for f in sorted(fn):
            p = os.path.join(dp, f)
            yield os.path.relpath(p, d), p


def top_subckt(netlist_path):
    """網表第一個 .subckt 名(僅供 task.yaml top 欄參考;官方介面閘在 gate.sh)。"""
    try:
        m = re.search(r'^\s*\.subckt\s+(\S+)', _read(netlist_path), re.I | re.M)
        return m.group(1) if m else '-'
    except OSError:
        return '-'


def transcribe_task(task_dir, guide_src=None, checker_src=b'', subckts_src=b''):
    """回 {relpath: (bytes, exec_bit)} + report;不落盤(呼叫端決定寫出或對照)。"""
    name = os.path.basename(task_dir.rstrip('/'))
    tdir = os.path.join(task_dir, 'tests')
    files, report = {}, {'task': name, 'py': {}, 'gate': None, 'copied': []}

    copies = parse_dockerfile_copies(_read(os.path.join(tdir, 'Dockerfile')))
    # 先收齊 COPY 到 /usr/local/bin 的 bare 工具(test.sh 的 COPY 排在前面,兩段式)
    tools = [(d.rsplit('/', 1)[-1], 'ADB_TESTS/bin/' + d.rsplit('/', 1)[-1])
             for _s, d in copies if d.startswith('/usr/local/bin/')]
    for srcs, dest in copies:
        if dest == '/tests/test.sh':
            if srcs != ['test.sh']:
                raise Residual('%s: test.sh COPY 形態:%s' % (name, srcs))
            out, st = rewrite_shell(_read(os.path.join(tdir, 'test.sh')), tools=[('check_circuit.py', 'ADB_CHECKER')] + tools)
            files['private/gate.sh'] = (out.encode('utf-8'), True)
            report['gate'] = st
        elif dest.startswith('/usr/local/bin/'):
            if len(srcs) != 1:
                raise Residual('%s: PATH tool COPY 形態:%s' % (name, srcs))
            tool = dest.rsplit('/', 1)[-1]
            src = os.path.join(tdir, srcs[0])
            data = _read(src, 'rb')
            if srcs[0].endswith('.py'):
                out, st = rewrite_python(data.decode('utf-8'), '%s/%s' % (name, srcs[0]))
                report['py'][srcs[0]] = st
                data = out.encode('utf-8')
            files['private/bin/' + tool] = (data, True)
            report['copied'].append('bin/' + tool)
        elif dest.rstrip('/') == '/app/analog_arena_tests':
            for s in srcs:                             # 單檔(verify.py → checks.py)
                data = _read(os.path.join(tdir, s), 'rb')
                rel = 'checks.py' if s == 'verify.py' else s
                if s.endswith('.py'):
                    out, st = rewrite_python(data.decode('utf-8'), '%s/%s' % (name, s))
                    report['py'][s] = st
                    data = out.encode('utf-8')
                files['private/' + rel] = (data, False)
                report['copied'].append(rel)
        elif dest in ('/app/analog_arena_tests/benches', '/app/analog_arena_tests/models'):
            d = dest.rsplit('/', 1)[-1]
            if srcs != [d]:
                raise Residual('%s: 目錄 COPY 形態:%s → %s' % (name, srcs, dest))
            for rel, p in _walk_files(os.path.join(tdir, d)):
                files['private/%s/%s' % (d, rel)] = (_read(p, 'rb'), False)
                report['copied'].append('%s/%s' % (d, rel))
        else:
            raise Residual('%s: 未知 COPY 目的地 %s' % (name, dest))

    # public:官方 instruction + agent 容器的 starter(COPY starter/ /app/)+ base image 指南
    files['public/instruction.md'] = (_read(os.path.join(task_dir, 'instruction.md'), 'rb'), False)
    for rel, p in _walk_files(os.path.join(task_dir, 'environment', 'starter')):
        files['public/starter/' + rel] = (_read(p, 'rb'), False)
    # public/opt-analog-arena/ ≡ 官方 base image 的 /opt/analog-arena/(agent 與 verifier 容器
    # 共用同一 base — 官方環境的 agent 自己就跑得到 checker 與指南 = 公開面)
    files['public/opt-analog-arena/SKY130_NETLIST_GUIDE.md'] = (guide_src, False)
    files['public/opt-analog-arena/check_circuit.py'] = (checker_src, False)
    files['public/opt-analog-arena/sky130_pdk_subcircuits.txt'] = (subckts_src, False)
    files['public/ENVIRONMENT.md'] = (ENVIRONMENT_MD.encode('utf-8'), False)
    files['selftest/good/circuit.spi'] = (_read(os.path.join(task_dir, 'solution', 'circuit.spi'), 'rb'), False)

    # task.yaml + NOTICE
    gate_text = files['private/gate.sh'][0].decode('utf-8')
    req = re.search(r'--require-subcircuit\s+(\S+)', gate_text)
    top = req.group(1) if req else top_subckt(os.path.join(task_dir, 'solution', 'circuit.spi'))
    hidden = sorted(k[len('private/'):] for k in files if k.startswith('private/'))
    ty = ['# ADB 轉錄題(鐵則 3;tools/make_adb_taskpack.sh 產生)— 官方 verifier image 鏡像',
          '# private/ ≡ 容器 /app/analog_arena_tests(+ /tests/test.sh → gate.sh;bin/ = /usr/local/bin)',
          '# 評分 = 官方 reward.json:solved ⇔ tests_passed == tests_total;partial 進 metric 層',
          '# (診斷用,不算 pass — 官方定義)。結構閘 = 官方 check_circuit.py 原文(gate.sh 呼叫)。',
          'task: %s' % name,
          'bench: adb',
          'profile: core']
    if name in PLATFORM_ONLY:     # 平台限定:其他平台 SKIP(ab.py 平台閘);證據見 PLATFORM_ONLY
        ty += ['# 僅在下列平台計分 — 官方參考解在其他平台不過正控(量測隨平台數值而變)',
               'platforms: [%s]' % ', '.join(PLATFORM_ONLY[name][0])]
    ty += ['budget:',
           '  seconds: 900',
           'verifiers:',
           '  - name: ngspice-sky130',
           '    tb: private',
           '    top: %s' % top,
           '    dut: solution/circuit.spi',
           '    expect: "^PASS checks="',
           'validity:',
           '  - glob: solution/circuit.spi',
           'hidden:']
    ty += ['  - private/%s' % h for h in hidden]
    files['task.yaml'] = (('\n'.join(ty) + '\n').encode('utf-8'), False)

    total_edits = sum(s['edits'] for s in report['py'].values()) + report['gate']['edits']
    total_needles = sum(s['needles'] for s in report['py'].values())
    notice = [
        '# NOTICE(attribution)',
        '',
        '- 來源:Analog Design Bench(HF `Arcadia-2026/analog-design-bench` @ `%s`,' % CACHE_SHA,
        ' 題 `%s`;repo github.com/Arcadia-1/analog-design-bench)。' % name,
        '- 授權:**benchmark 內容 = CC-BY-NC-4.0**(題目文字、testbench、參考電路);',
        '  **軟體 = Apache-2.0**(verify.py、utils.py、check_circuit.py)。上游明示:',
        '  商業使用 benchmark 內容需另行取得書面許可 — 本 family 不適合進商用部署面。',
        '- 轉錄(鐵則 3):`tools/make_adb_taskpack.sh` + `tools/agentbench/adb_transcribe.py`',
        '  決定性產生;private/ = 官方 verifier image 內容(tests/Dockerfile COPY 行為準),',
        '  只改寫容器路徑 — Python %d 處(AST 定位,行尾「轉錄改動」)、gate.sh %d 處;'
        % (sum(s['edits'] for s in report['py'].values()), report['gate']['edits']),
        '  bench 原文替換鍵/正則 needle %d 處保留原文。逐檔改寫數:' % total_needles,
    ]
    notice += ['    `%s`:改寫 %d / needle %d / 來源 sha256 `%s…`' % (f, s['edits'], s['needles'], s['sha_src'][:16])
               for f, s in sorted(report['py'].items())]
    notice += [
        '- 官方結構閘 `check_circuit.py`(+ `sky130_pdk_subcircuits.txt`)= base image',
        '  `%s`' % IMAGE,
        '  的 `/opt/analog-arena/` 原文,置於 `tools/agentbench/verifiers/adb/`(Apache-2.0,未改);',
        '  `public/opt-analog-arena/`(指南 + checker + subckt 白名單)同出自該 image ≡ 官方 agent 容器可見面。',
        '- 評分口徑 = 官方:solved ⇔ `tests_passed == tests_total`(reward.json);`partial` 僅診斷。',
        '  官方 `solution/` 為公開交付物 → 取為 `selftest/good/circuit.spi`(產生器正控);',
        '  `results/reference.json`(官方量測值)不入 repo。',
        '- 已記差異:PDK 模型 = 本 suite sky130A `libs.tech/combined/continuous`(與官方',
        '  /opt/sky130/continuous 同族連續模型);ngspice = 本 suite 版(官方 pin 在容器內)。',
    ]
    files['NOTICE.md'] = (('\n'.join(notice) + '\n').encode('utf-8'), False)
    report['top'] = top
    report['edits'] = total_edits
    report['needles'] = total_needles
    return files, report


def selfcheck():
    """S0:轉錄器單元自檢(恆開)— 不過 = 轉錄器自身壞 → 中止(產出不可信)。
    每條都是實際踩過或設計上必須擋住的形態;新增形態先在這裡立斷言。"""
    cases = []
    # P1 路徑位置 → host 運算式;needle 位置(dict key / .replace 舊值 / 正則 / in)→ 原文
    out, st = rewrite_python(
        '"""doc"""\nfrom __future__ import annotations\nimport tempfile\n'
        'D = "/app/circuit.spi"\nM = "/opt/sky130/continuous/sky130.lib.spice"\n'
        'O = Path("/logs/verifier/reports/x.json")\n'
        "R = {'.lib \"/opt/sky130/continuous/sky130.lib.spice tt': '.lib x'}\n"
        "N = text.replace('.include \"/app/circuit.spi\"', D)\n"
        "RX = r'(?m)^\\.lib\\s+\"/opt/sky130/continuous/sky130\\.lib\\.spice\"\\s+\\S+\\s*$'\n"
        "if '/app/circuit.spi' in text:\n    pass\n"
        '{"/app/circuit.spi": 1}\n')
    cases.append(('py:value', 'D = _env("ADB_SOLUTION")  # 轉錄改動' in out))
    cases.append(('py:header after __future__', out.index('import os') > out.index('from __future__')))
    cases.append(('py:join', "os.path.join(_env(\"ADB_OUT\"), \"reports/x.json\")" in out))
    cases.append(('py:needle dict key kept', "'.lib \"/opt/sky130/continuous/sky130.lib.spice tt'" in out))
    cases.append(('py:needle replace kept', "'.include \"/app/circuit.spi\"'" in out))
    cases.append(('py:needle regex kept', r'continuous/sky130\.lib' in out))
    cases.append(('py:needle in-compare kept', "if '/app/circuit.spi' in text:" in out))
    cases.append(('py:needle dict-key-path kept', '{"/app/circuit.spi": 1}' in out))
    out, st = rewrite_python("B = \"/app/analog_arena_tests/benches\"\n")
    cases.append(('py:join keeps base', 'B = os.path.join(_HERE, "benches")' in out))
    cases.append(('py:counts', st['edits'] == 1))
    # P2 跨行隱式字串串接(LNA:逐行切片會切壞)
    out, st = rewrite_python('X = (\n    "/opt/sky130/pdk/sky130A/libs.tech/x"\n    "y.spice"\n)\n')
    cases.append(('py:multiline concat',
                  "os.path.join(_env(\"ADB_PDK_ROOT\"), \"libs.tech/xy.spice\")" in out))
    # P3 同行前方有非 ASCII(byte 偏移 ≠ 字元偏移)
    out, st = rewrite_python('# 註解\ns = "寬" + "/app/circuit.spi"\n')
    cases.append(('py:utf8 byte offset', 's = "寬" + _env("ADB_SOLUTION")' in out))
    # P4 f-string 字面段(路徑位置)→ {_env("X")} 拼接;內部引號與外層不同
    out, st = rewrite_python('p = f"/logs/verifier/{n}.json"\nq = f\'/logs/verifier/{n}.json\'\n')
    cases.append(('py:fstring splice', "p = f\"{_env('ADB_OUT')}/{n}.json\"" in out
                  and "q = f'{_env(\"ADB_OUT\")}/{n}.json'" in out))
    # P5 家族 1(DEFAULT_* 同名兼 needle 與路徑):定義 → host;dict key 內 → 容器路徑字面值
    out, st = rewrite_python(
        'DEFAULT_MODEL = "/opt/sky130/continuous/sky130.lib.spice"\nMODEL = DEFAULT_MODEL\n'
        "R = {f'.lib \"{DEFAULT_MODEL}\" tt': f'.lib \"{MODEL}\" {c}'}\n"
        'def f(model=MODEL):\n    return str(model)\n')
    cases.append(('py:fam1 def → host', 'DEFAULT_MODEL = _env("ADB_MODEL")  # 轉錄改動' in out))
    cases.append(('py:fam1 key literal', "f'.lib \"{'/opt/sky130/continuous/sky130.lib.spice'}\" tt'" not in out
                  and 'f\'.lib "{"/opt/sky130/continuous/sky130.lib.spice"}" tt\'' in out))
    cases.append(('py:fam1 value kept', "f'.lib \"{MODEL}\" {c}'" in out))
    # P6 家族 2(CANONICal_* = needle;argparse 預設 = 路徑):別名 / .replace 舊值 / re.escape
    out, st = rewrite_python(
        'import re\nCANONICAL_DESIGN = "/app/circuit.spi"\nCANONICAL_MODEL = "/opt/sky130/continuous/sky130.lib.spice"\n'
        'text = text.replace(f\'.include "{CANONICAL_DESIGN}"\', f\'{d}\', 1)\n'
        'text = re.sub(rf\'(?m)^\\.lib\\s+"{re.escape(CANONICAL_MODEL)}"\\s+\\S+\\s*$\', f\'{m}\', s, count=1)\n'
        "text = text.replace(CANONICAL_DESIGN, str(d), 1)\n"
        "args = ['--design', '/app/circuit.spi']\n"
        'p = parser.add_argument("--design", type=Path, default=Path(CANONICAL_DESIGN))\n')
    cases.append(('py:fam2 defs → host', 'CANONICAL_DESIGN = _env("ADB_SOLUTION")  # 轉錄改動' in out
                  and 'CANONICAL_MODEL = _env("ADB_MODEL")  # 轉錄改動' in out))
    cases.append(('py:fam2 fstring needle literal',
                  'text.replace(f\'.include "{"/app/circuit.spi"}"\'' in out))
    cases.append(('py:fam2 re.escape needle literal', 're.escape("/opt/sky130/continuous/sky130.lib.spice")' in out))
    cases.append(('py:fam2 bare needle literal', 'text.replace("/app/circuit.spi", str(d), 1)' in out))
    cases.append(('py:fam2 arg literal → host', "args = ['--design', _env(\"ADB_SOLUTION\")]" in out))
    cases.append(('py:fam2 path-slot use via host def', 'default=Path(CANONICAL_DESIGN)' in out))
    # P9 needle 第三種形態:常量在 f-string 內、f-string 當 needle 傳進 helper
    #    (replace_once(text, old, new) — 語法上不是 .replace / dict key / in;LDO 題 161/161 run 瞬間全敗)
    #    deck 指引形態 → 名稱使用 = 容器路徑字面值;helper 的 new 引數(區域變數)不動;
    #    純路徑拼接 f-string 在引數位置照路徑位置;帶文字標記的非 deck 形態 → fail-closed
    out, st = rewrite_python(
        'CANONICAL_DESIGN = "/app/circuit.spi"\nROOT = "/opt/sky130/pdk/sky130A"\n\n'
        'def replace_once(text, old, new):\n    return text.replace(old, new, 1)\n\n'
        'def instantiate(source, design):\n'
        '    source = replace_once(source, f\'.include "{CANONICAL_DESIGN}"\', f\'.include "{design}"\')\n'
        '    source = replace_once(source, f\'.lib "/opt/sky130/continuous/sky130.lib.spice" tt\', x)\n'
        '    open(f"{ROOT}/libs.tech/x.spice").read()\n')
    cases.append(('py:helper-arg deck needle literal',
                  'replace_once(source, f\'.include "{"/app/circuit.spi"}"\', f\'.include "{design}"\')' in out))
    cases.append(('py:helper-arg deck literal kept',
                  'f\'.lib "/opt/sky130/continuous/sky130.lib.spice" tt\'' in out))
    cases.append(('py:path f-string in call arg stays host', 'open(f"{ROOT}/libs.tech/x.spice")' in out))
    try:
        rewrite_python('CANONICAL_DESIGN = "/app/circuit.spi"\n'
                       'subprocess.run(f"--design {CANONICAL_DESIGN} --x")\n')
        cases.append(('py:reject ambiguous helper-arg fstring', False))
    except Residual:
        cases.append(('py:reject ambiguous helper-arg fstring', True))
    # P7 名稱在函式內被重新綁定 / 是參數 → 非常數,needle 位置不改(區域變數不是容器路徑)
    out, st = rewrite_python('K = "/app/circuit.spi"\n\ndef g(K):\n    return t.replace(K, "x")\n')
    cases.append(('py:non-const name untouched', 't.replace(K, "x")' in out and 'K = _env("ADB_SOLUTION")' in out))
    # P8 fail-closed:改寫表以外的容器路徑
    try:
        rewrite_python('P = "/opt/sky130/other.lib.spice"\n')
        cases.append(('py:reject unknown', False))
    except Residual:
        cases.append(('py:reject unknown', True))
    # S1 test.sh:trap 單引號內拼接;雙引號內;bare 工具;/root、/tmp 根斜線保留
    sh = ('#!/usr/bin/env sh\nprintf \'%s\\n\' \'set num_threads=1\' > /root/.spiceinit\n'
          'trap \'if [ ! -f /logs/verifier/reward.json ]; then mkdir -p /logs/verifier; '
          'printf "%s\\n" "{\\"reward\\":0}" > /logs/verifier/reward.json; fi\' EXIT\n'
          'test -s /app/circuit.spi || exit 0\n'
          'check_area.py /app/circuit.spi /tmp/circuit_checked.spi || exit 0\n'
          'check_circuit.py /app/circuit.spi --allow-ideal R C || exit 0\n'
          'python3 /app/analog_arena_tests/verify.py\n')
    out, st = rewrite_shell(sh, tools=[('check_circuit.py', 'ADB_CHECKER'), ('check_area.py', 'ADB_TESTS/bin/check_area.py')])
    cases.append(('sh:home slash', '> "$ADB_HOME"/.spiceinit' in out))
    cases.append(('sh:trap splice', 'trap \'if [ ! -f \'"$ADB_OUT"\'/reward.json ]; then mkdir -p \'"$ADB_OUT"\'; ' in out))
    cases.append(('sh:dq untouched', 'printf "%s\\n" "{\\"reward\\":0}"' in out))
    cases.append(('sh:bare tools', '"$ADB_TESTS/bin/check_area.py" "$ADB_SOLUTION" "$ADB_TMP"/circuit_checked.spi' in out
                  and '"$ADB_CHECKER" "$ADB_SOLUTION" --allow-ideal R C' in out))
    cases.append(('sh:checks', 'python3 "$ADB_CHECKS"' in out))
    cases.append(('sh:count', st['edits'] == 11))   # root 1 + trap 3 + test 1 + area 3 + checker 2 + verify 1
    try:
        rewrite_shell('x=/app/other/file\n')
        cases.append(('sh:reject residual', False))
    except Residual:
        cases.append(('sh:reject residual', True))
    # S2 改寫後的 gate.sh 必須 sh/bash 都能解析
    import subprocess, tempfile
    with tempfile.NamedTemporaryFile('w', suffix='.sh', delete=False) as f:
        f.write(out)
        fn = f.name
    rcs = [subprocess.run([sh, '-n', fn], capture_output=True).returncode for sh in ('sh', 'bash')]
    os.unlink(fn)
    cases.append(('sh:syntax sh+bash', rcs == [0, 0]))
    bad = [k for k, ok in cases if not ok]
    for k, ok in cases:
        print('  %s %s' % ('ok  ' if ok else 'FAIL', k))
    if bad:
        raise Residual('selfcheck: %s' % ', '.join(bad))
    print('selfcheck: %d 斷言全過' % len(cases))
    return 0


CACHE_SHA = 'unset'

# agent 可見的環境對照表(官方容器路徑 ↔ 本 pack;官方 instruction.md 寫的是容器路徑)
ENVIRONMENT_MD = """# 環境對照(本 taskpack ↔ 官方容器)

官方 `instruction.md` 與 starter 檔案寫的是容器內的絕對路徑;在本 harness 的對應如下
(工作目錄 = 你收到這份 `public/` 的目錄):

| 官方容器路徑 | 本 harness |
|---|---|
| `/app/circuit.spi`(起始網表)| `starter/circuit.spi` |
| `/app/testbench/…`(公開開發用 testbench)| `starter/testbench/…` |
| `/app/…` 其餘 starter 檔 | `starter/…` |
| `/opt/analog-arena/SKY130_NETLIST_GUIDE.md` | `opt-analog-arena/SKY130_NETLIST_GUIDE.md` |
| `/opt/analog-arena/check_circuit.py`(+ `sky130_pdk_subcircuits.txt`)| `opt-analog-arena/…`(可自行執行:`python3 opt-analog-arena/check_circuit.py <網表> [--allow-ideal R C …]`)|
| 交付物 `/app/circuit.spi` | **`solution/circuit.spi`**(相對於工作目錄)|
| `/opt/sky130/pdk/sky130A/…`(SKY130 PDK)| 套件的 sky130A PDK(ngspice 模型;路徑見執行環境)|

模擬器 = `ngspice`(PATH 上)。交付時只需要 `solution/circuit.spi`;評分在隔離的
verifier 進行,你不會看到隱藏的評分 testbench。
"""


def main(argv=None):
    global CACHE_SHA
    ap = argparse.ArgumentParser(description=__doc__.split('\n')[0])
    ap.add_argument('--cache', help='vendor/src/adb-fixture(tasks/ 的上層)')
    ap.add_argument('--out', help='tools/agentbench/taskpack/adb')
    ap.add_argument('--guide', help='verifiers/adb/SKY130_NETLIST_GUIDE.md')
    ap.add_argument('--check', action='store_true', help='只對照不寫(既有 pack 須 byte-identical)')
    ap.add_argument('--only', nargs='*', default=[], help='只處理這些題(除錯用)')
    ap.add_argument('--report', help='JSON 報告輸出路徑')
    ap.add_argument('--selfcheck', action='store_true', help='只跑轉錄器單元自檢')
    ap.add_argument('--emit-rejected', action='store_true',
                    help='連 DYNAMIC_REJECT 表內題也產出(只供 --selftest 的表新鮮度檢查)')
    ap.add_argument('--list-rejected', action='store_true', help='只印本平台表內題名(一行一題)')
    a = ap.parse_args(argv)
    if a.selfcheck:
        return selfcheck()
    selfcheck()                                       # S0 恆開:轉錄器自身壞 → 中止
    if a.list_rejected:
        for n in sorted(tabled_for()):
            print(n)
        return 0

    pin = os.path.join(a.cache, 'PIN.txt')                 # 來源 pin:URL + commit(快取無 .git)
    if os.path.isfile(pin):
        CACHE_SHA = (_read(pin).splitlines() or ['cache'])[0].strip()[:12]
    missing = [k for k in ('cache', 'out', 'guide') if not getattr(a, k)]
    if missing:
        ap.error('缺少 %s' % ', '.join('--' + k for k in missing))
    guide_src = _read(a.guide, 'rb')
    adbv = os.path.dirname(a.guide)
    checker_src, subckts_src = _read(os.path.join(adbv, 'check_circuit.py'), 'rb'), \
        _read(os.path.join(adbv, 'sky130_pdk_subcircuits.txt'), 'rb')
    tasks_dir = os.path.join(a.cache, 'tasks')
    names = sorted(d for d in os.listdir(tasks_dir) if os.path.isdir(os.path.join(tasks_dir, d)))
    if a.only:
        names = [n for n in names if n in set(a.only)]
    tabled = {} if a.emit_rejected else tabled_for()
    reports, rejects, expected, mism = [], [], [], []
    for n in names:
        if n in tabled:
            expected.append('%s: %s — %s' % (n, tabled[n][0], tabled[n][1]))
            continue
        try:
            files, rep = transcribe_task(os.path.join(tasks_dir, n), guide_src, checker_src, subckts_src)
        except Residual as e:
            rejects.append(str(e))
            continue
        base = os.path.join(a.out, n)
        if a.check:
            for rel, (data, x) in sorted(files.items()):
                p = os.path.join(base, rel)
                if not os.path.isfile(p) or _read(p, 'rb') != data:
                    mism.append('%s/%s' % (n, rel))
                elif bool(os.stat(p).st_mode & stat.S_IXUSR) != x:
                    mism.append('%s/%s (exec bit)' % (n, rel))
        else:
            for rel, (data, x) in sorted(files.items()):
                p = os.path.join(base, rel)
                os.makedirs(os.path.dirname(p), exist_ok=True)
                with open(p, 'wb') as f:
                    f.write(data)
                os.chmod(p, 0o755 if x else 0o644)
        reports.append(rep)
    # 過期 pack(上游移除 / 轉入拒收表 / 轉錄拒收):全量模式清掉、--check 報 mismatch;
    # --only / --emit-rejected 不碰其他題。只對「上層目錄名 = adb」的輸出樹動手 —
    # --out 指錯位置時不誤刪。
    if os.path.basename(os.path.abspath(a.out)) == 'adb' and os.path.isdir(a.out) and not a.only \
            and not a.emit_rejected:
        for d in sorted(os.listdir(a.out)):
            p = os.path.join(a.out, d)
            if os.path.isdir(p) and d not in set(n['task'] for n in reports):
                if a.check:
                    mism.append('%s (stale pack)' % d)
                else:
                    import shutil
                    shutil.rmtree(p)
                    print('  REMOVE stale pack %s' % d)
    summary = {'ok': len(reports), 'expected_reject': len(expected), 'reject': len(rejects),
               'mismatch': len(mism)}
    print('transcribe: %d ok / %d expected-reject / %d reject%s' % (
        summary['ok'], summary['expected_reject'], summary['reject'],
        (' / %d mismatch' % len(mism)) if a.check else ''))
    for r in rejects:
        print('  REJECT %s' % r)
    for r in expected:
        print('  EXPECTED-REJECT %s' % r)
    limited = ['%s: %s — %s' % (n, ','.join(PLATFORM_ONLY[n][0]), PLATFORM_ONLY[n][1])
               for n in sorted(PLATFORM_ONLY)]
    for r in limited:
        print('  PLATFORM-LIMITED %s' % r)
    for m in mism[:20]:
        print('  MISMATCH %s' % m)
    if a.report:
        with open(a.report, 'w') as f:
            json.dump({'summary': summary, 'tasks': reports, 'rejects': rejects,
                       'expected_reject': expected, 'platform_limited': limited,
                       'mismatch': mism}, f,
                      indent=1, ensure_ascii=False)
    return 1 if (rejects or mism) else 0


if __name__ == '__main__':
    sys.exit(main())
