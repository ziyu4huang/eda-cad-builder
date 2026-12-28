#!/usr/bin/env python3
"""cvdp_agentic_transcribe — CVDP v1.1.0 agentic / agentic-heavy 兩分集 → taskpack(決定性轉錄)。

驅動 = tools/make_cvdp_agentic_taskpack.sh;本檔只讀來源快取、只寫 pack 目錄與 _builds/,不觸網。
同快取重跑必 byte-identical(--check = 記憶體重算後逐檔對照,含「多出來的檔」)。

來源快取(vendor/src/cvdp-fixture/;pin = tools/agentbench/cvdp_agentic_pins.json):
    cvdp_v1.1.0_agentic_code_generation_no_commercial.jsonl            92 題
    cvdp_v1.1.0_agentic_heavy_code_generation_no_commercial.jsonl      75 題
    (external submodule)cvdp_v1.1.0_agentic_heavy_code_generation_public/<repo>.bundle
      heavy 的 context(git bundle)
heavy 的 bundle 在 external submodule vendor/external/bench-cvdp-heavy/(--heavy 可改路徑);
只收 bytes <= pins.rule.bundle_max_bytes 者;展開到 _builds/cvdp-agentic-heavy/
(gitignored;不放進 vendor)。展開 = `git clone --bare --no-checkout`(不 checkout、不跑 hook /
filter),只以 cat-file 讀 blob。

pack 佈局(tools/agentbench/taskpack/cvdp_agentic/<題>/):
    task.yaml                      每個官方 compose service 一條 cvdp-agentic verifier 條目
    NOTICE.md                      授權、來源 pin、已記差異、無正控聲明
    public/                        起始檔(agentic = context 原樣;heavy = harness 編譯閉包 + 題目
                                   修改檔 + prompt 點名路徑 + 授權檔)+ TASK.md(交付契約 + 題目原文)
    private/harness/               官方 harness 原樣(docker-compose.yml、src/…)
    private/run/svc-<n>.json       service 規格(官方指令 / env 原文;verifier 照此執行)
    private/system_message.txt     上游 agent 檔案操作 API 說明(留痕,不給 agent)
    private/cvdp_agentic.meta.json 轉錄簿記(heavy 選檔清單、未解析 include、略過項)

靜態拒收(不產出;列在 pack 的 REJECTS.md):
    bundle_size    heavy 的 bundle 超過上限
    ctx_shape / ctx_path / harness_shape / harness_path / compose_shape / unknown_command /
    commercial_sim / env_missing / runner_missing / dockerfile / src_gap / nonregular / oversize /
    ref_leak / patch_path
動態拒收表 DYNAMIC_REJECT:初步驗證中確認「官方 harness 在本工具鏈跑不動」的題(原因 + 證據),
    整題不產出 — 留在 pack 會汙染 harness-error 桶。
"""
import argparse
import collections
import glob
import hashlib
import importlib.util
import json
import os
import posixpath
import re
import shutil
import subprocess
import sys

HERE = os.path.dirname(os.path.realpath(__file__))
REPO = os.path.dirname(os.path.dirname(HERE))


def _load(name, path):
    sys.dont_write_bytecode = True      # importlib 載入共用模組會在 tools/agentbench/__pycache__ 落 pyc(可重建檔不入 git)
    spec = importlib.util.spec_from_file_location(name, path)
    mod = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(mod)
    return mod


C = _load('cvdp_agentic_common', os.path.join(HERE, 'cvdp_agentic_common.py'))

MAX_PUBLIC_BYTES = 5 * 1000 * 1000      # 單題 public/ 上限(超過 = oversize 拒收)
MAX_FILE_BYTES = 1 * 1000 * 1000        # 非必要檔(授權 / prompt 點名目錄內的檔)單檔上限
MAX_DIR_FILES = 60                      # prompt 點名「目錄」時最多帶的檔數
BUDGET_DEFAULT = {'agentic': 300, 'heavy': 600}
GIT_ENV = dict(os.environ, GIT_CONFIG_GLOBAL='/dev/null', GIT_CONFIG_NOSYSTEM='1',
               GIT_TERMINAL_PROMPT='0', GIT_OPTIONAL_LOCKS='0')
GIT_OPTS = ['--no-pager', '-c', 'core.hooksPath=/dev/null']

# 動態拒收表:題號 → (歸類鍵, 原因, 證據)。表內題不產出。
DYNAMIC_REJECT = {}
# shell 形 service 編譯清單內、/code 下的 TB 檔(官方便以此為該 service 的測試檔;agent 看得到也改得到)
SHELL_TB_RE = re.compile(r'(^|/)(tb_|tb\.|[\w.-]+_tb\.(sv|v)$|test_[\w.-]*\.(sv|v)$)', re.I)

INC_RE = re.compile(r'`include\s+(?:"([^"\n]+)"|<([^>\n]+)>)')


def sha256_file(path):
    h = hashlib.sha256()
    with open(path, 'rb') as f:
        for c in iter(lambda: f.read(1 << 20), b''):
            h.update(c)
    return h.hexdigest()


# ---- git(只讀)-----------------------------------------------------------------
def git(args, inp=None, env=None):
    pr = subprocess.run(['git'] + GIT_OPTS + args, input=inp, capture_output=True, env=env or GIT_ENV)
    if pr.returncode != 0:
        raise RuntimeError('git %s: rc=%d %s' % (args[0], pr.returncode,
                                                 pr.stderr.decode('utf-8', 'replace')[-200:]))
    return pr.stdout


def resolve_bundle(heavy, repo, work):
    """heavy 目錄下的 <repo>.bundle;單檔不存在且切成 .part-NN(GitHub 單檔 100 MB 上限)時,
    按序串接到 <work>/bundles/ 後回傳該路徑(呼叫端照驗 sha256)。都沒有 = None。"""
    one = os.path.join(heavy, repo + '.bundle')
    if os.path.isfile(one):
        return one
    parts = sorted(glob.glob(one + '.part-*'))
    if not parts:
        return None
    d = os.path.join(work, 'bundles')
    os.makedirs(d, exist_ok=True)
    out = os.path.join(d, repo + '.bundle')
    tmp = out + '.tmp.%d' % os.getpid()
    with open(tmp, 'wb') as w:
        for q in parts:
            with open(q, 'rb') as f:
                shutil.copyfileobj(f, w)
    os.replace(tmp, out)
    return out


def ensure_clone(bundle, repo, work):
    """bundle → <work>/<repo>.git(bare、無 checkout;已存在即重用)。回 git-dir。"""
    d = os.path.join(work, repo + '.git')
    if os.path.isdir(d):
        return d
    os.makedirs(work, exist_ok=True)
    tmp = os.path.join(work, '.tmp-' + repo + '.%d' % os.getpid())
    shutil.rmtree(tmp, ignore_errors=True)
    git(['clone', '--bare', '--no-checkout', '--quiet', bundle, tmp])
    if os.path.isdir(d):
        shutil.rmtree(tmp, ignore_errors=True)
    else:
        os.rename(tmp, d)
    return d


def ls_tree(gitdir, commit):
    """commit 樹 → ({path: (mode, oid, size)} 一般 blob, {path: (mode, type, oid)} symlink / gitlink)。"""
    out = git(['--git-dir=' + gitdir, 'ls-tree', '-r', '-z', '--long', commit])
    tree, other = {}, {}
    for ent in out.split(b'\x00'):
        if not ent:
            continue
        meta, path = ent.split(b'\t', 1)
        mode, typ, oid, size = meta.decode().split()
        p = path.decode('utf-8', 'surrogateescape')
        if typ == 'blob' and mode in ('100644', '100755'):
            tree[p] = (mode, oid, int(size))
        else:
            other[p] = (mode, typ, oid)
    return tree, other


def read_blobs(gitdir, oids):
    """oids → {oid: bytes}(cat-file --batch)。"""
    out = git(['--git-dir=' + gitdir, 'cat-file', '--batch'], inp=('\n'.join(oids) + '\n').encode())
    res, pos = {}, 0
    while pos < len(out):
        nl = out.index(b'\n', pos)
        oid, _typ, size = out[pos:nl].decode().split()
        size = int(size)
        res[oid] = out[nl + 1:nl + 1 + size]
        pos = nl + 1 + size + 1
    return res


