#!/usr/bin/env python3
"""cvdp_agentic_verifier — CVDP agentic / heavy 官方 harness 的離線執行器(verifier 核心)。

殼 = tools/agentbench/verifiers/cvdp-agentic.sh(以 stage 的 python3 執行本檔);
由 ab.py `_run_verifiers` 以 env 呼叫,每次跑官方 docker-compose 的**一個 service**:
    AB_TB      = taskpack/private/run/svc-<n>.json(service 規格;其絕對路徑反推 taskpack 目錄)
    AB_LOG     = log 檔;cwd = rundir(solution/ 在此);AB_METRIC = metric JSON 路徑(可選)
退出碼:0 = PASS;1 = FAIL(交付或起始狀態不過);2 = HARNESS(量測管線異常,不記分)。
判定行寫 stdout,前綴 PASS / FAIL: / HARNESS。

做法(工具邊界;taskpack 內的官方檔案位元組不動):
    <sb>/src   = private/harness/src 原樣(官方 TB / runner);python 字串字面值內的容器根
                 (/code /src /rundir /tmp)→ 沙箱路徑(tokenize,只動字串字面值);RTL / TB 內帶容器根的
                 字串字面值(``include "/code/x.vh"、$readmemh("/code/x.hex"))同樣改寫;轉錄器標記的
                 stub 模組(import 後未使用、本工具鏈沒有)放空模組墊片 — 三者皆記差異
    <sb>/code  = public/ 起始檔(描述檔除外)+ solution/** 疊合(同名覆蓋、新檔新增);RTL 字串字面值同上
    cwd        = 官方 working_dir(/code/rundir | /rundir);官方未設 → 題目族預設(已記差異)
    env        = 官方 .env 逐值匯出,以容器根起頭的詞 → 沙箱路徑(VERILOG_SOURCES 等)
    指令       = 官方 argv 原樣(pytest 走 `python -m pytest`:variant 無 console script)
                 shell 形 = 官方 `sh -c "<script>"` 內層腳本原樣(容器路徑 → 沙箱)
判定只認官方訊號:
    pytest 形  pytest 退出碼 + cocotb results xml(testcase / failure / error 計數)
    shell 形   vvp 退出碼($fatal → 非 0)+ TB 自印的失敗標記(加嚴:官方 service 的退出碼 = vvp 的,
               部分 TB 失敗時仍 $finish → 退出碼 0;已記差異)
歸因(FAIL = 交付 / 起始狀態的問題;HARNESS = 我們的管線或官方 harness 在本工具鏈跑不動);
判定讀的官方輸出 = 指令 stdout + cocotb runner 寫的 build.log / sim.log(編譯錯誤行只在後者):
    .env 編譯清單缺檔     /code 下 → FAIL(missing-source);/src 下 → HARNESS
    harness import 失敗    ModuleNotFoundError / ImportError / SyntaxError → HARNESS
    工具錯誤行             檔在 <sb>/code → FAIL(compile design)
                           檔在 <sb>/src 且屬語法 / 前處理類 → HARNESS(TB 本身編譯不過)
                           檔在 <sb>/src 且屬 elaboration 類 → FAIL(TB 對 DUT 例化時 port / parameter 不符)
                           無檔 / 根模組找不到 → FAIL(root module / elaboration)
    include 找不到         仍是容器絕對路徑(改寫沒生效)→ HARNESS;include 名在轉錄器的未解析清單
                           (context 樹內也沒有、且非官方 patch 新增)→ HARNESS(closure gap);否則 FAIL
    其餘 rc ≠ 0            有測例失敗 → FAIL;0 測例 → HARNESS(官方 runner 沒跑到測試)
"""
import collections
import importlib.util
import json
import os
import re
import shutil
import subprocess
import sys
import tempfile
import time
import traceback
import xml.etree.ElementTree as ET

HERE = os.path.dirname(os.path.realpath(__file__))
REPO = os.path.dirname(os.path.dirname(HERE))


def _load_common():
    sys.dont_write_bytecode = True      # importlib 載入共用模組會在 tools/agentbench/__pycache__ 落 pyc(可重建檔不入 git)
    p = os.path.join(HERE, 'cvdp_agentic_common.py')
    spec = importlib.util.spec_from_file_location('cvdp_agentic_common', p)
    mod = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(mod)
    return mod


C = _load_common()
LOG_LIMIT = 4 << 20          # log 檔上限(超過留頭 1/4 + 尾 3/4)
EXCERPT_FAIL = 80            # FAIL:log 摘錄官方輸出尾段行數(編譯錯 / assertion 訊號在尾)
EXCERPT_PASS = 25
STALE_HOURS = 6

