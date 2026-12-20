#!/usr/bin/env python3
"""cvdp_agentic_common — CVDP agentic / heavy 兩分集的轉錄器與 verifier 共用的形態正規化。

兩支程式共用同一套「官方 compose → service 規格」與「容器路徑 → 沙箱路徑」規則,
轉錄器把規格寫進 taskpack(private/run/svc-<n>.json),verifier 照規格執行。

官方 harness 形態(NVIDIA CVDP v1.1.0 agentic / agentic-heavy;docker-compose):
    image        __OSS_SIM_IMAGE__(佔位;開源模擬器 image)
    volumes      ./src → /src(唯讀)
    working_dir  /code/rundir | /rundir | (未設 = image 預設,不可考)
    env_file     ./src/.env(VERILOG_SOURCES / TOPLEVEL / MODULE / SIM …)
    command      pytest [flags] /src/test_runner.py [flags]
                 或 sh -c "echo 'Compiling...' iverilog -g2012 … /src/<tb>.sv; … vvp a.out"
`/code` = agent 工作區(起始檔 + agent 交付);`/src` = 官方 harness(TB / runner)。

本檔只做純資料處理,不觸網、不執行任何內容。
"""
import collections
import json
import os
import re

BENCH = 'cvdp_agentic'
VERIFIER = 'cvdp-agentic'
DATASET = 'https://huggingface.co/datasets/nvidia/cvdp-benchmark-dataset'
SUBSETS = ('agentic_code_generation_no_commercial', 'agentic_heavy_code_generation_no_commercial')
HEAVY_PUBLIC_DIR = 'cvdp_v1.1.0_agentic_heavy_code_generation_public'
IMAGE_PLACEHOLDER = '__OSS_SIM_IMAGE__'
SIM_OK = ('icarus', 'verilator')
# 官方 compose 用到的容器根(白名單;改寫只認這四個前綴,其餘絕對路徑一律不放行)
CONTAINER_ROOTS = ('/code', '/src', '/rundir', '/tmp')
RTL_EXTS = ('.v', '.sv', '.vh', '.svh')
TEXT_EXTS = ('.v', '.sv', '.vh', '.svh', '.md', '.txt', '.py', '.c', '.h', '.cpp', '.dat',
             '.hex', '.json', '.mem', '.csv', '.sdc', '.xdc', '.lst', '.sh', 'mk', '.yaml', '.yml')
# 描述檔名:放 public/ 根;verifier 疊合時排除(不是上游內容)
DESC_NAME = 'TASK.md'
SPEC_DIR = 'private/run'
HARNESS_DIR = 'private/harness'
META_NAME = 'private/cvdp_agentic.meta.json'


def parse_env(text):
    """docker-compose env_file 形態:`KEY = VALUE`;# 開頭為註解;值可帶一對引號。回有序 dict。"""
    env = collections.OrderedDict()
    for line in text.splitlines():
        s = line.strip()
        if not s or s.startswith('#'):
            continue
        if '=' not in line:
            continue
        k, v = line.split('=', 1)
        k, v = k.strip(), v.strip()
        if len(v) >= 2 and v[0] == v[-1] and v[0] in '"\'':
            v = v[1:-1]
        env[k] = v
    return env


_SH_WRAP = re.compile(r'^\s*(?:(/bin/)?sh -c|bash -lc)\s+"(.*)"\s*$', re.S)


def unwrap_command(cmd):
    """`sh -c "…"` / `bash -lc "…"` 包裝 → (內層指令, 包裝名);非包裝 → (原字串, None)。"""
    m = _SH_WRAP.match(cmd)
    if m:
        return m.group(2), ('bash -lc' if cmd.strip().startswith('bash') else 'sh -c')
    return cmd, None


def classify_command(cmd):
    """官方 service 指令 → ('pytest', 內層字串) | ('shell', 內層字串) | (None, 原字串)。

    pytest 形:內層以 pytest 起頭(單純跑官方 runner)。
    shell 形:內層是 `iverilog … ; vvp a.out` 的純 Verilog TB 流(上游 service 名 `xrun` /
    `tb_test`,實際用開源 iverilog)。
    """
    import shlex
    inner, _wrap = unwrap_command(cmd)
    try:
        toks = shlex.split(inner)
    except ValueError:
        return None, cmd
    if toks and os.path.basename(toks[0]) == 'pytest':
        return 'pytest', inner
    if any(os.path.basename(t) == 'iverilog' for t in toks):
        return 'shell', inner
    return None, cmd