class Repo(object):
    """一個 heavy context commit 的唯讀視圖(樹 + blob 快取)。"""

    def __init__(self, gitdir, commit):
        self.gitdir, self.commit = gitdir, commit
        self.tree, self.other = ls_tree(gitdir, commit)
        self._blobs = {}
        # 上游 sanitize 佈局:repo 在 external/ 下、另附空的工作區目錄。官方 .env 與 prompt 一律以
        # /code/<repo 相對路徑> 引用 → root = 去 external/ 前綴後的工作區視圖
        self.has_ext = any(p.startswith('external/') for p in self.tree)
        self.root = {}
        for p in self.tree:
            q = p[len('external/'):] if (self.has_ext and p.startswith('external/')) else p
            self.root.setdefault(q, p)

    def blob(self, rel):
        gp = self.root[rel]
        oid = self.tree[gp][1]
        if oid not in self._blobs:
            self._blobs.update(read_blobs(self.gitdir, [oid]))
        return self._blobs[oid]

    def text(self, rel):
        return self.blob(rel).decode('utf-8', 'replace')


_BT_PATH_RE = re.compile(r"`((?:\.{1,2}/|/)?(?:[\w.\-@+]+/)+[\w.\-@+]+\.[A-Za-z0-9]{1,6})`")


def referenced_paths(text):
    """prompt 內點名的工作區檔案路徑(正規化 = /code/ 下的相對路徑):
    `/code/…` 路徑 + 反引號內帶目錄的檔名(去前導 `/`、`./`、`code/`)。目錄路徑保留(無副檔名)。"""
    out = list(C.container_paths_in(text))
    for p in _BT_PATH_RE.findall(text):
        q = p[2:] if p.startswith('./') else p
        q = q[1:] if q.startswith('/') else q
        q = q[5:] if q.startswith('code/') else q
        q = q.rstrip('.')
        if q and q not in out:
            out.append(q)
    return out


def resolve_ref(rel, have):
    """prompt 點名路徑對起始檔集合的解析。回 (exact, tolerant):
    exact = 命中的路徑(檔或目錄前綴);tolerant = 檔名不一致但可唯一對應者
    (該目錄只有一個同副檔名檔 / 同主檔名異副檔名 / 主檔名互為子串且長度相近)。"""
    if rel in have or any(h.startswith(rel + '/') for h in have):
        return rel, None
    d, b = posixpath.dirname(rel), posixpath.basename(rel)
    stem, ext = os.path.splitext(b)
    cands = [h for h in have if posixpath.dirname(h) == d and '.' in posixpath.basename(h)
             and not posixpath.basename(h).startswith('.')]      # .gitkeep 之類不算
    full = (d + '/' if d else '') + stem
    same_stem = [h for h in cands if os.path.splitext(h)[0].lower() == full.lower()]
    if len(same_stem) == 1:
        return None, same_stem[0]
    if len(cands) == 1 and os.path.splitext(cands[0])[1].lower() == ext.lower():
        return None, cands[0]                         # 該目錄只有一個檔且副檔名相同
    def near(h):                                   # 主檔名互為子串且長度相近(拼字差;排除短字誤中)
        st = os.path.splitext(posixpath.basename(h))[0].lower()
        a, b = min(len(st), len(stem)), max(len(st), len(stem))
        return a >= 6 and a / float(b) >= 0.6 and (st in stem.lower() or stem.lower() in st)
    fuzzy = [h for h in cands if near(h)]
    if len(fuzzy) == 1:
        return None, fuzzy[0]
    return None, None


def _norm(p):
    p = posixpath.normpath(p)
    return None if p.startswith('..') or p in ('.', '') else p


def select_heavy(repo, row, services, patch, notes):
    """heavy context → public 檔清單(工作區相對路徑)。

    帶哪些檔:官方編譯清單(+ include 閉包)、題目修改檔(patch 鍵)、prompt 點名的 /code/ 路徑
    (檔;目錄則帶其下文字檔,設上限)、repo 根的授權 / README 檔。
    回 (selected OrderedDict{rel: (gitpath, size, why)}, unresolved_includes, reject)。
    """
    if repo.has_ext:
        notes.append('context 樹為上游 sanitize 佈局(repo 在 external/ 下、工作區目錄為空);官方 harness 與 '
                     'prompt 以 /code/<repo 相對路徑> 引用 → 轉錄去 external/ 前綴還原工作區路徑(已記差異)')
    why = collections.OrderedDict()

    def need(rel, w):
        rel = _norm(rel)
        if rel is None:
            return
        if rel in why:
            for part in w.split('+'):
                if part not in why[rel].split('+'):
                    why[rel] += '+' + part
        else:
            why[rel] = w

    inc_dirs = []
    for svc in services:
        env = svc['env']
        for s in (env.get('VERILOG_SOURCES') or '').split():
            if s.startswith('/code/'):
                need(s[len('/code/'):], 'source')
        if svc['kind'] == 'shell':
            for s in C.container_paths_in(svc['script']):
                if s.endswith('/'):
                    continue
                need(s, 'source')
        for d in (env.get('VERILOG_INCLUDE_DIRS') or '').split():
            if d.startswith('/code/'):
                inc_dirs.append(d[len('/code/'):])
    for p in patch:
        need(p, 'patch')
    cwd_dirs = ['rundir'] if any((s.get('working_dir') or '').rstrip('/') == '/code/rundir' for s in services) else []
    # include 閉包(BFS;候選 = 樹根相對 / include 目錄 / 同目錄 / 工作目錄相對)
    queue, unresolved = sorted(why), []
    while queue:
        f = queue.pop(0)
        if f not in repo.root or not f.endswith(C.RTL_EXTS):
            continue
        for m in INC_RE.finditer(repo.text(f)):
            name = (m.group(1) or m.group(2)).strip()
            if name.startswith('/code/'):
                name = name[len('/code/'):]
            cands = [name] + [posixpath.join(d, name) for d in inc_dirs + cwd_dirs] + \
                    [posixpath.join(posixpath.dirname(f), name)]
            hit = next((c for c in (_norm(x) for x in cands) if c and c in repo.root), None)
            if hit and hit not in why:
                need(hit, 'include')
                queue.append(hit)
            elif not hit:
                unresolved.append({'file': f, 'include': name})
    # prompt 點名路徑(檔 → 帶;目錄 → 帶其下文字檔;檔名不一致者以唯一對應檔代並記差異)
    for ref in referenced_paths(row['prompt']):
        rel = ref
        if rel not in repo.root and not any(p.startswith(rel + '/') for p in repo.root):
            _e, tol = resolve_ref(ref, list(repo.root) + list(patch))
            if tol is None:
                continue                            # 真缺 → transcribe_row 統一拒收
            notes.append('prompt 點名 `%s`;context 樹內為 `%s`(上游檔名不一致,已記差異)' % (ref, tol))
            rel = tol
        if rel in repo.root:
            need(rel, 'prompt')
        elif any(p.startswith(rel + '/') for p in repo.root):
            members = sorted(p for p in repo.root if p.startswith(rel + '/') and p.endswith(C.TEXT_EXTS)
                             and repo.tree[repo.root[p]][2] <= MAX_FILE_BYTES)
            if len(members) > MAX_DIR_FILES:
                notes.append('prompt 點名目錄 %s/ 有 %d 個文字檔,只帶前 %d 個' % (rel, len(members), MAX_DIR_FILES))
                members = members[:MAX_DIR_FILES]
            for p in members:
                need(p, 'prompt-dir')
    # repo 根授權 / README
    for p in sorted(repo.root):
        if '/' not in p and re.match(r'(?i)^(licen[cs]e|copying|notice|readme)(\.[\w.-]+)?$', p) \
                and repo.tree[repo.root[p]][2] <= MAX_FILE_BYTES:
            need(p, 'license')
    # fail-closed:必要的檔必須是 tree 內的一般檔(或由 agent 交付)
    for rel, w in sorted(why.items()):
        kinds = w.split('+')
        if 'patch' in kinds and rel not in repo.root:
            continue                                   # 官方解新增的檔(起點沒有)
        if rel not in repo.root:
            if rel in repo.other:
                return None, unresolved, ('nonregular', '必要的來源是 %s:%s' % (repo.other[rel][1], rel))
            if 'source' in kinds or 'include' in kinds:
                return None, unresolved, ('src_gap', '官方編譯清單 / include 的檔不在 context 亦不在 patch:%s' % rel)
    selected = collections.OrderedDict()
    for rel in sorted(why):
        if rel in repo.root:
            selected[rel] = (repo.root[rel], repo.tree[repo.root[rel]][2], why[rel])
    return selected, unresolved, None