# 工具錯誤行格式(iverilog 13 / verilator 5.054 實測):
#   iverilog   <檔>:<行>: <訊息>        訊息起於 syntax error / error: / Include file X not found
#   iverilog   :0: error: <訊息>        無檔的 elaboration 錯(例:parameter `W' not found in `top')
#   iverilog   error: <訊息>            無檔(例:Unable to find the root module "top" …)
#   verilator  %Error[-RULE]: <檔>:<行>:<欄>: <訊息>
RE_TOOL_ERR = re.compile(
    r'^(?:(?P<f>\S+?):(?P<n>\d+)(?::(?P<c>\d+))?:\s*(?P<msg>syntax error.*|error\b.*|Include file \S+ not found.*)'
    r'|:0:\s*(?P<rmsg>error\b.*)'
    r'|^error:\s*(?P<rmsg2>\S.*)'
    r'|%Error(?:-[A-Z]+)?:\s*(?P<vf>\S+?):(?P<vn>\d+):\d+:\s*(?P<vmsg>.*))', re.M)
# 「TB 本身在這套工具鏈編譯不過」的訊息類(語法 / 前處理);其餘在 /src 的錯 = elaboration 期
# 對 DUT 介面的錯(port / parameter 不符)= 設計面的問題
RE_SYN_MSG = re.compile(r'syntax error|Include file|Invalid module item|Superfluous|is an invalid|not a valid'
                        r'|[Uu]nsupported|sorry:|not supported|Near|Unexpected|extraneous|Illegal|Cannot|'
                        r'not allowed|constant select|Malformed', re.I)
RE_IMPORT_ERR = re.compile(r'^(?:E\s+)?(?:ModuleNotFoundError|ImportError|SyntaxError):', re.M)   # pytest 以 `E   ` 前綴印例外行
RE_NOMODULE = re.compile(r"No module named '([^']+)'")
RE_FRAME = re.compile(r'^\s*File "([^"]+)", line (\d+)', re.M)
RE_NOCMD = re.compile(r"Command \['([\w+.-]+)'.*returned non-zero exit status (\d+)")
# shell 形的失敗標記:TB 自印的失敗訊息 / $error 的輸出(vvp 印成 `ERROR: <檔>:<行>: …`)/ 總結行的 FAILED。
# 只在 vvp rc=0 時用來加嚴:TB 印了失敗卻以 $finish 收尾(enso_0003 的 tb_test 即如此)→ 官方若只看退出碼會誤判 PASS
RE_SHELL_FAIL = re.compile(r'TEST\s+FAILED|ASSERT\s*FAIL|\[ERROR\]|^ERROR:|\bFAILED\b|\bFAIL!|Test failed', re.M)
RE_SHELL_NOMODULE = re.compile(r"These modules were missing:\n((?:\s+\S+ referenced \d+ times\.\n?)+)")
RE_EXC = re.compile(r'^(\w+(?:Error|Exception|Failure|Exit)):\s*(.{0,100})$', re.M)
RE_PYSUM = re.compile(r'^=+ (.*?) in [\d.]+s.*=+$', re.M)           # pytest 總結行
RE_PYCNT = re.compile(r'(\d+) (failed|passed|error|errors|skipped|xfailed|xpassed|deselected)\b')
RE_PY_NORUN = re.compile(r'^no tests ran in|^ERROR collecting |^ImportError while importing test module|^!!!! .*interrupted', re.M)
RE_COVERAGE = re.compile(r'Coverage collection requested but coverage module not available')


def find_stage():
    st = os.environ.get('AB_STAGE_ROOT') or os.path.join(REPO, 'output', 'stage')
    return st if os.path.isfile(os.path.join(st, 'bin', 'python3')) else None


def find_variant():
    """cocotb 2.0.1 variant:_variants/cocotb2。worktree 沒有共用 symlink 時退回 git 共用目錄
    所在的主 repo(只讀);再找不到 = HARNESS(主 session 在 worktree 補 `_variants` symlink)。"""
    for c in (os.environ.get('COCOTB2_VARIANT'), os.path.join(REPO, '_variants', 'cocotb2')):
        if c and os.path.isdir(os.path.join(c, 'cocotb_tools')):
            return os.path.abspath(c)
    try:
        cd = subprocess.run(['git', '-C', REPO, 'rev-parse', '--git-common-dir'],
                            capture_output=True, text=True, timeout=10).stdout.strip()
        if cd:
            main = os.path.dirname(os.path.abspath(os.path.join(REPO, cd)))   # <主 repo>/.git → <主 repo>
            c = os.path.join(main, '_variants', 'cocotb2')
            if os.path.isdir(os.path.join(c, 'cocotb_tools')):
                return c
    except (OSError, subprocess.SubprocessError):
        pass
    return None


def clean_stale():
    """前次被 SIGKILL(預算逾時)留下的沙箱:只清自己前綴且逾時的目錄。"""
    t, now = tempfile.gettempdir(), time.time()
    try:
        for n in os.listdir(t):
            p = os.path.join(t, n)
            if (n.startswith('cvdpag-') and os.path.isdir(p) and not os.path.islink(p)
                    and now - os.path.getmtime(p) > STALE_HOURS * 3600):
                shutil.rmtree(p, ignore_errors=True)
    except OSError:
        pass


