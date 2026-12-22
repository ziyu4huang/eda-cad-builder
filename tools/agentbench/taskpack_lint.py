#!/usr/bin/env python3
"""taskpack-lint — taskpack 契約的靜態檢查(整合前的機器把關)。

為什麼需要:子代理(或任何人)在隔離工作樹做完自檢全綠,交回來的 pack 卻可能根本
沒辦法經 tools/agentbench/ab.py 執行 — 實證過的形態:task.yaml 缺 top 欄(ab.py
直接 Traceback)、純數字題名沒加引號被 YAML 讀成 int(組路徑時 TypeError)、
verifier 殼不存在、腳本沒有執行權限、產物含本機絕對路徑。這些都是「不執行就看不
出來、但看一眼就能判定」的契約問題,所以做成靜態檢查,整合前擋下來。

用法:
  tools/taskpack-lint.sh                    # 全部 tools/agentbench/taskpack/*/
  tools/taskpack-lint.sh <題目目錄或 bench 目錄> ...   # 只檢查指定者(可混用)
  環境變數 TP_ROOT 指定 repo 根(預設 = 本檔所在 repo;在隔離工作樹檢查時由
  tools/dispatch.ts 設定)
  環境變數 TP_LINT_PREINTEGRATE=1 = 整合前模式:verifier 殼不存在只列 TODO 不算錯誤
  (子代理不得寫 verifiers/,新 bench 的殼由主 session 整合後安裝;主樹 audit 跑嚴格版)
退出碼:0 = 無錯誤;1 = 有錯誤(逐條列出);2 = 工具自身無法執行(無 yaml)。

檢查項(錯誤 = 整包不可靠,必須修;資訊 = 不擋,只計數):
  E1 task.yaml 可解析;task 為非空**字串**(int = 題名沒加引號)
  E2 verifiers 非空;每個條目有 name / top / dut(ab.py 必填);name 對應
     tools/agentbench/verifiers/<name>.sh 且該檔存在
  E3 tb / srcs 指到的路徑存在於題目目錄;dut 在 solution/ 之下
  E4 validity 非空且每個 glob 在 solution/ 之下
  E5 hidden 指到的路徑存在,且不在 public/ 之下
  E6 budget.seconds 為正整數
  E8 verifier 的 expect(若有)為非空字串且為 POSIX ERE — \\d / \\w / \\s 是 BSD grep 延伸,
     GNU grep -E 不認(2026-12-21 Linux 全測:VerilogEval 310 題 good 解全 FAIL;darwin 全綠)
  E7 task.yaml、NOTICE.md、public/*.md 不含**本機使用者**的絕對路徑(外洩帳號);
     上游原文裡別人的路徑只計數(INFO)— 那是第三方的資料,不是我們的外洩
  I2 磁碟上的 __pycache__ / *.pyc 只計數(未追蹤的執行期暫存;「追蹤了可重建檔」
     由 tools/audit-offline.sh 的 tracked 檔閘把關)— 首版把它當錯誤,對 137 個
     cocotb 跑過的題目誤報
  I1 正控:selftest/ 下有 good* 交付物 = 有正控;沒有 = 「無正控」(只計數 —
     上游不釋出參考解時是預期狀態,但必須在文件寫明驗證只有負控)
首版自己踩的坑(留作範式):E8 把「磁碟上有暫存」當錯誤、E7 把「上游 README 裡
別人的 /home/<作者>/…」當外洩 — 兩者都是沒分清「我們的產物」與「別人的資料 / 執行期
殘留」。檢查規則上線前先對全量跑一次,看誤報再定準。
靜態檢查**不能**取代「走 ab.py 跑一輪」;它只擋契約層的確定性錯誤,便宜、秒級。
"""
import os
import re
import sys

PACK_ROOT_REL = 'tools/agentbench/taskpack'
ERR, INFO_LIMIT = [], 40
ALLOW_MISSING_SHIM = os.environ.get('TP_LINT_PREINTEGRATE') == '1'   # 整合前模式(見 tools/dispatch.ts)
MISSING_SHIM = set()


def repo_root():
    r = os.environ.get('TP_ROOT')
    if r:
        return os.path.abspath(r)
    return os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))


def is_task(d):
    return os.path.isfile(os.path.join(d, 'task.yaml'))