def _flag_value(tok):
    """`-o cache_dir=/x/…` 的 shlex 切法是 `-o`、`cache_dir=/x/…`;回 (= 後的值) 或 None。"""
    if '=' in tok:
        return tok.split('=', 1)[1]
    return None


def normalize_services(compose, harness):
    """compose(dict)+ harness 檔 dict → (services, notes, reject)。

    service 欄位(kind / command / argv|script / env_file / working_dir / sim / top / modules /
    env)全是官方原文(容器路徑不動);verifier 於執行期才做容器路徑 → 沙箱路徑的改寫。
    reject = (歸類鍵, 說明):形態不在已知面內 → fail-closed 不轉錄。
    """
    import shlex
    notes = []
    svcs_in = compose.get('services') if isinstance(compose, dict) else None
    if not isinstance(svcs_in, dict) or not svcs_in:
        return [], notes, ('compose_shape', 'docker-compose.yml 無 services')
    out = []
    for name, svc in svcs_in.items():
        if not isinstance(svc, dict):
            return [], notes, ('compose_shape', 'service %s 非 mapping' % name)
        extra = sorted(set(svc) - {'image', 'volumes', 'working_dir', 'env_file', 'command',
                                   'build', 'networks'})
        if extra:
            return [], notes, ('compose_shape', 'service %s 有未支援欄位 %s' % (name, extra))
        image = svc.get('image')
        if image is not None and image.strip() != IMAGE_PLACEHOLDER:
            return [], notes, ('commercial_sim', 'service %s 的 image 非 %s:%s'
                               % (name, IMAGE_PLACEHOLDER, image))
        if svc.get('networks'):
            notes.append('svc %s:官方 compose 另掛 network %s(授權網路殘留;指令為開源 iverilog)'
                         % (name, ','.join(svc['networks'])))
        cmd = svc.get('command')
        if not isinstance(cmd, str) or not cmd.strip():
            return [], notes, ('compose_shape', 'service %s 無 command' % name)
        kind, inner = classify_command(cmd)
        if kind is None:
            return [], notes, ('unknown_command', 'service %s 指令形態未支援:%r' % (name, cmd[:120]))
        _, wrap = unwrap_command(cmd)
        ef = svc.get('env_file')
        env, env_rel = collections.OrderedDict(), None
        if ef is not None:
            if not isinstance(ef, str):
                return [], notes, ('compose_shape', 'service %s env_file 非 single path' % name)
            env_rel = re.sub(r'^\./', '', ef.strip())
            if env_rel not in harness:
                return [], notes, ('env_missing', 'service %s 的 env_file %s 不在 harness'
                                   % (name, env_rel))
            env = parse_env(harness[env_rel])
        for vol in svc.get('volumes') or []:
            v = re.sub(r'\s*#.*$', '', str(vol)).strip()
            parts = v.split(':')
            if not (len(parts) >= 2 and re.fullmatch(r'\.{1,2}/src/?', parts[0])
                    and parts[1].rstrip('/') == '/src'):
                notes.append('svc %s:官方 volume %s 未鏡像(本轉錄 /src = private/harness/src;'
                             ' /code = public + solution)' % (name, v))
        sim = env.get('SIM', 'icarus')   # 官方 runner 的預設:os.getenv("SIM", "icarus")
        if sim not in SIM_OK:
            return [], notes, ('commercial_sim', 'service %s SIM=%s(非開源模擬器)' % (name, sim))
        rec = collections.OrderedDict()
        rec['service'] = name
        rec['kind'] = kind
        rec['command'] = cmd
        rec['shell_wrap'] = wrap
        if kind == 'pytest':
            try:
                rec['argv'] = shlex.split(inner)
            except ValueError as e:
                return [], notes, ('unknown_command', 'service %s 指令無法分詞:%s' % (name, e))
            runners = [t for t in rec['argv'] if re.fullmatch(r'/src/\S+\.py', t)]
            if len(runners) != 1:
                return [], notes, ('unknown_command', 'service %s 的 pytest runner 數 ≠ 1:%r'
                                   % (name, runners))
            rec['runner'] = runners[0][len('/src/'):]          # 相對 /src(= private/harness/src)
            if 'src/' + rec['runner'] not in harness:
                return [], notes, ('runner_missing', 'service %s 的 runner %s 不在 harness'
                                   % (name, rec['runner']))
        else:
            rec['script'] = inner
        rec['env_file'] = env_rel
        rec['working_dir'] = (svc.get('working_dir') or '').strip() or None
        rec['sim'] = sim
        rec['top'] = env.get('TOPLEVEL') or None
        rec['modules'] = [m for m in (env.get('MODULE') or '').split(',') if m.strip()]
        rec['env'] = env
        out.append(rec)
    return out, notes, None