# ---- S0 單元自檢(恆開)----------------------------------------------------------
def s0():
    import tempfile
    import yaml
    checks = []

    def ok(name, cond, detail=''):
        checks.append(name)
        if not cond:
            raise SystemExit('S0 自檢不過(轉錄器自身壞):%s %s' % (name, detail))

    def svc_of(compose, harness):
        return C.normalize_services(yaml.safe_load(compose), harness)

    H = {'src/.env': 'SIM = icarus\nVERILOG_SOURCES = /code/rtl/a.sv /code/rtl/b.sv\nTOPLEVEL = a\nMODULE = test_a\nPYTHONPATH = /src\n',
         'src/test_runner.py': 'x = 1\n',
         'src/.env_b': 'SIM = verilator\nVERILOG_SOURCES = /code/rtl/c.sv\nTOPLEVEL = c\nMODULE = test_c\nPYTHONPATH = /src\n',
         'src/test_runner_b.py': 'x = 1\n', 'src/tb_x.sv': 'module tb_x; endmodule\n'}
    sv, _notes, rej = svc_of('''services:
  sanity:
    image: __OSS_SIM_IMAGE__
    volumes:
      - ./src:/src/
    working_dir : /code/rundir
    env_file    : ./src/.env
    command     : pytest /src/test_runner.py -s -v -o cache_dir=/rundir/harness/.cache
''', H)
    ok('single-pytest', rej is None and len(sv) == 1 and sv[0]['kind'] == 'pytest' and sv[0]['runner'] == 'test_runner.py'
       and sv[0]['working_dir'] == '/code/rundir' and sv[0]['env_file'] == 'src/.env' and sv[0]['sim'] == 'icarus', repr(rej))
    ok('single-pytest-argv', sv[0]['argv'] == ['pytest', '/src/test_runner.py', '-s', '-v', '-o', 'cache_dir=/rundir/harness/.cache'], sv[0]['argv'])
    sv, _n, rej = svc_of('''services:
  a:
    image: __OSS_SIM_IMAGE__
    env_file : ./src/.env
    command: pytest /src/test_runner.py
  b:
    build: .
    env_file : ./src/.env_b
    working_dir : /rundir/
    command: /bin/sh -c "pytest -s -o cache_dir=/rundir/harness/.cache /src/test_runner_b.py -s"
''', H)
    ok('multi+wrap', rej is None and [s['service'] for s in sv] == ['a', 'b'] and sv[1]['shell_wrap'] == 'sh -c'
       and sv[1]['sim'] == 'verilator' and sv[1]['runner'] == 'test_runner_b.py' and sv[1]['working_dir'] == '/rundir/', repr(rej))
    sv, notes, rej = svc_of('''services:
  xrun:
    image: __OSS_SIM_IMAGE__
    env_file : ./src/.env
    command: >
      sh -c "echo 'Compiling...'
             iverilog -g2012 /code/rtl/router/a.v /src/tb_x.sv;
             echo 'Executing...'
             vvp a.out"
    networks:
      - licnetwork
networks:
  licnetwork:
      name: licnetwork
      external: true''', H)
    ok('shell-kind', rej is None and sv[0]['kind'] == 'shell' and 'iverilog -g2012 /code/rtl/router/a.v /src/tb_x.sv' in sv[0]['script']
       and sv[0]['top'] == 'a' and any('network' in n for n in notes), repr(rej))
    _sv, _n, rej = svc_of('services:\n  a:\n    image: __OSS_SIM_IMAGE__\n    command: make run\n', H)
    ok('unknown-command-reject', bool(rej) and rej[0] == 'unknown_command', repr(rej))
    _sv, _n, rej = svc_of('services:\n  a:\n    image: xcelium:latest\n    command: pytest /src/test_runner.py\n', H)
    ok('commercial-image-reject', bool(rej) and rej[0] == 'commercial_sim', repr(rej))
    H2 = dict(H, **{'src/.env': 'SIM = vcs\nVERILOG_SOURCES = /code/rtl/a.sv\nTOPLEVEL = a\nMODULE = test_a\n'})
    _sv, _n, rej = svc_of('services:\n  a:\n    image: __OSS_SIM_IMAGE__\n    env_file: ./src/.env\n    command: pytest /src/test_runner.py\n', H2)
    ok('commercial-sim-reject', bool(rej) and rej[0] == 'commercial_sim', repr(rej))
    _sv, _n, rej = svc_of('services:\n  a:\n    image: __OSS_SIM_IMAGE__\n    volumes: ["./x:/x:ro"]\n    env_file: ./src/.env\n    command: pytest /src/nope.py\n', H)
    ok('runner-missing-reject', bool(rej) and rej[0] == 'runner_missing', repr(rej))
    _sv, _n, rej = svc_of('services:\n  a:\n    image: __OSS_SIM_IMAGE__\n    env_file: ./src/.env\n    command: pytest /src/test_runner.py\n    extra: 1\n', H)
    ok('unknown-field-reject', bool(rej) and rej[0] == 'compose_shape', repr(rej))
    env = C.parse_env('# c\nSIM             = icarus\nVERILOG_SOURCES = /code/rtl/a.sv \nTOPLEVEL        = a\nWAVE = "true"\n')
    ok('parse-env', list(env) == ['SIM', 'VERILOG_SOURCES', 'TOPLEVEL', 'WAVE'] and env['VERILOG_SOURCES'] == '/code/rtl/a.sv'
       and env['WAVE'] == 'true', repr(env))
    sb = '/tmp/sb'
    ok('rewrite-env', C.rewrite_env_value('VERILOG_SOURCES', '/code/rtl/a.sv /code/rtl/b.sv', sb) == '/tmp/sb/code/rtl/a.sv /tmp/sb/code/rtl/b.sv')
    ok('rewrite-env-verbatim', C.rewrite_env_value('HASH', '5-debug-and-fix-aes128_decrypt', sb) == '5-debug-and-fix-aes128_decrypt')
    ok('rewrite-env-pp', C.rewrite_env_value('PYTHONPATH', '/src', sb) == '/tmp/sb/src')
    ok('rewrite-argv', C.rewrite_argv(['pytest', '-s', '-o', 'cache_dir=/rundir/harness/.cache', '/src/test_runner.py', '-v'], sb)
       == ['pytest', '-s', '-o', 'cache_dir=/tmp/sb/rundir/harness/.cache', '/tmp/sb/src/test_runner.py', '-v'])
    ok('rewrite-argv-other', C.rewrite_argv(['pytest', '--log-cli-level=INFO', '-o', 'cache_dir=/tmp/.cache', '-k', 'a'], sb)
       == ['pytest', '--log-cli-level=INFO', '-o', 'cache_dir=/tmp/sb/tmp/.cache', '-k', 'a'])
    src = ('import os\n'
           '# /code/comment.must.not.change  /src/also_not\n'
           'A = "/rundir/coverage.log"\n'
           'B = f"imc -load /rundir/sim_build/x -execcmd \\"report\\""\n'
           "C = '/code/rtl'\n"
           'D = "https://x.y/src/z"\n'
           'E = "/code"\n'
           'F = "/codeother/no"\n'
           'G = "/opt/priv/tool"\n')
    new, hits, other = C.rewrite_literal_text(src, sb)
    ok('lit-comment-untouched', '# /code/comment.must.not.change  /src/also_not' in new)
    ok('lit-plain', 'A = "/tmp/sb/rundir/coverage.log"' in new and 'C = \'/tmp/sb/code/rtl\'' in new)
    ok('lit-fstring', 'B = f"imc -load /tmp/sb/rundir/sim_build/x -execcmd' in new)
    ok('lit-url-untouched', 'D = "https://x.y/src/z"' in new)
    ok('lit-exact-root', 'E = "/tmp/sb/code"' in new)
    ok('lit-prefix-untouched', 'F = "/codeother/no"' in new)
    ok('lit-other-path-flag', other == ['/opt/priv/tool'], repr(other))
    ok('lit-hits', len(hits) == 4, repr(hits))
    bad = 'def f(:\n  x = "/code/a"\n'
    _n, _h, o2 = C.rewrite_literal_text(bad, sb)
    ok('lit-tokenize-error-failclosed', _n == bad and bool(o2) and o2[0].startswith('<tokenize-error'), repr(o2))
    ok('paths-in-prompt', C.container_paths_in('see /code/rtl/a.sv and /code/hardware/tests/ plus /code/x.v.') == ['rtl/a.sv', 'hardware/tests', 'x.v'])
    ok('rel-norm', C.rel_norm('rtl/a.sv') and not C.rel_norm('/a.sv') and not C.rel_norm('../a') and not C.rel_norm('a//b')
       and not C.rel_norm('a/') and C.rel_norm('a/b/c.v'))
    ok('ref-paths', referenced_paths('see /code/rtl/a.sv, `/rtl/b.sv`, `code/rtl/c.v`, `./rtl/d.v`, `rtl/e.sv`, `docs/spec.md`, `x.v`')
       == ['rtl/a.sv', 'rtl/b.sv', 'rtl/c.v', 'rtl/d.v', 'rtl/e.sv', 'docs/spec.md'], repr(referenced_paths('`/rtl/b.sv` `x.v`')))
    have = ['docs/Spec.md', 'docs/x.txt', 'verif/tb_a.sv', 'rtl/a.v', 'rtl/b.v', 'rtl/other.sv', 'rtl/k/sv.sv',
            'docs2/specs_axi_ram_rd_if.md']
    ok('ref-resolve-exact', resolve_ref('rtl/a.v', have) == ('rtl/a.v', None) and resolve_ref('rtl/k', have) == ('rtl/k', None))
    ok('ref-resolve-case', resolve_ref('docs/spec.md', have) == (None, 'docs/Spec.md'), repr(resolve_ref('docs/spec.md', have)))
    ok('ref-resolve-single-ext', resolve_ref('verif/a.sv', have) == (None, 'verif/tb_a.sv'))
    ok('ref-resolve-stem-ext', resolve_ref('rtl/a.sv', have) == (None, 'rtl/a.v'))
    ok('ref-resolve-fuzzy', resolve_ref('docs2/spec_axi_ram_rd_if.md', have) == (None, 'docs2/specs_axi_ram_rd_if.md'),
       repr(resolve_ref('docs2/spec_axi_ram_rd_if.md', have)))
    ok('ref-resolve-short-no-fuzzy', resolve_ref('rtl/b_extra.v', have) == (None, None), repr(resolve_ref('rtl/b_extra.v', have)))
    ok('ref-resolve-ambiguous', resolve_ref('rtl/z_extra.sv', have) == (None, None))
    ok('ref-resolve-missing', resolve_ref('docs/none.md', have) == (None, None))
    # harness import 掃描:找不到且未使用 → 墊片;找不到且有使用 → 拒收;變體 / 標準庫 / 同批檔 → 可解析
    sys.path.insert(0, variant_on_path() or REPO)       # 讓 find_spec 看得到 cocotb_tools / pytest
    stubs, missing = C.scan_imports({
        'src/test_runner.py': 'import test_cov as cov\nimport os\nfrom cocotb_tools.runner import get_runner\nimport pytest\n',
        'src/test_cov.py': 'from cocotb_tools.runner import get_runner\nimport aes\nimport subprocess\n',
        'src/test_x.py': 'from nosuch.axi import (\n    Bus,\n    Master as M,\n)\nm = M(Bus, dut)\nimport yaml\n',
        'src/harness_library.py': 'import cocotb\n'})
    ok('scan-imports', stubs == ['aes'] and missing == [('src/test_x.py', 'nosuch')], repr((stubs, missing)))
    rtl = '`include "/code/rtl/defs.vh"\ninitial $readmemh("/code/tb/x.hex", m); // " keep "/codeother/x"\n'
    new, hits = C.rewrite_rtl_text(rtl, '/tmp/sb')
    ok('rewrite-rtl', new.startswith('`include "/tmp/sb/code/rtl/defs.vh"') and '" keep "/codeother/x"' in new and len(hits) == 2, repr(new))
    # heavy 選檔:external/ 去前綴、include 閉包、prompt 點名、patch 新增檔、src_gap fail-closed
    tmp = tempfile.mkdtemp(prefix='cvdpag-s0-')
    try:
        env = dict(GIT_ENV, GIT_AUTHOR_NAME='s0', GIT_AUTHOR_EMAIL='s0@x', GIT_COMMITTER_NAME='s0', GIT_COMMITTER_EMAIL='s0@x')
        subprocess.run(['git', 'init', '--quiet', tmp], env=env, check=True)
        files = {'external/rtl/top.v': b'`include "defs.vh"\nmodule top; sub u(); endmodule\n',
                 'external/rtl/sub.v': b'module sub; endmodule\n',
                 'external/rtl/defs.vh': b'`define W 4\n',
                 'external/rtl/unused.v': b'module unused; endmodule\n',
                 'external/LICENSE': b'MIT\n', 'external/README.md': b'x' * 10,
                 'docs/spec.md': b'spec\n', 'tb/.gitkeep': b'', 'external/img.png': b'\x89PNG\x00\x01',
                 'external/rtl/big.txt': b'y' * (MAX_FILE_BYTES + 1)}
        for p, b in files.items():
            fp = os.path.join(tmp, p)
            os.makedirs(os.path.dirname(fp), exist_ok=True)
            with open(fp, 'wb') as f:
                f.write(b)
        subprocess.run(['git', '-C', tmp, 'add', '-A'], env=env, check=True)
        subprocess.run(['git', '-C', tmp, '-c', 'user.name=s0', '-c', 'user.email=s0@x', 'commit', '--quiet', '-m', 'ctx'],
                       env=env, check=True)
        commit = git(['-C', tmp, 'rev-parse', 'HEAD'], env=env).decode().strip()
        repo = Repo(os.path.join(tmp, '.git'), commit)
        ok('ls-tree', len(repo.tree) == len(files) and not repo.other and repo.has_ext, repr((len(repo.tree), repo.other)))
        env_a = C.parse_env(H['src/.env'].replace('/code/rtl/a.sv /code/rtl/b.sv', '/code/rtl/top.v /code/rtl/sub.v'))
        svc = [{'env': env_a, 'kind': 'pytest', 'script': '', 'working_dir': '/code/rundir'},
               {'env': {}, 'kind': 'shell', 'script': "echo 'Compiling...'\n iverilog -g2012 /code/rtl/top.v /src/tb_x.sv", 'working_dir': None}]
        notes = []
        sel, unres, rej = select_heavy(repo, {'prompt': 'Fix /code/rtl/top.v using /code/tb/ and see /code/docs/spec.md.'},
                                       svc, {'rtl/new.v': ''}, notes)
        keys = list(sel)
        ok('sel-strip-ext+closure', rej is None and keys == ['LICENSE', 'README.md', 'docs/spec.md', 'rtl/defs.vh', 'rtl/sub.v', 'rtl/top.v'],
           repr((keys, unres, rej)))
        ok('sel-why', sel['rtl/defs.vh'][2] == 'include' and sel['rtl/sub.v'][2] == 'source' and sel['rtl/top.v'][2] == 'source+prompt'
           and sel['docs/spec.md'][2] == 'prompt' and sel['LICENSE'][2] == 'license', repr(sel))
        ok('sel-exclude', 'rtl/unused.v' not in sel and 'tb/.gitkeep' not in sel and 'rtl/new.v' not in sel
           and not any(k.startswith('external/') for k in sel) and 'external/rtl/big.txt' not in sel)
        ok('sel-note', any('sanitize' in n for n in notes))
        sel2, _u, rej2 = select_heavy(repo, {'prompt': 'x'}, svc, {}, [])
        ok('sel-no-patch', rej2 is None and 'rtl/new.v' not in sel2 and 'docs/spec.md' not in sel2, repr((list(sel2), rej2)))
        env_bad = C.parse_env(H['src/.env'].replace('/code/rtl/b.sv', '/code/rtl/nope.sv'))
        _s, _u, rej3 = select_heavy(repo, {'prompt': 'x'}, [{'env': env_bad, 'kind': 'pytest', 'script': '', 'working_dir': None}], {}, [])
        ok('sel-src-gap-reject', bool(rej3) and rej3[0] == 'src_gap', repr(rej3))
        env_un = C.parse_env(H['src/.env'].replace('/code/rtl/a.sv /code/rtl/b.sv', '/code/rtl/top.v /code/rtl/sub.v /code/rtl/new.v'))
        _s, _u, rej4 = select_heavy(repo, {'prompt': 'x'}, [{'env': env_un, 'kind': 'pytest', 'script': '', 'working_dir': None}], {'rtl/new.v': ''}, [])
        ok('sel-patch-new-ok', rej4 is None and 'rtl/new.v' not in _s, repr(rej4))
    finally:
        shutil.rmtree(tmp, ignore_errors=True)
    return checks