def copy_tree(src, dst, skip=()):
    """一般檔案才複製(mode 固定 0644;不吃 symlink / 唯讀 bit)。回檔數。"""
    n = 0
    for root, dirs, files in os.walk(src):
        dirs.sort()
        rel_root = os.path.relpath(root, src)
        os.makedirs(dst if rel_root == '.' else os.path.join(dst, rel_root), exist_ok=True)
        for f in sorted(files):
            s = os.path.join(root, f)
            if os.path.islink(s):
                continue
            rel = f if rel_root == '.' else os.path.join(rel_root, f)
            if rel in skip:
                continue
            d = os.path.join(dst, rel)
            shutil.copyfile(s, d)
            os.chmod(d, 0o644)
            n += 1
    return n


def overlay(src_root, dst_root):
    """solution/** 疊合到 /code:同名覆蓋(先刪舊檔)、新檔新增。回 (覆蓋數, 新增數)。"""
    over = new = 0
    for root, _dirs, files in os.walk(src_root):
        for f in sorted(files):
            s = os.path.join(root, f)
            if os.path.islink(s):
                continue
            d = os.path.join(dst_root, os.path.relpath(s, src_root))
            os.makedirs(os.path.dirname(d), exist_ok=True)
            if os.path.lexists(d):
                os.unlink(d)
                over += 1
            else:
                new += 1
            shutil.copyfile(s, d)
            os.chmod(d, 0o644)
    return over, new


def tail_head(text, limit):
    if len(text) <= limit:
        return text
    h, t = limit // 4, limit - limit // 4
    return text[:h] + '\n…(中略 %d 字元)…\n' % (len(text) - h - t) + text[-t:]


def one_line(s):
    return re.sub(r'\s+', ' ', s).strip()


def rel_sandbox(p, sb):
    return os.path.relpath(p, sb)


def error_files(out, sb, cwd):
    """工具錯誤行歸因 → dict(design / harness / gap / incs / rootless)。

    design   = 設計面的編譯 / elaboration 錯:<sb>/code 下的檔,以及 /src 檔內「elaboration 期」的錯
               (TB / wrapper 對 DUT 例化時 port / parameter 不符 = 被測設計的介面問題)
    harness  = TB 本身在這套工具鏈編譯不過:/src 檔內的語法 / 前處理錯,或沙箱外的檔
    rootless = 無檔的 elaboration 錯的訊息(根模組找不到、`parameter X not found in Y`)
    gap      = /code 檔 include 的仍是容器絕對路徑(邊界改寫沒生效)= 管線缺口
    incs     = /code 檔 include 不到的 (檔, 行, include 名)(對照轉錄器的未解析清單)
    相對路徑的錯誤行(shell 形 `cd /code && iverilog rtl/x.v`)以 cwd 解析。
    """
    r = {'design': [], 'harness': [], 'gap': [], 'incs': [], 'rootless': []}
    for m in RE_TOOL_ERR.finditer(out):
        f = m.group('f') or m.group('vf') or ''
        ln = m.group('n') or m.group('vn') or '0'
        msg = m.group('msg') or m.group('rmsg') or m.group('rmsg2') or m.group('vmsg') or ''
        if not f:
            r['rootless'].append(one_line(msg)[:110])
            continue
        if not f.startswith('/'):
            f = os.path.normpath(os.path.join(cwd, f))
        if not f.startswith(sb + '/'):
            r['harness'].append(f + ':' + ln)
            continue
        rel = os.path.relpath(f, sb)
        inc = re.search(r'Include file (\S+) not found', msg)
        if rel.startswith('code/'):
            if inc and C._ROOT_RE.match(inc.group(1)):
                r['gap'].append('%s:%s→%s' % (rel[5:], ln, inc.group(1)))
            elif inc:
                r['incs'].append((rel[5:], ln, inc.group(1)))
            else:
                r['design'].append(rel[5:] + ':' + ln)
        elif RE_SYN_MSG.search(msg):
            r['harness'].append(rel + ':' + ln)
        else:
            r['design'].append(rel + ':' + ln)
    for k in ('design', 'harness', 'gap', 'rootless'):
        r[k] = sorted(set(r[k]))
    return r


class Verdict(object):
    def __init__(self):
        self.kind = None          # PASS | FAIL | HARNESS
        self.why = []
        self.tests = self.fails = self.errors = None
        self.wall = 0.0
        self.raw = ''

    def line(self, tag):
        if self.kind == 'PASS':
            return 'PASS %s %s wall=%.1fs' % (C.VERIFIER, tag, self.wall)
        if self.kind == 'FAIL':
            return 'FAIL: %s %s %s' % (C.VERIFIER, tag, '; '.join(self.why) or 'tests failed')
        return 'HARNESS %s %s %s' % (C.VERIFIER, tag, '; '.join(self.why) or 'unknown')


def _inc_key(name):
    """include 名正規化(同轉錄器 select_heavy:去引號、去 /code/ 前綴)。"""
    name = name.strip('"\'')
    return name[len('/code/'):] if name.startswith('/code/') else name