def lint_task(d, yaml):
    rel = os.path.relpath(d, ROOT)
    e = []

    def err(code, msg):
        e.append('%s %s: %s' % (code, rel, msg))

    try:
        with open(os.path.join(d, 'task.yaml'), encoding='utf-8') as f:
            tp = yaml.safe_load(f)
    except Exception as ex:                       # noqa: BLE001 — 任何解析失敗都是 E1
        err('E1', 'task.yaml 無法解析:%s' % str(ex)[:120])
        return e, False, 0, 0
    if not isinstance(tp, dict):
        err('E1', 'task.yaml 不是映射')
        return e, False, 0, 0

    task = tp.get('task')
    if isinstance(task, bool) or not isinstance(task, str) or not task.strip():
        err('E1', 'task 必須是非空字串(得到 %r;純數字題名要加引號)' % (task,))
    else:
        try:
            str(task).encode('ascii')
        except UnicodeEncodeError:
            pass                                  # 非 ASCII 題名不擋(路徑可用)
        if '/' in task or task in ('.', '..'):
            err('E1', 'task 不得含路徑分隔字元:%r' % task)

    b = (tp.get('budget') or {})
    secs = b.get('seconds') if isinstance(b, dict) else None
    if isinstance(secs, bool) or not isinstance(secs, int) or secs <= 0:
        err('E6', 'budget.seconds 必須是正整數(得到 %r)' % (secs,))

    vs = tp.get('verifiers')
    if not isinstance(vs, list) or not vs:
        err('E2', 'verifiers 必須是非空列表')
        vs = []
    for v in vs:
        if not isinstance(v, dict):
            err('E2', 'verifier 條目不是映射')
            continue
        for k in ('name', 'top', 'dut'):
            val = v.get(k)
            if isinstance(val, bool) or not isinstance(val, (str, int)) or not str(val).strip():
                err('E2', 'verifier 條目缺必填欄 %r(ab.py 直接 KeyError)' % k)
        name = str(v.get('name', ''))
        if name and not re.fullmatch(r'[A-Za-z0-9][A-Za-z0-9_.-]*', name):
            err('E2', 'verifier name 含非法字元:%r' % name)
        if name:
            sh = os.path.join(ROOT, 'tools', 'agentbench', 'verifiers', name + '.sh')
            if not os.path.isfile(sh):
                if ALLOW_MISSING_SHIM:
                    # 整合前模式:子代理不得寫 verifiers/,新 bench 的殼由主 session 整合後安裝
                    # → 在這裡只列待辦;主樹的 audit 跑嚴格版,忘了裝會紅
                    MISSING_SHIM.add(name)
                else:
                    err('E2', 'verifier 殼不存在:tools/agentbench/verifiers/%s.sh' % name)
        dut = str(v.get('dut', ''))
        if dut and not dut.startswith('solution/'):
            err('E3', 'dut 必須在 solution/ 之下:%r' % dut)
        # E8 expect 必須是 POSIX ERE:verifier 以 grep -E 判讀,\d / \w / \s 是 BSD grep 的延伸,
        # GNU grep -E 不認 → 只在 Linux 全炸(2026-12-21:VerilogEval 310 題 good 解全 FAIL)
        exp = v.get('expect')
        if exp is not None:
            if not isinstance(exp, str) or not exp.strip():
                err('E8', 'expect 必須是非空字串')
            elif re.search(r'\\[dDwWsS]', exp):
                err('E8', 'expect 含非 POSIX ERE 跳脫(BSD grep 專用;GNU grep -E 不認):%r → 用 [0-9] / [A-Za-z0-9_] / [[:space:]]' % exp)
        for k in ('tb', 'srcs'):
            val = v.get(k)
            if not val:
                continue
            parts = [val] if k == 'tb' else str(val).split()
            for p in parts:
                if p and not os.path.exists(os.path.join(d, p)):
                    err('E3', '%s 指到的路徑不存在:%s' % (k, p))

    val = tp.get('validity')
    if not isinstance(val, list) or not val:
        err('E4', 'validity 必須是非空列表')
        val = []
    for item in val:
        g = item.get('glob') if isinstance(item, dict) else None
        if not isinstance(g, str) or not g.strip():
            err('E4', 'validity 條目必須是 {glob: ...}')
        elif not g.startswith('solution/'):
            err('E4', 'validity glob 必須在 solution/ 之下:%r' % g)

    hid = tp.get('hidden') or []
    for h in (hid if isinstance(hid, list) else []):
        if not isinstance(h, str):
            continue
        if h.startswith('public/'):
            err('E5', 'hidden 不得指向 public/(public 會進 agent 視野):%s' % h)
        elif not os.path.exists(os.path.join(d, h)):
            err('E5', 'hidden 指到的路徑不存在:%s' % h)

    # E7:只擋「本機使用者」的絕對路徑(外洩的是我們這台機器的帳號)。上游原文裡
    # 別人的路徑(例:第三方 README 的 /home/<作者>/…)是他們的資料,只計數不擋。
    import getpass
    me = re.escape(getpass.getuser())
    own_re = re.compile(r'/Users/%s(/|\b)|/home/%s(/|\b)' % (me, me))
    other_re = re.compile(r'/Users/[A-Za-z0-9_.-]+|/home/[a-z][A-Za-z0-9_.-]*/')
    n_other = 0
    docs = [os.path.join(d, 'task.yaml'), os.path.join(d, 'NOTICE.md')]
    pub = os.path.join(d, 'public')
    if os.path.isdir(pub):
        for dp, _dn, fn in os.walk(pub):
            docs += [os.path.join(dp, f) for f in fn if f.endswith('.md')]
    for f in docs:
        if not os.path.isfile(f):
            continue
        try:
            with open(f, encoding='utf-8', errors='replace') as fh:
                t = fh.read()
        except OSError:
            continue
        if own_re.search(t):
            err('E7', '含本機使用者的絕對路徑(%s):%s' % (getpass.getuser(), os.path.relpath(f, d)))
        elif other_re.search(t):
            n_other += 1

    # I2:磁碟上的 __pycache__ / *.pyc(執行期暫存,已 gitignore)— 只計數;
    # 「追蹤了可重建檔」由 tools/audit-offline.sh 的 tracked 檔閘把關
    n_pyc = 0
    for dp, dn, fn in os.walk(d):
        if '__pycache__' in dn:
            n_pyc += 1
            dn.remove('__pycache__')
        n_pyc += sum(1 for f in fn if f.endswith('.pyc'))

    has_good = False
    st = os.path.join(d, 'selftest')
    if os.path.isdir(st):
        has_good = any(n.startswith('good') for n in os.listdir(st))
    return e, has_good, n_other, n_pyc


