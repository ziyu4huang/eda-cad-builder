#!/usr/bin/env python3
"""rtlbenchls_fixture.py — RTL-BenchLS fixture 的三個步驟(由 tools/make_rtlbenchls_fixture.sh 呼叫):

  fetch   依上游 git pin 抓 repo(碼 + 目錄)、依 benchmark/dataset-lock.json 抓 HF shard
          (逐檔驗 sha256;已存在且 sha 相符即略過)。**只在有網路的機器跑**(鐵則 1 的例外清單)。
  restore 還原成完整樹(_builds/rtlbenchls-restore/;不進 git)。
  prune   以「官方評分器實際讀到的檔」為準,把 tools/agentbench/rtlbenchls_select.json 的每一題
          在完整樹上跑官方 staging(positive / negative / submission),記錄被讀取的檔,
          連同評分器程式碼一起複製到 vendor/src/rtlbenchls-fixture/。--check = 重算並逐位元組對照。

為什麼用「記錄實際讀取」而不是自己解析引用圖:套件內部經 artifacts.verify_asset /
safe_path 解析資產,引用形態有一整套(backend files、controls、retained scripts、payload
files、formal_support…),自己重寫解析器一定漏;直接呼叫上游的解析器、記下它回傳的路徑,
就不會漏,也不會多。
"""
import argparse
import concurrent.futures
import hashlib
import json
import os
import shutil
import subprocess
import sys
import tarfile
from pathlib import Path

REPO = os.path.abspath(os.path.join(os.path.dirname(__file__), '..', '..'))
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import rtlbenchls_verifier as V      # 追蹤啟動器(TRACE_PY)與評分流程與 verifier 共用同一份
SELECT = os.path.join(REPO, 'tools', 'agentbench', 'rtlbenchls_select.json')
CACHE = os.path.join(REPO, 'vendor', 'tarballs', 'rtlbenchls')          # gitignored 下載快取
RESTORE = os.path.join(REPO, '_builds', 'rtlbenchls-restore', 'work')   # 完整樹(gitignored)
FIXTURE = os.path.join(REPO, 'vendor', 'src', 'rtlbenchls-fixture')
HF = 'https://huggingface.co/datasets/{ds}/resolve/main/{path}'
JOBS = 6

# 評分器 / 物化器執行期會讀的程式碼與資料(整棵複製的部分)
CODE_GLOBS = ('benchmark/evaluation/*.py', 'benchmark/*.py', 'benchmark/workflow/README.md',
              'LICENSE', 'README.md', 'REUSE.toml')


def log(msg):
    print('[rtlbenchls-fixture] %s' % msg, flush=True)


def sha256(path):
    h = hashlib.sha256()
    with open(path, 'rb') as f:
        for c in iter(lambda: f.read(1 << 20), b''):
            h.update(c)
    return h.hexdigest()


def sel():
    with open(SELECT, encoding='utf-8') as f:
        return json.load(f)


def git_snapshot(url, commit):
    """repo → CACHE/repo-<commit>.tar(git archive;不含 .git)。"""
    os.makedirs(CACHE, exist_ok=True)
    tar = os.path.join(CACHE, 'repo-%s.tar' % commit[:12])
    if not os.path.exists(tar):
        tmp = os.path.join(REPO, '_builds', 'rtlbenchls-clone')
        shutil.rmtree(tmp, ignore_errors=True)
        log('git clone --depth 1 %s @ %s' % (url, commit[:12]))
        subprocess.check_call(['git', 'clone', '-q', '--depth', '1', url, tmp])
        subprocess.check_call(['git', '-C', tmp, 'fetch', '-q', '--depth', '1', 'origin', commit])
        subprocess.check_call(['git', '-C', tmp, 'checkout', '-q', '--detach', commit])
        subprocess.check_call(['git', '-C', tmp, 'archive', '--format=tar', '-o', tar, 'HEAD'])
        shutil.rmtree(tmp, ignore_errors=True)
    return tar