def import_error_site(out, sb):
    """import / 語法錯的發生點(例外行上方最近的 `File "…", line N`):'design' = 交付 / 起始檔內,
    'harness' = 其他(官方 harness、函式庫、或 traceback 被 pytest 隱藏而不可考)。"""
    sites = []
    for m in RE_IMPORT_ERR.finditer(out):
        fr = list(RE_FRAME.finditer(out, max(0, m.start() - 600), m.start()))
        sites.append(fr[-1].group(1) if fr else '')
    if any(s.startswith(sb + '/code/') for s in sites):
        return 'design'
    return 'harness'


def pytest_counts(out):
    """pytest 總結行的計數(no results.xml 時的測例數來源)。"""
    c = collections.Counter()
    for body in RE_PYSUM.findall(out)[-1:]:
        for n, k in RE_PYCNT.findall(body):
            c['errors' if k in ('error', 'errors') else k] += int(n)
    return c


def last_sim_line(out):
    """最後一份 sim.log 的末行(模擬器有沒有進到 cocotb 的線索;只供診斷,不改判定)。"""
    parts = re.split(r'^---- tool log: (\S+) ----$', out, flags=re.M)
    last = ''
    for i in range(1, len(parts) - 1, 2):
        if parts[i].endswith('sim.log'):
            lines = [ln for ln in parts[i + 1].split('\n') if ln.strip()]
            last = one_line(lines[-1])[:140] if lines else '(空)'
    return last


def judge_pytest(v, rc, out, sb, cwd, missing_design, missing_harness, res_files, unresolved_inc, patch_targets):
    tests = fails = errors = 0
    for f in res_files:
        try:
            root = ET.parse(f).getroot()
        except (ET.ParseError, OSError):
            continue
        tests += len(root.findall('.//testcase'))
        fails += len(root.findall('.//testcase/failure'))
        errors += len(root.findall('.//testcase/error'))
    v.tests, v.fails, v.errors = tests, fails, errors
    if rc == 0:
        v.kind = 'PASS'
        return
    if missing_harness:
        v.kind, v.why = 'HARNESS', ['官方 harness 的 /src 來源檔不在 private/harness/src:%s'
                                    % ' '.join(missing_harness)]
        return
    if missing_design:
        v.kind, v.why = 'FAIL', ['missing-source(官方編譯清單的檔不在交付亦不在起始檔):%s'
                                 % ' '.join(missing_design)]
        return
    if RE_COVERAGE.search(out):
        v.kind, v.why = 'HARNESS', ['官方要求收覆蓋率(COVERAGE=true),本工具鏈沒有 coverage 模組']
        return
    if RE_IMPORT_ERR.search(out):
        nm = RE_NOMODULE.search(out)
        site = import_error_site(out, sb)
        if site == 'design':
            v.kind, v.why = 'FAIL', ['交付 / 起始檔內的 python 匯入或語法錯:%s%s' % (
                one_line(RE_IMPORT_ERR.search(out).group(0)),
                ' (No module named %r)' % nm.group(1) if nm else '')]
            return
        v.kind, v.why = 'HARNESS', ['harness import 失敗:%s%s' % (
            one_line(RE_IMPORT_ERR.search(out).group(0)),
            ' (No module named %r)' % nm.group(1) if nm else '')]
        return
    e = error_files(out, sb, cwd)
    # 起始檔 include 不到、且該 include 名在轉錄器的未解析清單(context 樹內也沒有)= 我們的 include
    # 閉包可能漏檔 → 不記分(closure gap);該檔屬官方 patch 新增(agent 要自己生)者不算
    uns = set(_inc_key(u) for u in unresolved_inc)
    tgt = set(_inc_key(t) for t in patch_targets)
    cgap = ['%s:%s→%s' % i for i in e['incs']
            if _inc_key(i[2]) in uns and _inc_key(i[2]) not in tgt
            and os.path.basename(_inc_key(i[2])) not in set(os.path.basename(t) for t in tgt)]
    if e['gap'] or cgap:
        v.kind, v.why = 'HARNESS', ['closure gap(容器絕對路徑 include 未改寫 / 起始檔的 include 不在 context 樹):%s'
                                    % ' '.join((e['gap'] + cgap)[:4])]
        return
    if e['harness']:
        v.kind, v.why = 'HARNESS', ['官方 harness 檔在本工具鏈編譯不過:%s' % ' '.join(e['harness'][:6])]
        return
    if e['design'] or e['rootless']:
        v.why = ['compile(design):%s' % (' '.join(e['design'][:6]) or ' ; '.join(e['rootless'][:3]))]
        v.kind = 'FAIL'
        return
    if tests == 0:
        # 無 results.xml(cocotb 沒產出:build 期就失敗、或模擬器沒進到 cocotb)→ 以 pytest 自身計數為準
        c = pytest_counts(out)
        ran = c['passed'] + c['failed'] + c['errors']
        if ran:
            v.tests, v.fails, v.errors = ran, c['failed'], c['errors']
            v.kind, v.why = 'FAIL', ['tests failed(pytest rc=%d;pytest 計數 passed %d failed %d error %d;'
                                     '無 cocotb results.xml;sim.log 末行:%s)'
                                     % (rc, c['passed'], c['failed'], c['errors'], last_sim_line(out) or '-')]
            return
        m = RE_NOCMD.search(out)
        nr = RE_PY_NORUN.search(out)
        v.kind, v.why = 'HARNESS', ['官方 runner 沒有執行到任何測例(pytest rc=%d%s%s)' % (
            rc, '; build 指令 %s rc=%s' % (m.group(1), m.group(2)) if m else '',
            '; ' + one_line(nr.group(0))[:60] if nr else '')]
        return
    v.kind, v.why = 'FAIL', ['tests failed(pytest rc=%d;cocotb 測例 %d:failure %d error %d)'
                             % (rc, tests, fails, errors)]