def main(argv):
    global ROOT
    try:
        import yaml
    except ImportError:
        print('SKIP: taskpack-lint(無 PyYAML — 用 stage python 執行)')
        return 2
    ROOT = repo_root()
    pack_root = os.path.join(ROOT, PACK_ROOT_REL)
    dirs = []
    pr = os.path.join(ROOT, PACK_ROOT_REL)
    default = ([os.path.join(PACK_ROOT_REL, b) for b in sorted(os.listdir(pr))
                if os.path.isdir(os.path.join(pr, b))] if os.path.isdir(pr) else [])
    for a in (argv or default):
        p = a if os.path.isabs(a) else os.path.join(ROOT, a)
        if not os.path.isdir(p):
            print('FAIL taskpack-lint: 目錄不存在:%s' % a)
            return 2
        if is_task(p):
            dirs.append(p)
        else:
            dirs += sorted(os.path.join(p, n) for n in os.listdir(p)
                           if os.path.isdir(os.path.join(p, n)))
    if not dirs:
        print('SKIP: taskpack-lint(無題目目錄)')
        return 0

    n_err = 0
    n_good = n_nogood = n_other = n_pyc = 0
    bench_nogood, bench_other = {}, {}
    for d in dirs:
        if not is_task(d):
            continue                                   # bench 目錄下的 README / MANIFEST 等
        errs, has_good, o, p = lint_task(d, yaml)
        n_err += len(errs)
        n_other += o
        n_pyc += p
        for x in errs[:INFO_LIMIT]:
            ERR.append(x)
        b = os.path.basename(os.path.dirname(d))
        if has_good:
            n_good += 1
        else:
            n_nogood += 1
            bench_nogood[b] = bench_nogood.get(b, 0) + 1
        if o:
            bench_other[b] = bench_other.get(b, 0) + o

    n = n_good + n_nogood
    assert n == sum(1 for d in dirs if is_task(d)), "計數與題目數不符"
    if n_err:
        print('FAIL: taskpack 契約 — %d 個錯誤(%d 題)' % (n_err, n))
        for x in ERR:
            print('  ' + x)
        if n_err > INFO_LIMIT:
            print('  …其餘 %d 條省略' % (n_err - INFO_LIMIT))
        return 1
    if MISSING_SHIM:
        print('TODO: 主 session 整合後要安裝 verifier 殼:%s(主樹 audit 的 taskpack-lint 為嚴格版)'
              % '、'.join(sorted(MISSING_SHIM)))
    def fmt(m):
        return ('[' + '、'.join('%s %d' % kv for kv in sorted(m.items())) + ']') if m else ''
    print('PASS: taskpack 契約(%d 題:E1–E8 零錯誤;有正控 %d、無正控 %d)'
          % (n, n_good, n_nogood) + (' 無正控分佈%s' % fmt(bench_nogood) if bench_nogood else ''))
    if n_other or n_pyc:
        print('INFO: 上游原文含他人路徑的檔 %d 個%s;磁碟上有未追蹤快取的題目目錄 %d 個(追蹤與否由 audit 把關)'
              % (n_other, fmt(bench_other), n_pyc))
    return 0


if __name__ == '__main__':
    sys.exit(main(sys.argv[1:]))