# ---- 轉錄 ------------------------------------------------------------------------
def variant_on_path():
    """cocotb 2.0.1 variant 加進 sys.path(只為 find_spec 判斷 import 可解析性;不 import cocotb)。
    worktree 沒有共用 symlink 時退回 git 共用目錄所在的主 repo(只讀)。"""
    import subprocess
    cands = [os.environ.get('COCOTB2_VARIANT'), os.path.join(REPO, '_variants', 'cocotb2')]
    try:
        cd = subprocess.run(['git', '-C', REPO, 'rev-parse', '--git-common-dir'],
                            capture_output=True, text=True, timeout=10).stdout.strip()
        if cd:
            cands.append(os.path.join(os.path.dirname(os.path.abspath(os.path.join(REPO, cd))), '_variants', 'cocotb2'))
    except (OSError, subprocess.SubprocessError):
        pass
    for c in cands:
        if c and os.path.isdir(os.path.join(c, 'cocotb_tools')):
            sys.path.insert(0, c)
            return c
    return None


def load_pins():
    with open(os.path.join(HERE, 'cvdp_agentic_pins.json')) as f:
        return json.load(f)


def load_budget():
    p = os.path.join(HERE, 'cvdp_agentic_budget.json')
    if os.path.isfile(p):
        with open(p) as f:
            return json.load(f)
    return {}