def judge_shell(v, rc, out, sb, cwd):
    if rc == 0 and not RE_SHELL_FAIL.search(out):
        v.kind = 'PASS'
        return
    e = error_files(out, sb, cwd)
    miss = sorted(set(m.group(1) for m in re.finditer(r'^(\S+): No such file or directory', out, re.M)))
    if miss:
        des = [os.path.relpath(m, sb + '/code') if m.startswith(sb + '/code/') else m for m in miss
               if m.startswith(sb + '/code/')]
        if des:
            v.kind, v.why = 'FAIL', ['missing-source(官方編譯清單的檔不在交付亦不在起始檔):%s' % ' '.join(des[:6])]
            return
        v.kind, v.why = 'HARNESS', ['官方 harness 的 /src 來源檔不在 private/harness/src:%s' % ' '.join(miss[:4])]
        return
    if e['gap']:
        v.kind, v.why = 'HARNESS', ['closure gap(容器絕對路徑 include 未改寫):%s' % ' '.join(e['gap'][:4])]
        return
    if e['harness']:
        v.kind, v.why = 'HARNESS', ['官方 harness TB 在本工具鏈編譯不過:%s' % ' '.join(e['harness'][:6])]
        return
    if e['design'] or e['rootless']:
        v.kind, v.why = 'FAIL', ['compile(design):%s' % (' '.join(e['design'][:6]) or ' ; '.join(e['rootless'][:3]))]
        return
    mm = RE_SHELL_NOMODULE.search(out)
    if mm:
        v.kind, v.why = 'FAIL', ['compile(design):未定義模組 %s' % one_line(mm.group(1))[:120]]
        return
    if rc == 127:
        v.kind, v.why = 'HARNESS', ['官方指令引用的工具不在 PATH(rc=127)']
        return
    if rc != 0:
        v.kind, v.why = 'FAIL', ['vvp / 編譯階段 rc=%d(TB $fatal 或執行期錯)' % rc]
        return
    m = RE_SHELL_FAIL.search(out)
    v.kind, v.why = 'FAIL', ['TB 自印失敗標記 %r(vvp rc=0;加嚴判定 — 只看退出碼會漏判;已記差異)'
                             % m.group(0)[:40]]


def rewrite_script(script, sb):
    return re.sub(r'(?<![\w.:\-/])/(?:code|src|rundir|tmp)(?:/[\w.\-/@+]+)*',
                  lambda m: C.rewrite_path(m.group(0), sb), script)


def rewrite_rtl_dir(root, sb, say, label):
    """root 下 RTL / TB 檔(沙箱副本)內帶容器根的字串字面值 → 沙箱路徑。回改寫處數。"""
    hits = []
    for r, _d, files in os.walk(root):
        for f in sorted(files):
            if not f.endswith(C.RTL_EXTS):
                continue
            p = os.path.join(r, f)
            try:
                with open(p, encoding='utf-8', errors='surrogateescape') as fh:
                    txt = fh.read()
            except OSError:
                continue
            if '"/' not in txt:
                continue
            new, h = C.rewrite_rtl_text(txt, sb)
            if h:
                with open(p, 'w', encoding='utf-8', errors='surrogateescape') as fh:
                    fh.write(new)
                hits.extend('%s:%s→/%s' % (os.path.relpath(p, root), o, n[len(sb):].lstrip('/')) for o, n in h)
    if hits:
        say('cvdp-agentic: %s 的 RTL 字串字面值容器根 → 沙箱路徑(已記差異):%s' % (label, ' '.join(hits[:8])))
    return len(hits)