# ---- 容器路徑 → 沙箱路徑(工具邊界;官方檔案位元組不動)-----------------------------
_ROOT_RE = re.compile(r'^(/(?:%s))(?=/|$)' % '|'.join(r[1:] for r in CONTAINER_ROOTS))
# python 字串字面值內的容器根:前一字元不是路徑字元(避免誤吃 https://x/src/ 之類)
_LIT_ROOT_RE = re.compile(r'(?<![\w./:-])((?:%s))(?=[/"\'\s)]|$)'
                          % '|'.join(re.escape(r) for r in CONTAINER_ROOTS))
# 白名單外的絕對路徑(字串字面值內)= 官方 image 的其他容器目錄 → fail-closed
_LIT_OTHER_RE = re.compile(r'(?<![\w./:-])(/(?:app|opt|home|root|data|workspace|tests|usr|var|etc)'
                           r'(?:/[\w./-]+)?)(?=[-"\'\s)]|$)')


def _map_root(root, sb):
    return os.path.join(sb, root[1:])


def rewrite_path(path, sb):
    """單一路徑字串:容器根 → <sb>/<根名>;非白名單根 → 原樣回傳(呼叫端自決是否放行)。"""
    m = _ROOT_RE.match(path)
    if not m:
        return path
    return _map_root(m.group(1), sb) + path[len(m.group(1)):]


def rewrite_env_value(key, value, sb):
    """`.env` 值:以空白切詞,只改寫以容器根起頭的詞(VERILOG_SOURCES / PYTHONPATH /
    VERILOG_INCLUDE_DIRS 形態);其餘詞與非路徑值逐字保留。"""
    if not any(tok.startswith(r) and (len(tok) == len(r) or tok[len(r)] == '/')
               for tok in value.split() for r in CONTAINER_ROOTS):
        return value
    toks = [rewrite_path(t, sb) for t in value.split()]
    return ' '.join(toks)


def rewrite_argv(argv, sb):
    """pytest argv:位置參數與 `key=/容器/路徑` 形的值改寫;旗標原樣。"""
    out = []
    for t in argv:
        v = _flag_value(t)
        if v is not None and _ROOT_RE.match(v):
            out.append(t[:len(t) - len(v)] + rewrite_path(v, sb))
        else:
            out.append(rewrite_path(t, sb))
    return out


def _abs_offsets(text):
    offs, pos = [], 0
    for line in text.splitlines(keepends=True):
        offs.append(pos)
        pos += len(line)
    offs.append(pos)
    return offs


def rewrite_literal_text(text, sb):
    """python harness 檔(沙箱副本)內的**字串字面值**容器根 → 沙箱路徑。

    以 tokenize 取 STRING token(註解 / 識別字內的同形文字不動),以全檔絕對偏移由後至前
    套用(跨行字串也安全)。回 (新文字, 改寫清單 [(行號, 舊根, 新根)], 白名單外的絕對路徑)。
    tokenize 失敗(harness 檔本身語法壞)= 不改寫、回 (原文, [], ['<tokenize-error>…'])。
    """
    import io
    import tokenize
    offs = _abs_offsets(text)
    edits, hits, other = [], [], set()
    # 3.12(PEP 701)f-string 不再是單一 STRING token:字面段落在 FSTRING_MIDDLE
    lit_types = {tokenize.STRING}
    if hasattr(tokenize, 'FSTRING_MIDDLE'):
        lit_types.add(tokenize.FSTRING_MIDDLE)
    try:
        toks = list(tokenize.generate_tokens(io.StringIO(text).readline))
    except (tokenize.TokenError, SyntaxError, IndentationError) as e:
        return text, [], ['<tokenize-error:%s>' % type(e).__name__]
    for tok in toks:
        if tok.type not in lit_types:
            continue
        s = tok.string
        hits_in = []

        def sub(m, _hits=hits_in):
            new = _map_root(m.group(1), sb)
            _hits.append((tok.start[0], m.group(1), new))
            return new
        s2 = _LIT_ROOT_RE.sub(sub, s)
        other.update(_LIT_OTHER_RE.findall(s2))
        if s2 != s:
            a = offs[tok.start[0] - 1] + tok.start[1]
            b = offs[tok.end[0] - 1] + tok.end[1]
            edits.append((a, b, s2))
        hits.extend(hits_in)
    for a, b, s2 in reversed(edits):
        text = text[:a] + s2 + text[b:]
    return text, hits, sorted(other)


_RTL_LIT_RE = re.compile(r'"(/(?:%s)/[^"\n]*)"' % '|'.join(r[1:] for r in CONTAINER_ROOTS))