def notice_sections(fixture):
    """上游 NOTICE → {heading: 區塊原文}(heading 不含 '# ')。"""
    with open(os.path.join(fixture, 'NOTICE'), encoding='utf-8') as f:
        txt = f.read()
    secs, cur = collections.OrderedDict(), None
    for line in txt.splitlines(True):
        if line.startswith('# '):
            cur = line[2:].strip()
            secs[cur] = line
        elif cur is not None:
            secs[cur] += line
    return secs


def upstream_notice(secs, rid):
    """上游 NOTICE 內與題號對應的衍生來源區塊(heading + '_' 是題號前綴)。"""
    return [secs[h].rstrip() for h in secs if rid.startswith(h + '_')]


def source_name(subset):
    return ('cvdp_v1.1.0_agentic_code_generation_no_commercial.jsonl' if subset == 'agentic'
            else 'cvdp_v1.1.0_agentic_heavy_code_generation_no_commercial.jsonl')


PREAMBLE = [
    '# Task: %(id)s',
    '',
    '## Deliverable contract (read first)',
    '',
    'This directory (`public/`) is the task\'s starting state. It mirrors the upstream `/code` working',
    'directory: every starting file sits at its original relative path under that directory.',
    '',
    '* Put the files you **create or modify** under `solution/`, keeping the same relative path they have,',
    '  or should have, under `public/` — i.e. the part after `/code/` in the problem statement.',
    '  Example: upstream `/code/rtl/top.sv` → `solution/rtl/top.sv`.',
    '* Deliver only new or modified files, not unchanged starting files. A file in `solution/` with the same',
    '  relative path as a starting file replaces it; any other file is added next to the starting files.',
    '* Nothing else is graded: the evaluation compiles the upstream source list and runs the upstream',
    '  test harness on (starting files + your `solution/`).',
    '%(extra)s'
    '',
    'The problem statement below is the upstream prompt, verbatim. It was written for an agent that had',
    'shell file-operation tools, so it speaks of absolute `/code/…` paths and of reading / writing files',
    'directly; read those as paths relative to `public/` and deliver as described above.',
    '',
    '## Problem statement (upstream prompt, verbatim)',
    '',
]
HEAVY_EXTRA = [
    '* `public/` carries a subset of the upstream repository: the files on the harness compile list (with',
    '  their include files), the files the task asks you to change, and the paths the problem statement',
    '  names. Other repository files are not included.',
]


def task_md(row, subset):
    extra = '\n'.join(HEAVY_EXTRA) + '\n' if subset == 'heavy' else ''
    head = '\n'.join(PREAMBLE) % {'id': row['id'], 'extra': extra}
    return (head + row['prompt'].rstrip('\n') + '\n').encode('utf-8')


def task_yaml(row, subset, services, budget, hidden):
    cid, diff = (row['categories'] + ['-'])[:2]
    L = [
        '# CVDP agentic 轉錄題(鐵則 3;tools/make_cvdp_agentic_taskpack.sh 產生)— 來源 %s(%s:%s,%s)'
        % (row['id'], subset, cid, diff),
        '# 授權:題目文字 = CC BY 4.0 / harness 代碼 = Apache-2.0(見 NOTICE.md)。',
        '# 上游未釋出參考解(patch 欄值全空)→ 無「官方解必 PASS」正控;已做初步驗證(負控)= 官方 runner',
        '# 在離線工具鏈可執行 + 起始狀態 / 空交付必 FAIL;正確設計下會 PASS 未經驗證(證據見收錄報告)。',
        '# 評分 = 官方 docker-compose 的 %d 個 service 全過:每個 service 一條 %s verifier 條目'
        % (len(services), C.VERIFIER),
        '# (verifier = tools/agentbench/cvdp_agentic_verifier.py;規格 private/run/svc-<n>.json;首個 FAIL 即停)。',
        '# 交付 = solution/ 下「新增或修改的檔」保留相對路徑;verifier 把它疊合到 public/ 起始檔上跑官方 harness。',
        '# dut / validity 的 glob:ab.py 的非遞迴 glob 下 `solution/**` ≡ `solution/*`(第一層任一條目;',
        '# 空目錄 = validity FAIL);selfcheck 的遞迴 glob 才展開全樹。',
        'task: "%s"' % row['id'],
        'bench: %s' % C.BENCH,
        'profile: core',
        'budget:',
        '  seconds: %d' % budget,
        'verifiers:',
    ]
    for i, svc in enumerate(services, 1):
        top = svc.get('top')
        if not top:
            tb = re.findall(r'/src/[\w.\-/@+]+\.(?:sv|v)\b', svc['script'])
            top = os.path.splitext(os.path.basename(tb[-1]))[0] if tb else 'tb'
        L += ['  - name: %s' % C.VERIFIER,
              '    tb: %s' % C.spec_path(i),
              '    top: %s' % top,
              '    dut: solution/**']
    L += ['validity:', '  - glob: solution/*']
    if hidden:
        L.append('hidden:')
        L += ['  - %s' % h for h in hidden]
    return ('\n'.join(L) + '\n').encode('utf-8')