def place_stubs(src, stubs, say):
    """轉錄器標記的 stub(import 從未使用、且本工具鏈找不到的模組)→ 在匯入它的 harness .py 同目錄
    放空模組墊片(已記差異;官方容器內該模組存在於 image 或 /src,內容不可考)。回放置清單。"""
    placed = []
    for name in stubs:
        rx = re.compile(r'^\s*(?:import\s+%s\b|from\s+%s\b)' % (re.escape(name), re.escape(name)), re.M)
        for r, _d, files in os.walk(src):
            if not any(f.endswith('.py') for f in files):
                continue
            if any(rx.search(open(os.path.join(r, f), errors='replace').read()) for f in files if f.endswith('.py')):
                dst = os.path.join(r, name + '.py')
                if not os.path.exists(dst):
                    open(dst, 'w').close()
                    placed.append(os.path.relpath(dst, src))
    if placed:
        say('cvdp-agentic: 官方 harness 匯入但未使用、本工具鏈沒有的模組 → 沙箱 /src 放空模組墊片(已記差異):%s'
            % ' '.join(placed))
    return placed


def execute(spec, tp, rundir, say):
    """組沙箱、跑官方 service。回 Verdict;沙箱路徑存在 v.sb(呼叫端負責清)。"""
    v = Verdict()
    v.kind, v.sb = 'HARNESS', None
    stage, var = find_stage(), find_variant()
    if not stage:
        v.why = ['找不到 stage python(output/stage/bin/python3)']
        return v
    if not var:
        v.why = ['找不到 cocotb 2.0.1 variant(_variants/cocotb2;worktree 需 symlink 或設 COCOTB2_VARIANT)']
        return v
    py = os.path.join(stage, 'bin', 'python3')
    sb = os.path.realpath(tempfile.mkdtemp(prefix='cvdpag-'))   # 正規化:工具輸出的路徑才對得上
    v.sb = sb
    code, src = os.path.join(sb, 'code'), os.path.join(sb, 'src')
    for d in ('code/rundir', 'rundir/harness/.cache', 'code/rundir/.cache', 'tmp/.cache'):
        os.makedirs(os.path.join(sb, d), exist_ok=True)
    try:
        with open(os.path.join(tp, C.META_NAME)) as fh:
            meta = json.load(fh)
    except (OSError, ValueError):
        meta = {}
    unresolved = list(meta.get('unresolved_includes') or [])
    patch_targets = list(meta.get('patch_targets') or [])
    # /src:官方 harness 原樣;python 字串字面值內的容器根 → 沙箱路徑(白名單外 = fail-closed)
    nsrc = copy_tree(os.path.join(tp, C.HARNESS_DIR, 'src'), src)
    rewrites, residual = [], []
    for root, _d, files in os.walk(src):
        for f in sorted(files):
            if not f.endswith('.py'):
                continue
            p = os.path.join(root, f)
            with open(p, encoding='utf-8', errors='surrogateescape') as fh:
                txt = fh.read()
            new, hits, other = C.rewrite_literal_text(txt, sb)
            if hits:
                with open(p, 'w', encoding='utf-8', errors='surrogateescape') as fh:
                    fh.write(new)
                rewrites.extend(hits)
            residual.extend('%s:%s' % (os.path.relpath(p, src), o) for o in other)
    nrtl_src = rewrite_rtl_dir(src, sb, say, '/src(TB)')
    place_stubs(src, meta.get('stubs') or [], say)
    say('cvdp-agentic: service=%s kind=%s sim=%s top=%s' % (spec['service'], spec['kind'], spec['sim'], spec.get('top') or '-'))
    say('cvdp-agentic: /src = private/harness/src 原樣 %d 檔(/code = public 起始檔 + solution 疊合)' % nsrc)
    if rewrites:
        say('cvdp-agentic: harness 字串字面值的容器根 → 沙箱路徑(已記差異):%s' % ' '.join(
            '%s→/%s@L%d' % (o, n[len(sb):].lstrip('/'), ln) for ln, o, n in rewrites[:8]))
    if residual:
        v.why = ['harness 含白名單外的容器絕對路徑(fail-closed):%s' % ' '.join(residual[:6])]
        return v
    # /code:public 起始檔(描述檔除外)+ solution 疊合
    pub = os.path.join(tp, 'public')
    npub = copy_tree(pub, code, skip=(C.DESC_NAME,)) if os.path.isdir(pub) else 0
    over = new = 0
    if os.path.isdir(os.path.join(rundir, 'solution')):
        over, new = overlay(os.path.join(rundir, 'solution'), code)
    nrtl_code = rewrite_rtl_dir(code, sb, say, '/code(起始檔 + 交付)')
    say('cvdp-agentic: /code 起始檔 %d;交付覆蓋 %d / 新增 %d' % (npub, over, new))
    # env:白名單繼承 + 官方 .env 逐值(容器根 → 沙箱)
    env = {k: os.environ[k] for k in ('HOME', 'USER', 'LOGNAME', 'LANG', 'LC_ALL', 'LC_CTYPE') if os.environ.get(k)}
    env['PATH'] = os.path.join(stage, 'bin') + os.pathsep + os.defpath
    env['TMPDIR'] = os.path.join(sb, 'tmp')
    env['PYTHONDONTWRITEBYTECODE'] = '1'
    env['PYTHONNOUSERSITE'] = '1'
    env['PYGPI_PYTHON_BIN'] = py
    libpy = None
    for n in ('libpython3.12.dylib', 'libpython3.12.so.1.0'):
        if os.path.isfile(os.path.join(stage, 'lib', n)):
            libpy = n
    if libpy:
        env['LIBPYTHON_LOC'] = os.path.join(stage, 'lib', libpy)
        if libpy.endswith('.so.1.0'):
            env['LD_LIBRARY_PATH'] = os.path.join(stage, 'lib')
    if os.environ.get('CXX'):
        env['CXX'] = os.environ['CXX']
    for k, val in (spec.get('env') or {}).items():
        env[k] = C.rewrite_env_value(k, val, sb)
    # 官方 .env 的 COVERAGE=False:官方 runner 以 == "True" 判定(語意 = 不收覆蓋率);cocotb 2.0.1
    # 對任何非空值都要求 coverage 模組 → 假值不設進沙箱(已記差異;真值照設,缺模組時判 HARNESS)
    cov = env.get('COVERAGE')
    if cov is not None and cov.strip().lower() not in ('true', '1', 'yes', 'on'):
        del env['COVERAGE']
        say('cvdp-agentic: 官方 .env 的 COVERAGE=%s → 沙箱不設(官方 runner 以 == "True" 判定 = 不收覆蓋率;'
            'cocotb 2.0.1 對任何非空值都要求 coverage 模組;已記差異)' % cov)
    missing_design, missing_harness = [], []
    for tok in (env.get('VERILOG_SOURCES') or '').split():
        if tok.startswith(code + '/'):
            if not os.path.isfile(tok):
                missing_design.append(os.path.relpath(tok, code))
        elif not os.path.isfile(tok):
            missing_harness.append(tok[len(sb):] if tok.startswith(sb + '/') else tok)
    for tok in (env.get('VERILOG_INCLUDE_DIRS') or '').split():
        if not os.path.isdir(tok):
            say('cvdp-agentic: VERILOG_INCLUDE_DIRS 目錄不存在(供查):%s' % (tok[len(sb):] if tok.startswith(sb) else tok))
    say('cvdp-agentic: VERILOG_SOURCES 缺檔 → /code:%s /src:%s' % (' '.join(missing_design) or '-', ' '.join(missing_harness) or '-'))
    # cwd:官方 working_dir;未設 = image 預設(不可考)→ 題目族預設
    wd = spec.get('working_dir')
    if wd:
        cwd = C.rewrite_path(wd, sb)
    else:
        cwd = os.path.join(sb, 'rundir') if spec.get('subset') == 'heavy' else os.path.join(sb, 'code', 'rundir')
        say('cvdp-agentic: 官方未設 working_dir(image 預設不可考)→ 以 %s 代(已記差異)' % rel_sandbox(cwd, sb))
    os.makedirs(cwd, exist_ok=True)
    # 指令:官方 argv / 內層腳本原樣(容器路徑 → 沙箱)
    if spec['kind'] == 'pytest':
        argv = C.rewrite_argv(spec['argv'], sb)
        cmd = [py, '-m', 'pytest'] + argv[1:]
        pp = [var] + ([env['PYTHONPATH']] if env.get('PYTHONPATH') else [])
        env['PYTHONPATH'] = os.pathsep.join(pp)
        say('cvdp-agentic: cmd: python3 -m pytest %s' % one_line(' '.join(argv[1:]).replace(sb + '/', '/')))
    else:
        cmd = ['sh', '-c', rewrite_script(spec['script'], sb)]
        say('cvdp-agentic: cmd: sh -c %s' % one_line(spec['script']).replace(sb + '/', '/'))
    t0 = time.time()
    try:
        pr = subprocess.run(cmd, cwd=cwd, env=env, stdout=subprocess.PIPE, stderr=subprocess.STDOUT)
        rc, out = pr.returncode, pr.stdout.decode('utf-8', 'replace')
    except OSError as e:
        v.why = ['無法啟動官方指令:%s' % e]
        return v
    v.wall, v.rc = time.time() - t0, rc
    v.raw = out + tool_logs(sb)
    res_files = []
    for root, _d, files in os.walk(sb):
        for f in files:
            if f == 'results.xml' or f.endswith('.result.xml'):
                res_files.append(os.path.join(root, f))
    res_files.sort(key=os.path.getmtime)
    say('cvdp-agentic: 官方指令 rc=%d wall=%.1fs results.xml=%d' % (rc, v.wall, len(res_files)))
    # 判定吃「官方輸出 + 工具 log(build.log / sim.log)」:cocotb runner 的編譯錯誤行只在後者
    if spec['kind'] == 'pytest':
        judge_pytest(v, rc, v.raw, sb, cwd, missing_design, missing_harness, res_files, unresolved, patch_targets)
    else:
        judge_shell(v, rc, v.raw, sb, cwd)
    return v