def fetch(only=None):
    d = sel()
    tar = git_snapshot(d['upstream_git'], d['upstream_commit'])
    # dataset-lock.json 在 repo 快照裡:先取它(不解整棵樹)
    with tarfile.open(tar) as t:
        lock = json.load(t.extractfile('benchmark/dataset-lock.json'))
    if lock['repo_id'] != d['dataset'] or lock['release_sha256'] != d['dataset_lock_sha256']:
        raise SystemExit('dataset-lock.json 與 rtlbenchls_select.json 的 pin 不符')
    os.makedirs(CACHE, exist_ok=True)
    got = 0
    for s in lock['shards']:
        cat = s['path'].split('/')[1]
        if only and cat not in only:
            continue
        dst = os.path.join(CACHE, os.path.basename(s['path']))
        if os.path.exists(dst) and os.path.getsize(dst) == s['compressed_bytes'] and sha256(dst) == s['sha256']:
            continue
        log('download %s (%.1f MB)' % (s['path'], s['compressed_bytes'] / 1e6))
        # curl 而非 urllib:stage 的 python 沒編 ssl(https 會炸 "unknown url type")
        subprocess.check_call(['curl', '-sSL', '--retry', '5', '-C', '-', '-o', dst,
                               HF.format(ds=d['dataset'], path=s['path'])])
        if sha256(dst) != s['sha256']:
            os.remove(dst)
            raise SystemExit('sha256 不符:%s' % s['path'])
        got += 1
    log('shards 齊備(新抓 %d 個)' % got)
    return tar, [s for s in lock['shards'] if not only or s['path'].split('/')[1] in only]


def restore(only=None):
    tar, shards = fetch(only)
    shutil.rmtree(os.path.dirname(RESTORE), ignore_errors=True)
    os.makedirs(RESTORE)
    with tarfile.open(tar) as t:
        t.extractall(RESTORE)
    for s in shards:
        with tarfile.open(os.path.join(CACHE, os.path.basename(s['path']))) as t:
            t.extractall(RESTORE)
    log('還原完成:%s' % RESTORE)
    return RESTORE


def _run_traced_python(root, record, argv, cwd=None, out=None):
    """以 audit hook 啟動器執行一支上游 python 腳本,記下它實際開啟、位於 root 下的檔。"""
    import tempfile
    with tempfile.TemporaryDirectory(prefix='rtlbenchls-tr-') as tmp:
        log = os.path.join(tmp, 'trace.txt')
        env = dict(os.environ, RTLBL_TRACE_LOG=log, RTLBL_ROOT=str(root), PYTHONDONTWRITEBYTECODE='1')
        head = "log = sys.argv[1]; sys.argv = sys.argv[2:]"
        assert head in V.TRACE_PY
        code = V.TRACE_PY.replace(
            head,
            "log = os.environ['RTLBL_TRACE_LOG']; sys.argv = sys.argv[1:]").replace(
            "sys.path.insert(0, os.path.dirname(os.path.abspath(script)))",
            "sys.path.insert(0, os.path.dirname(os.path.abspath(script))); sys.path.insert(0, 'benchmark')")
        r = subprocess.run([sys.executable, '-B', '-c', code, *argv], cwd=str(root), env=env,
                           stdout=out or subprocess.DEVNULL, stderr=subprocess.STDOUT if out else subprocess.DEVNULL)
        if os.path.exists(log):
            with open(log, encoding='utf-8') as f:
                record.update(l.strip() for l in f if l.strip())
        return r.returncode


def _trace_case(root, case_entry, lock, record):
    """一題:物化(三種模式)+ 官方 staging 與評分(positive / negative / submission),
    全程以 audit hook 記錄實際開啟的檔。"""
    import tempfile
    task, case = case_entry['task'], case_entry['case_id']
    local = set()
    with tempfile.TemporaryDirectory(prefix='rtlbenchls-case-') as tmp:
        tp = os.path.join(tmp, 'tp')
        os.makedirs(os.path.join(tp, 'private'))
        with open(os.path.join(tp, 'private', 'case.json'), 'w', encoding='utf-8') as f:
            json.dump(case_entry, f)
        for mode in ([], ['--mode', 'easy'], ['--mode', 'hard']):
            _run_traced_python(root, local, ['benchmark/materialize.py', '--task', task, '--case', case,
                                             '--view', 'public', '--output', os.path.join(tmp, 'pub'), *mode])
        for control in ('positive', 'negative'):
            V.evaluate(tp, None, control, root=root, trace=os.path.join(tmp, 't-%s.txt' % control))
            for c in ('positive', 'negative'):
                p = os.path.join(tmp, 't-%s.txt' % c)
                if os.path.exists(p):
                    local.update(l.strip() for l in open(p, encoding='utf-8') if l.strip())
        gold = None
        with open(os.path.join(root, case_entry['payload_manifest']), encoding='utf-8') as f:
            for e in json.load(f)['files']:
                if e.get('asset') and not e.get('name', '').startswith('private/qualification/'):
                    local.add(e['asset'])
                if e.get('name', '').endswith('golden_design.v') and e.get('asset'):
                    gold = os.path.join(root, e['asset'])
        local.add(case_entry['payload_manifest'])
        local.add(case_entry['evaluation_manifest'])
        with open(os.path.join(root, case_entry['evaluation_manifest']), encoding='utf-8') as f:
            pk = json.load(f).get('package')
        if pk:
            local.add(pk)
        if gold:
            V.evaluate(tp, gold, 'submission', root=root, trace=os.path.join(tmp, 't-sub.txt'))
            p = os.path.join(tmp, 't-sub.txt')
            if os.path.exists(p):
                local.update(l.strip() for l in open(p, encoding='utf-8') if l.strip())
    with lock:
        record.update(local)