def notice_md(row, subset, notes, secs, public_n, heavy):
    cid, diff = (row['categories'] + ['-'])[:2]
    L = [
        '# NOTICE(attribution)',
        '',
        '- 來源:NVIDIA CVDP benchmark dataset(v1.1.0),問題 `%s`(categories: %s,%s)' % (row['id'], cid, diff),
        '- 分集:`%s`(來源快取 vendor/src/cvdp-fixture/;sha256 見 tools/agentbench/cvdp_agentic_pins.json)' % source_name(subset),
        '- dataset: %s' % C.DATASET,
        '- 授權:題目文字與起始檔(context)= CC BY 4.0;testbench / harness 代碼 = Apache-2.0',
        '  (vendor/src/cvdp-fixture/LICENSE、NOTICE 為上游全文快取)',
    ]
    for s in upstream_notice(secs, row['id']):
        L.append('- 衍生來源(上游 NOTICE 原文):')
        L.append('')
        L.append('  ```')
        L += ['  ' + ln if ln.strip() else '' for ln in s.splitlines()]
        L.append('  ```')
        L.append('')
    if heavy:
        L += [
            '- heavy context:git bundle `vendor/external/bench-cvdp-heavy/%s/%s.bundle`(external submodule)'
            ' @ commit `%s`(bundle sha256 `%s`;上游 manifest 的 sanitized context commit)'
            % (C.HEAVY_PUBLIC_DIR, heavy['repo'], heavy['commit'], heavy['sha256']),
            '- public/ = 該 commit 樹的工作區還原(去 `external/` 前綴)%d 檔:harness 編譯閉包 + 題目修改檔 +'
            ' prompt 點名路徑 + 授權檔;逐檔來源見 private/cvdp_agentic.meta.json' % public_n,
        ]
    else:
        L.append('- public/ = context 原樣 %d 檔(路徑即上游 /code/ 下的相對路徑)' % public_n)
    L += [
        '- 轉錄:tools/make_cvdp_agentic_taskpack.sh(鐵則 3 決定性轉錄;`--check` byte 對照)',
        '- **上游未釋出參考解**(patch 欄的值全是空字串):本題沒有「官方解必 PASS」正控。已做的',
        '  初步驗證是負控(證據見收錄報告):每個 service 的官方 runner 都在離線工具鏈',
        '  (cocotb 2.0.1 variant × icarus / verilator)被實際執行,且起始狀態 / 空交付必 FAIL。',
        '  起始狀態多在編譯或首批測試即失敗 → TB 的全部測試路徑、以及正確設計下會 PASS,都未經驗證。',
        '- 評分:官方 docker-compose 的 %d 個 service 全過才算 PASS(逐 service 一條 verifier 條目;首個 FAIL 即停)。'
        % row['_nsvc'],
        '- 已記差異(官方 harness 在容器內跑;本轉錄在沙箱內跑,官方檔案位元組不動):',
        '  - 容器路徑 → 沙箱路徑:/code = public 起始檔 + solution 疊合;/src = private/harness/src;',
        '    .env 與 python 字串字面值內的 /code /src /rundir /tmp 於執行期改寫',
        '  - pytest 改走 `python -m pytest`(variant 無 console script);`sh -c` / `bash -lc` 包裝拆開直接執行',
        '  - 官方未設 working_dir 的 service 以 /code/rundir(agentic)或 /rundir(heavy)代',
    ]
    L += ['  - ' + n for n in notes]
    L.append('  - harness 的 Dockerfile(內容只有 `FROM __OSS_SIM_IMAGE__` + 註解)與 `__pycache__` 條目不轉錄')
    if row.get('_shell'):
        L += ['  - shell 形 service(iverilog + vvp)加嚴:除了 vvp 退出碼,TB 自印的失敗標記也判 FAIL',
              '    (官方 service 的退出碼 = vvp 的退出碼;官方評分是否另讀 log 不可考。',
              '    部分 TB 失敗時仍 `$finish` → 退出碼 0,只看退出碼會漏判)']
    if row.get('_shell_tb_code'):
        L += ['  - shell 形 service 編譯的 TB 檔在 /code 下(官方條件相同):交付可覆蓋它,該 service 的',
              '    PASS 可信度受此限制(同題另有 private/harness/src 的 cocotb 隱藏 TB service 把關)']
    L.append('')
    return '\n'.join(L).encode('utf-8')