TOOL_LOG_MAX = 200 * 1024


def tool_logs(sb):
    """cocotb runner 把編譯 / 模擬器輸出寫進 build.log / sim.log(log_file),不出現在 pytest 的輸出 —
    併進官方輸出(沙箱退出即刪,不留就沒有編譯錯誤行可歸因)。"""
    parts = []
    for root, _d, files in os.walk(sb):
        if '/src/' in root + '/' and root.startswith(sb + '/src'):
            continue
        for f in sorted(files):
            if f.endswith('.log') and f != 'coverage.log':
                p = os.path.join(root, f)
                try:
                    if os.path.getsize(p) > TOOL_LOG_MAX:
                        continue
                    with open(p, errors='replace') as fh:
                        txt = fh.read()
                except OSError:
                    continue
                parts.append('---- tool log: %s ----\n%s' % (os.path.relpath(p, sb), txt))
    return ('\n' + '\n'.join(parts)) if parts else ''


def exception_summary(out):
    types = {}
    for m in RE_EXC.finditer(out):
        types[m.group(1)] = types.get(m.group(1), 0) + 1
    if not types:
        return None
    return 'cvdp-agentic: 例外型別統計(歸因線索,不改判定):%s' % ' '.join(
        '%s×%d' % kv for kv in sorted(types.items()))