def prune(check=False):
    import glob as _glob
    import threading
    root = Path(RESTORE)
    if not os.path.isdir(os.path.join(root, 'benchmark', 'evaluation')):
        raise SystemExit('完整樹不存在:%s(先跑 restore,或整支 make_rtlbenchls_fixture.sh)' % root)
    record, lock = set(), threading.Lock()
    cases = sel()['cases']
    done = [0]
    def one(c):
        _trace_case(root, c, lock, record)
        with lock:
            done[0] += 1
            if done[0] % 100 == 0:
                log('追蹤 %d/%d 題' % (done[0], len(cases)))
    with concurrent.futures.ThreadPoolExecutor(max_workers=JOBS) as ex:
        list(ex.map(one, cases))
    log('追蹤完成:每題物化 ×3 + 官方評分 ×3;記到 %d 個被開啟的檔' % len(record))
    # cases.jsonl 只留選中的列(artifacts.stage 以 (task_id, case_id) 查列)
    keep = {(c['task'], c['case_id']) for c in sel()['cases']}
    idx = 'benchmark/evaluation/formal/cases.jsonl'
    rows = [l for l in open(os.path.join(root, idx), encoding='utf-8') if l.strip()
            and (lambda r: (r['task_id'], r['case_id']) in keep)(json.loads(l))]
    assert len(rows) == len(keep), '索引列數與選題數不符:%d vs %d' % (len(rows), len(keep))
    files = sorted(p for p in record if os.path.isfile(os.path.join(root, p)) and '__pycache__' not in p)
    for pat in CODE_GLOBS:
        files += [os.path.relpath(p, root) for p in _glob.glob(os.path.join(root, pat))
                  if os.path.isfile(p)]
    files = sorted(set(files))
    out = FIXTURE
    new = out + '.new'
    shutil.rmtree(new, ignore_errors=True)
    os.makedirs(os.path.join(new, 'benchmark'))
    total = 0
    for rel in files:
        dst = os.path.join(new, rel)
        os.makedirs(os.path.dirname(dst), exist_ok=True)
        shutil.copy2(os.path.join(root, rel), dst)
        total += os.path.getsize(dst)
    os.makedirs(os.path.dirname(os.path.join(new, idx)), exist_ok=True)
    with open(os.path.join(new, idx), 'w', encoding='utf-8') as f:
        f.writelines(rows)
    total += os.path.getsize(os.path.join(new, idx))
    log('修剪後 %d 檔,%.1f MiB' % (len(files) + 1, total / 2 ** 20))
    if check:
        bad = _diff(out, new)
        shutil.rmtree(new, ignore_errors=True)
        if bad:
            print('FAIL: fixture 與重算結果不符(%d 處)' % len(bad))
            for b in bad[:20]:
                print('   ' + b)
            return 1
        print('PASS: fixture(%d 檔)與重算結果逐位元組相同' % (len(files) + 1))
        return 0
    shutil.rmtree(out, ignore_errors=True)
    os.rename(new, out)
    log('fixture 寫入 %s' % out)
    return 0


def _diff(a, b):
    bad = []
    fa = {os.path.relpath(os.path.join(d, f), a) for d, _, fs in os.walk(a) for f in fs}
    fb = {os.path.relpath(os.path.join(d, f), b) for d, _, fs in os.walk(b) for f in fs}
    bad += ['只在現有 fixture:%s' % p for p in sorted(fa - fb)]
    bad += ['只在重算結果:%s' % p for p in sorted(fb - fa)]
    for p in sorted(fa & fb):
        if open(os.path.join(a, p), 'rb').read() != open(os.path.join(b, p), 'rb').read():
            bad.append('內容不符:%s' % p)
    return bad


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('step', choices=('fetch', 'restore', 'prune'))
    ap.add_argument('--check', action='store_true')
    ap.add_argument('--only', help='(開發用)只處理這些 shard 類別,逗號分隔')
    a = ap.parse_args()
    only = set(a.only.split(',')) if a.only else None
    if a.step == 'fetch':
        fetch(only)
        return 0
    if a.step == 'restore':
        restore(only)
        return 0
    return prune(a.check)


if __name__ == '__main__':
    sys.exit(main())