def transcribe_row(row, subset, ctx):
    """一列 → {'reject': None|(key, why), 'files': {rel: bytes}, 'notes': […], …}。"""
    rid = row['id']
    notes = []

    def rej(k, why):
        return {'reject': (k, why), 'files': {}, 'notes': notes}
    if rid in DYNAMIC_REJECT:
        k, why, _ev = DYNAMIC_REJECT[rid]
        return rej(k, why)
    context, patch, harness = row.get('context'), row.get('patch') or {}, row.get('harness')
    if not isinstance(harness, dict) or not isinstance(harness.get('docker-compose.yml'), str):
        return rej('harness_shape', 'harness 非 dict 或無 docker-compose.yml')
    if not isinstance(patch, dict) or any(v != '' for v in patch.values()):
        return rej('ref_leak', 'patch 欄非空(官方解外洩,不入 pack)')
    for k in patch:
        if not C.rel_norm(k):
            return rej('patch_path', 'patch 鍵不合法:%r' % (k,))
    # ---- 起始檔 ----
    public = collections.OrderedDict()
    heavy = None
    if subset == 'agentic':
        if not isinstance(context, dict):
            return rej('ctx_shape', 'context 非 {路徑: 內容} 字典')
        for k, v in context.items():
            if not C.rel_norm(k) or not isinstance(v, str):
                return rej('ctx_path', 'context 鍵 / 值不合法:%r' % (k,))
        public = collections.OrderedDict((k, v.encode('utf-8')) for k, v in sorted(context.items()))
    else:
        if not isinstance(context, dict) or set(context) != {'repo', 'commit'}:
            return rej('ctx_shape', 'heavy context 非 {repo, commit}')
        repo, commit = context['repo'], context['commit']
        pin = ctx['pins']['heavy_bundles'].get(repo)
        if not pin:
            return rej('bundle_unknown', 'pins 檔無此 bundle:%s' % repo)
        if not pin['accepted']:
            return rej('bundle_size', 'bundle %.2f MB > 上限 %.0f MB(體積,不收)'
                       % (pin['bytes'] / 1e6, ctx['pins']['rule']['bundle_max_bytes'] / 1e6))
        bundle = resolve_bundle(ctx['heavy'], repo, ctx['work'])
        if not bundle:
            return rej('bundle_missing',
                       '缺 bundle:%s.bundle(external submodule vendor/external/bench-cvdp-heavy;'
                       'git submodule update --init 該路徑)' % repo)
        if sha256_file(bundle) != pin['sha256']:
            return rej('bundle_hash', 'bundle sha256 與 pins 不符:%s' % repo)
        if not re.fullmatch(r'[0-9a-f]{40}', commit):
            return rej('ctx_shape', 'heavy commit 非 40 位十六進位:%r' % commit)
        gitdir = ensure_clone(bundle, repo, ctx['work'])
        try:
            git(['--git-dir=' + gitdir, 'cat-file', '-e', commit + '^{commit}'])
        except RuntimeError:
            return rej('commit_missing', 'bundle 內無 commit %s' % commit)
        repo_v = Repo(gitdir, commit)
    # ---- harness(原樣;__pycache__ / 空 Dockerfile 不帶)----
    hfiles, skipped = collections.OrderedDict(), []
    for k, v in sorted(harness.items()):
        if '__pycache__' in k.split('/') or k.endswith(('.pyc', '.pyo')):
            skipped.append('%s(上游夾帶的 __pycache__ 條目)' % k)
            continue
        if not C.rel_norm(k):
            return rej('harness_path', 'harness 鍵不合法:%r' % (k,))
        if v is None:
            if posixpath.basename(k) == 'Dockerfile':
                skipped.append('%s(上游為空)' % k)
                continue
            return rej('harness_shape', 'harness 值為 None:%s' % k)
        if not isinstance(v, str):
            return rej('harness_shape', 'harness 值非字串:%s' % k)
        if posixpath.basename(k) == 'Dockerfile':
            body = [ln.strip() for ln in v.splitlines() if ln.strip() and not ln.strip().startswith('#')]
            if body != ['FROM %s' % C.IMAGE_PLACEHOLDER]:
                return rej('dockerfile', 'Dockerfile 有安裝步驟,未支援:%s' % k)
            skipped.append('%s(內容僅 FROM 佔位 + 註解)' % k)
            continue
        hfiles[k] = v.encode('utf-8')
    try:
        import yaml
        compose = yaml.safe_load(harness['docker-compose.yml'])
    except yaml.YAMLError as e:
        return rej('compose_shape', 'docker-compose.yml 非合法 YAML:%s' % str(e)[:80])
    services, sn, reject = C.normalize_services(compose, {k: harness[k] for k in hfiles})
    if reject:
        return rej(*reject)
    notes += sn
    for svc in services:
        svc['subset'] = subset                      # verifier:官方未設 working_dir 時的預設依題目族
    if 'cocotb.result.TestFailure' in '\n'.join(v for v in harness.values() if isinstance(v, str)):
        notes.append('TB 引用 cocotb.result.TestFailure(cocotb 1.x API;cocotb 2.0 不再自動匯入 cocotb.result 子模組)'
                     '→ 該敘述在 cocotb 2.0.1 以 AttributeError(module \'cocotb\' has no attribute \'result\')失敗,'
                     '測例仍判失敗(已記差異)')
    # ---- harness python 頂層 import 可解析性(harness 自身 / 標準庫 / cocotb 2.0.1 variant / stage)----
    stubs, missing = C.scan_imports({k[len('src/'):]: v.decode('utf-8', 'replace')
                                      for k, v in hfiles.items() if k.startswith('src/') and k.endswith('.py')})
    if missing:
        return rej('harness_import_gap', '官方 harness 依賴本工具鏈沒有的套件:%s' %
                   '、'.join('%s→%s' % x for x in missing))
    if stubs:
        notes.append('harness 的 %s import 在原始碼中從未使用、模組亦未隨 harness 釋出 → verifier 於沙箱 /src '
                     '放空模組墊片(已記差異)' % '、'.join('`import %s`' % s for s in stubs))
    # 官方 .env 的 COVERAGE:官方 runner 以 == "True" 判定;cocotb 2.0.1 對任何非空值都要求 coverage 模組(本工具鏈沒有)
    _truthy = ('true', '1', 'yes', 'on')
    cov_on = [s['service'] for s in services if (s['env'].get('COVERAGE') or '').strip().lower() in _truthy]
    if cov_on:
        return rej('coverage_gap', '官方 .env 要求收覆蓋率(COVERAGE 真值),本工具鏈沒有 coverage 模組:%s'
                   % '、'.join(cov_on))
    cov_off = sorted(set('service %s 的 COVERAGE=%s' % (s['service'], s['env']['COVERAGE']) for s in services
                         if 'COVERAGE' in s['env']))
    if cov_off:
        notes.append('官方 .env 的 %s 為假值(官方 runner 以 == "True" 判定 = 不收覆蓋率);cocotb 2.0.1 對'
                     '任何非空值都要求 coverage 模組 → verifier 於沙箱不設此變數(已記差異)' % '、'.join(cov_off))
    if subset == 'heavy':
        sel, unresolved, reject = select_heavy(repo_v, row, services, patch, notes)
        if reject:
            return rej(*reject)
        for rel, (gp, _size, _w) in sel.items():
            public[rel] = repo_v.blob(rel)
        heavy = {'repo': repo, 'commit': commit, 'sha256': pin['sha256'], 'selected': sel,
                 'nsvc': len(services), 'unresolved': unresolved, 'tree_n': len(repo_v.tree),
                 'has_ext': repo_v.has_ext}
    # ---- prompt 點名的檔必須存在(起始檔 / patch;檔名不一致者須能唯一對應)----
    have = set(public) | set(patch) | (set(repo_v.root) if subset == 'heavy' else set())
    for ref in referenced_paths(row['prompt']):
        exact, tol = resolve_ref(ref, have)
        if exact is None and tol is None:
            base = posixpath.basename(ref)
            if any(posixpath.basename(k) == base and base.startswith('test_') for k in harness):
                return rej('tb_public_upstream', 'prompt 要求 agent 使用 /code 下的測試檔 %s(官方 agent 看得到該 TB);'
                           '本 pack 以隱藏 TB 評分,任務條件與官方不符' % ref)
            return rej('ctx_gap', 'prompt 點名的檔不在起始檔亦不在 patch:%s' % ref)
        if exact is None:
            notes.append('prompt 點名 `%s`;起始檔內為 `%s`(上游檔名不一致,已記差異)' % (ref, tol))
    # ---- 官方編譯清單 ⊆ 起始檔 ∪ patch(fail-closed)----
    for svc in services:
        lst = [s[len('/code/'):] for s in (svc['env'].get('VERILOG_SOURCES') or '').split() if s.startswith('/code/')]
        if svc['kind'] == 'shell':
            lst += [s for s in C.container_paths_in(svc['script']) if not s.endswith('/')]
        for rel in lst:
            if rel not in public and rel not in patch:
                return rej('src_gap', '官方編譯清單的檔不在 context 亦不在 patch:%s' % rel)
    # ---- 體積 ----
    pub_bytes = sum(len(b) for b in public.values())
    if pub_bytes > MAX_PUBLIC_BYTES:
        return rej('oversize', 'public/ %.2f MB > 上限 %d MB' % (pub_bytes / 1e6, MAX_PUBLIC_BYTES // 1000000))
    # RTL / TB 內帶容器根的字串字面值(`include "/code/…" 等):官方容器內可解析,沙箱內不可 → 執行期改寫
    rtl_lit = [k for k, b in list(public.items()) + [(k, v) for k, v in hfiles.items()]
               if k.endswith(C.RTL_EXTS) and C._RTL_LIT_RE.search(b.decode('utf-8', 'replace'))]
    if rtl_lit:
        notes.append('%d 個 RTL 檔以容器絕對路徑 include(如 `include "/code/…");verifier 於沙箱副本改寫為'
                     '沙箱路徑(已記差異)' % len(rtl_lit))
    # ---- 落檔 ----
    budget = budget_of(ctx, rid, subset)
    files = collections.OrderedDict()
    row = dict(row)
    row['_nsvc'] = len(services)
    row['_shell'] = any(s['kind'] == 'shell' for s in services)
    row['_shell_tb_code'] = any(
        s['kind'] == 'shell' and any(SHELL_TB_RE.search(p) for p in re.findall(r'/code/[\w.\-/@+]+', s['script']))
        for s in services)
    files['NOTICE.md'] = notice_md(row, subset, notes, ctx['secs'], len(public), heavy)
    for k, b in public.items():
        files['public/' + k] = b
    files['public/' + C.DESC_NAME] = task_md(row, subset)
    for i, svc in enumerate(services, 1):
        files[C.spec_path(i)] = C.spec_bytes(svc)
    for k, b in hfiles.items():
        files[C.HARNESS_DIR + '/' + k] = b
    files['private/system_message.txt'] = (row.get('system_message') or '').encode('utf-8')
    meta = collections.OrderedDict()
    meta['subset'] = subset
    meta['categories'] = list(row['categories'])
    meta['services'] = [s['service'] for s in services]
    meta['skipped_harness'] = skipped
    meta['unresolved_includes'] = sorted(set(u['include'] for u in (heavy or {}).get('unresolved', [])))
    meta['unresolved_include_sites'] = [u for u in (heavy or {}).get('unresolved', [])][:40]
    meta['patch_targets'] = sorted(patch)                 # 官方解新增 / 修改的檔(只有路徑;值為空)
    meta['stubs'] = list(stubs)                           # verifier 於沙箱 /src 放的空模組墊片
    if heavy:
        meta['heavy'] = collections.OrderedDict([
            ('repo', heavy['repo']), ('commit', heavy['commit']), ('bundle_sha256', heavy['sha256']),
            ('tree_files', heavy['tree_n']), ('external_prefix_stripped', heavy['has_ext']),
            ('selected', [collections.OrderedDict([('path', k), ('from', v[0]), ('bytes', v[1]), ('why', v[2])])
                          for k, v in heavy['selected'].items()])])
    files[C.META_NAME] = C.spec_bytes(meta)
    hidden = sorted(k for k in files if k.startswith('private/'))
    files['task.yaml'] = task_yaml(row, subset, services, budget, hidden)
    return {'reject': None, 'files': files, 'notes': notes, 'budget': budget,
            'public_bytes': pub_bytes, 'public_n': len(public), 'services': services}


def budget_of(ctx, rid, subset):
    b = ctx['budget'].get(rid)
    if isinstance(b, dict) and isinstance(b.get('seconds'), int):
        return b['seconds']
    return BUDGET_DEFAULT[subset]


def rejects_md(rejects):
    L = ['# CVDP agentic / heavy 拒收題留痕', '',
         '靜態拒收(轉錄時 fail-closed;形態不明、資料缺陷或體積):', '']
    groups = collections.OrderedDict()
    for rid, (k, why) in sorted(rejects.items()):
        groups.setdefault(k, []).append((rid, why))
    if not groups:
        L.append('(無)')
    for k, items in groups.items():
        L.append('### %s(%d 題)' % (k, len(items)))
        for rid, why in items:
            L.append('- `%s`:%s' % (rid, why))
        L.append('')
    L += ['動態拒收表(DYNAMIC_REJECT;初步驗證確認官方 harness 在本工具鏈跑不動、整題不產出;',
          '表在 tools/agentbench/cvdp_agentic_transcribe.py,證據 = 初步驗證的 run log):', '']
    if not DYNAMIC_REJECT:
        L.append('(無)')
    for rid, (k, why, ev) in sorted(DYNAMIC_REJECT.items()):
        L.append('- `%s`: %s:%s(證據:%s)' % (rid, k, why, ev))
    L.append('')
    return ('\n'.join(L)).encode('utf-8')


def manifest_txt(produced, rows_by_id):
    L = ['# task\tsubset\tcid\tdifficulty\tservices(kind/sim/top)\tpublic_bytes\tpublic_files\tbudget']
    for rid, info in produced:
        r = rows_by_id[rid]
        sv = ' '.join('%s:%s/%s/%s' % (s['service'], s['kind'], s['sim'], (s.get('top') or '-')) for s in info['services'])
        L.append('%s\t%s\t%s\t%s\t%s\t%d\t%d\t%d' % (rid, info['subset'], r['categories'][0], r['categories'][1],
                                                     sv, info['public_bytes'], info['public_n'], info['budget']))
    return ('\n'.join(L) + '\n').encode('utf-8')


def _rd(p):
    with open(p, 'rb') as f:
        return f.read()


def _rm(p):
    if os.path.isdir(p) and not os.path.islink(p):
        shutil.rmtree(p, ignore_errors=True)
    elif os.path.lexists(p):
        os.unlink(p)


def write_pack(out, files_all, pack_files):
    os.makedirs(out, exist_ok=True)
    for rid, files in files_all.items():
        dst = os.path.join(out, rid)
        have = {}
        if os.path.isdir(dst):
            for root, _d, fs in os.walk(dst):
                for f in fs:
                    p = os.path.join(root, f)
                    have[os.path.relpath(p, dst)] = p
        if set(have) == set(files) and all(_rd(have[k]) == files[k] for k in files):
            continue                                   # 已一致:不動(保留 mtime)
        tmp = os.path.join(out, '.tmp-%s-%d' % (rid, os.getpid()))
        _rm(tmp)
        for k, b in sorted(files.items()):
            p = os.path.join(tmp, k)
            os.makedirs(os.path.dirname(p), exist_ok=True)
            with open(p, 'wb') as f:
                f.write(b)
        _rm(dst)
        os.rename(tmp, dst)
    # pack 目錄 = 產生器輸出的唯一真相:本輪不產出的題目目錄 / 暫存 / 舊檔清除
    keep = set(files_all) | set(pack_files)
    for n in sorted(os.listdir(out)):
        p = os.path.join(out, n)
        if n not in keep:
            _rm(p)
    for k, b in pack_files.items():
        p = os.path.join(out, k)
        if not (os.path.isfile(p) and _rd(p) == b):
            with open(p, 'wb') as f:
                f.write(b)


def check_pack(out, files_all, pack_files):
    bad, want = [], dict(pack_files)
    for rid, files in files_all.items():
        for k, b in files.items():
            want[os.path.join(rid, k)] = b
    have = set()
    for root, _d, fs in os.walk(out):
        for f in fs:
            have.add(os.path.relpath(os.path.join(root, f), out))
    bad += ['缺檔:%s' % r for r in sorted(set(want) - have)]
    bad += ['多出:%s' % r for r in sorted(have - set(want))]
    bad += ['內容不符:%s' % r for r in sorted(set(want) & have) if _rd(os.path.join(out, r)) != want[r]]
    return bad


def main(argv=None):
    ap = argparse.ArgumentParser()
    ap.add_argument('--fixture', required=True)
    ap.add_argument('--out', required=True)
    ap.add_argument('--work', default=os.path.join(REPO, '_builds', 'cvdp-agentic-heavy'))
    # heavy 的 context bundle 在 external submodule(core 只記 pin;契約 docs/external-repos.md §2)
    ap.add_argument('--heavy', default=os.path.join(REPO, 'vendor', 'external', 'cvdp-heavy', C.HEAVY_PUBLIC_DIR))
    ap.add_argument('--check', action='store_true')
    ap.add_argument('--only', help='只處理題號含此前綴的題(除錯用;不能搭配 --check 全量對照)')
    a = ap.parse_args(argv)
    fixture, out = os.path.abspath(a.fixture), os.path.abspath(a.out)
    variant_on_path()
    checks = s0()
    pins = load_pins()
    ctx = {'fixture': fixture, 'pins': pins, 'budget': load_budget(), 'secs': notice_sections(fixture),
           'work': os.path.abspath(a.work), 'heavy': os.path.abspath(a.heavy)}
    rows_by_id, files_all, rejects, produced = {}, collections.OrderedDict(), collections.OrderedDict(), []
    for subset, fn in (('agentic', 'cvdp_v1.1.0_agentic_code_generation_no_commercial.jsonl'),
                       ('heavy', 'cvdp_v1.1.0_agentic_heavy_code_generation_no_commercial.jsonl')):
        path = os.path.join(fixture, fn)
        if sha256_file(path) != pins['files'][fn]['sha256']:
            raise SystemExit('來源快取 sha256 與 pins 不符:%s' % fn)
        with open(path, encoding='utf-8') as f:
            rows = [json.loads(l) for l in f if l.strip()]
        for row in rows:
            rid = row['id']
            if rid in rows_by_id:
                raise SystemExit('題號重複:%s' % rid)
            rows_by_id[rid] = row
            if a.only and a.only not in rid:
                continue
            r = transcribe_row(row, subset, ctx)
            if r['reject']:
                rejects[rid] = r['reject']
                continue
            produced.append((rid, {'subset': subset, 'services': r['services'], 'public_bytes': r['public_bytes'],
                                   'public_n': r['public_n'], 'budget': r['budget']}))
            files_all[rid] = r['files']
    for rid, (k, why, _ev) in DYNAMIC_REJECT.items():
        rejects.setdefault(rid, (k, why))
    pack_files = collections.OrderedDict()
    pack_files['REJECTS.md'] = rejects_md(rejects)
    pack_files['MANIFEST.txt'] = manifest_txt(produced, rows_by_id)
    if a.check:
        bad = check_pack(out, files_all, pack_files)
        if bad:
            print('check FAIL:%d 處不符(前 20)' % len(bad))
            for b in bad[:20]:
                print('  ' + b)
            return 1
        print('check PASS:%d 題、%d 檔 byte-identical(S0 %d 項)' % (
            len(files_all), sum(len(v) for v in files_all.values()) + len(pack_files), len(checks)))
        return 0
    write_pack(out, files_all, pack_files)
    pb = [p[1]['public_bytes'] for p in produced]
    rc = collections.Counter(k for k, _w in rejects.values())
    print('轉錄完成:產出 %d 題(agentic %d / heavy %d)、拒收 %d 題;public/ 合計 %.2f MB'
          '(單題最大 %.2f MB;上限 %d MB);S0 %d 項' % (
              len(produced), sum(1 for p in produced if p[1]['subset'] == 'agentic'),
              sum(1 for p in produced if p[1]['subset'] == 'heavy'), len(rejects), sum(pb) / 1e6,
              (max(pb) if pb else 0) / 1e6, MAX_PUBLIC_BYTES // 1000000, len(checks)))
    print('拒收歸類:%s' % (' '.join('%s=%d' % kv for kv in sorted(rc.items())) or '(無)'))
    return 0


if __name__ == '__main__':
    sys.exit(main())