def dump_raw(rundir, idx, raw):
    """官方輸出全文 → run dir 的 log-cvdp-agentic.raw-<n>.txt(回相對路徑;寫不進 = 說明)。"""
    if not raw:
        return '(無輸出)'
    p = os.path.join(rundir, 'log-%s.raw-%s.txt' % (C.VERIFIER, idx))
    try:
        with open(p, 'w', errors='replace') as fh:
            fh.write(tail_head(raw, LOG_LIMIT))
        return os.path.basename(p)
    except OSError:
        return '(run dir 無法寫入)'


def main():
    spec_f = os.environ.get('AB_TB')
    log = os.environ.get('AB_LOG')
    rundir = os.getcwd()
    clean_stale()
    lines = []

    def say(s):
        lines.append(s)
    if not spec_f or not os.path.isfile(spec_f):
        print('HARNESS %s AB_TB 不是 service 規格檔:%r' % (C.VERIFIER, spec_f))
        return 2
    tp = os.path.abspath(os.path.join(os.path.dirname(spec_f), '..', '..'))
    spec = json.load(open(spec_f))
    idx = re.sub(r'\D', '', os.path.basename(spec_f)) or '0'
    tag = 'svc=%s name=%s' % (idx, spec.get('service'))
    sb = None
    try:
        v = execute(spec, tp, rundir, say)
        sb = v.sb
        rawf = dump_raw(rundir, idx, v.raw)
        if v.kind != 'PASS':
            ex = exception_summary(v.raw)
            if ex:
                say(ex)
        lines.append(v.line(tag))
    except Exception as e:                       # 管線自身例外 = HARNESS,不得記成分數
        v = Verdict()
        v.kind, v.why = 'HARNESS', ['verifier 例外 %s: %s' % (type(e).__name__, e)]
        say('cvdp-agentic: verifier traceback → %s' % dump_raw(rundir, idx + '-traceback', traceback.format_exc()))
        lines.append(v.line(tag))
    # AB_LOG:自印行 + 官方輸出摘錄。HARNESS 時不放摘錄(工具的編譯錯誤行會讓 ab.py 把它
    # 歸成 compile-error,蓋掉 harness-error 的語義;全文在 raw 檔)
    body = list(lines)
    if v.kind != 'HARNESS' and v.raw:
        n = EXCERPT_PASS if v.kind == 'PASS' else EXCERPT_FAIL
        body.append('-' * 60 + ' 官方輸出摘錄(尾 %d 行;全文 = run dir 的 %s)' % (n, rawf))
        body.extend(v.raw.splitlines()[-n:])
    else:
        body.insert(len(body) - 1, 'cvdp-agentic: 官方輸出全文 = run dir 的 %s' % rawf if rawf.startswith('log-')
                    else 'cvdp-agentic: 官方指令未執行(無輸出)')
    if log:
        try:
            with open(log, 'w', errors='replace') as fh:
                fh.write(tail_head('\n'.join(body) + '\n', LOG_LIMIT))
        except OSError:
            pass
    if os.environ.get('AB_METRIC') and v.tests is not None:
        try:
            with open(os.environ['AB_METRIC'], 'w') as fh:
                json.dump({'value': (v.tests - v.fails - v.errors) / float(v.tests) if v.tests else 0.0,
                           'unit': 'test-pass-fraction', 'higher_is_better': True,
                           'detail': {'tests': v.tests, 'failures': v.fails, 'errors': v.errors,
                                      'pytest_rc': v.rc, 'wall': round(v.wall, 2)}}, fh)
        except OSError:
            pass
    for ln in lines:
        print(ln, flush=True)
    if sb:
        shutil.rmtree(sb, ignore_errors=True)
    return {'PASS': 0, 'FAIL': 1}.get(v.kind, 2)


if __name__ == '__main__':
    sys.exit(main())