def rewrite_rtl_text(text, sb):
    """RTL / TB 檔(沙箱副本)內帶容器根的字串字面值 → 沙箱路徑。

    例:include 指令內的 "/code/rtl/defs.vh"、$readmemh("/code/tb/x.hex")。官方容器內 /code 真實存在,
    沙箱內不存在 → 不改寫就一定是 "Include file not found"。回 (新文字, 改寫清單)。"""
    hits = []

    def sub(m):
        new = rewrite_path(m.group(1), sb)
        hits.append((m.group(1), new))
        return '"' + new + '"'
    return _RTL_LIT_RE.sub(sub, text), hits


# harness python 的頂層 import(import X / from X import a, b as c)
IMPORT_RE = re.compile(r'^(?:import\s+([\w.]+)(?:\s+as\s+(\w+))?|from\s+([\w.]+)\s+import\s+([^\n#\\]+))', re.M)
# cocotb 2.0.1 variant 的頂層套件(variant 目錄不在時的靜態後備)
VARIANT_PKGS = ('cocotb', 'cocotb_tools', 'pytest', '_pytest', 'pluggy', 'iniconfig', 'packaging', 'py',
                'pygpi', 'flit_core', 'setuptools_scm')


def scan_imports(py_files):
    """harness python 檔的頂層 import 可解析性。

    py_files = {相對路徑: 文字}。每個 import 的頂層模組必須是:同批 harness 檔、標準庫、
    cocotb 2.0.1 variant 的套件、或 stage site-packages 找得到(find_spec,不執行模組)。
    回 (stubs, missing):stubs = 找不到但「匯入後從未使用」的模組(verifier 放空模組墊片);
    missing = 找不到且有使用 [(檔, 模組)](= 官方 harness 依賴未釋出的套件 → fail-closed)。
    """
    import importlib.util
    import sys as _sys
    local = set()
    for rel in py_files:
        parts = rel.split('/')
        for i, p in enumerate(parts[:-1]):
            local.add(p)
        if rel.endswith('.py'):
            local.add(parts[-1][:-3])
    stubs, missing, seen = set(), [], set()
    for rel in sorted(py_files):
        txt = py_files[rel]
        for m in IMPORT_RE.finditer(txt):
            if m.group(1) is not None:
                top, names = m.group(1).split('.')[0], [m.group(2) or m.group(1).split('.')[0]]
            else:
                top = m.group(3).split('.')[0]
                names = []
                tail = m.group(4)
                if '(' in tail:                         # 括號多行 import:吃到收尾的 ')'
                    j = txt.find(')', m.end())
                    tail = tail + txt[m.end():j if j > 0 else m.end()]
                for item in re.split(r'[,()\n]', tail):
                    item = item.strip().rstrip('\\').strip()
                    if not item or not re.match(r'^[\w.]+(\s+as\s+\w+)?$', item):
                        continue
                    names.append(item.split(' as ')[-1].strip() if ' as ' in item else item.strip())
            key = (rel, top)
            if key in seen or not top or top in local or top in _sys.stdlib_module_names or top in VARIANT_PKGS:
                continue                                   # 相對 import(top 為空)= 同批 harness 檔
            seen.add(key)
            try:
                found = importlib.util.find_spec(top) is not None
            except (ImportError, ValueError, AttributeError):
                found = False
            if found:
                continue
            body = txt[:m.start()] + txt[m.end():]
            used = any(n and re.search(r'(?<![\w.])%s\b' % re.escape(n), body) for n in names)
            if used:
                missing.append((rel, top))
            else:
                stubs.add(top)
    return sorted(stubs), missing


def container_paths_in(text):
    """自由文字(prompt / script)內出現的 `/code/…` 路徑(去掉尾端標點)。"""
    out = []
    for m in re.finditer(r'(?<![\w.:-])/code/((?:[\w.\-@+]+/)*[\w.\-@+]+)', text):
        p = m.group(1).rstrip('.')
        if p and p not in out:
            out.append(p)
    return out


def spec_path(idx):
    return '%s/svc-%d.json' % (SPEC_DIR, idx)


def spec_bytes(spec):
    """service 規格的落盤形態(決定性:固定縮排、sorted keys、尾換行)。"""
    return (json.dumps(spec, indent=1, sort_keys=True, ensure_ascii=False) + '\n').encode('utf-8')


def rel_norm(path):
    """context / patch 鍵的路徑衛生檢查:相對、無 `..`、無空元件、無尾斜線。"""
    if not path or path.startswith('/') or path.endswith('/'):
        return False
    parts = path.split('/')
    return all(p not in ('', '.', '..') for p in parts)
