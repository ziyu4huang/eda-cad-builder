#!/usr/bin/env python3
"""adb_deckfix.py — ADB 容器路徑解析層(tool boundary;由 verifiers/adb/ngspice shim 呼叫)。

官方 verifier 的 deck 文字裡,未經 verify.py 自己替換的容器絕對路徑(官方靠容器檔案
系統解析 — 例 family-1 的 `.include "/app/circuit.spi"`)在交給真 ngspice 前改寫成
host 路徑(in place:deck 是 verify.py 的暫存檔)。verify.py 自己的 needle 替換在這之前
已完成,所以走到這裡的容器路徑都是「該被檔案系統解析」的路徑位置。

- 遞迴:deck 所 .include / .lib 的檔案也處理,但只改「沙箱內」的檔案(private/ 沙箱副本
  與 deck 所在的暫存樹 = 官方 /app 可寫面的對應);stage PDK 樹與 agent 交付網表絕不改。
- fail-closed:改寫表以外的容器路徑 → 印 ADB-DECKFIX 並 rc 1(不靜默丟給 ngspice)。
- /tmp 不改寫(host 上是真的暂存目錄);已知的 host 值先遮罩,避免 repo 裝在 /opt/… 時
  被誤當容器路徑再套一層。
用法:python3 adb_deckfix.py <deck>[ …](每個都處理);env 見 MAPPING。
"""
import os
import re
import sys

TOKEN = re.compile(r'/(?:app|opt|logs|usr/local)/[A-Za-z0-9_./+-]*')
INCLUDE = re.compile(r'^\s*\.(?:include|lib)\s+"?([^"\s]+)"?', re.I | re.M)


def mapping():
    """[(容器根, env 變數, kind)] — 長前綴優先;kind 同 adb_transcribe。"""
    return [
        ('/app/analog_arena_tests', 'ADB_TESTS', 'dir'),
        ('/app/circuit.spi', 'ADB_SOLUTION', 'file'),
        ('/logs/verifier', 'ADB_OUT', 'dir'),
        ('/opt/sky130/continuous/sky130.lib.spice', 'ADB_MODEL', 'file'),
        ('/opt/sky130/pdk/sky130A', 'ADB_PDK_ROOT', 'dir'),
    ]


def fix_text(text, env, where):
    """回 (新文字, 改寫數);遇到改寫表以外的容器路徑 raise ValueError。"""
    roots = mapping()
    hosts = [env[v] for _r, v, _k in roots if env.get(v)]
    mask = {}
    for h in sorted(hosts, key=len, reverse=True):     # 先遮罩已知 host 值
        if h and h in text:
            key = '\x00%d\x00' % len(mask)
            mask[key] = h
            text = text.replace(h, key)
    n = 0

    def sub(m):
        nonlocal n
        tok = m.group(0)
        for root, var, kind in roots:
            if tok.rstrip('/') == root or (kind == 'dir' and tok.startswith(root + '/')):
                val = env.get(var)
                if not val:
                    raise ValueError('%s: 容器路徑 %s 的 host 映射缺 env $%s' % (where, tok, var))
                n += 1
                return val + tok[len(root):]
        raise ValueError('%s: 改寫表以外的容器路徑 %s' % (where, tok))

    text = TOKEN.sub(sub, text)
    for key, h in mask.items():
        text = text.replace(key, h)
    return text, n


def sandbox_ok(path, deck_dir, env):
    """只改沙箱內檔案:private/ 沙箱副本之下,或 deck 所在暫存目錄之下;交付網表不算。"""
    p = os.path.realpath(path)
    sol = os.path.realpath(env.get('ADB_SOLUTION', '/nonexistent'))
    if p == sol:
        return False
    tests = os.path.realpath(env.get('ADB_TESTS', '/nonexistent'))
    return p.startswith(tests + os.sep) or p.startswith(os.path.realpath(deck_dir) + os.sep)


def fix_file(path, deck_dir, env, seen):
    path = os.path.realpath(path)
    if path in seen or not os.path.isfile(path):
        return 0
    seen.add(path)
    try:
        with open(path, encoding='utf-8', errors='surrogateescape') as f:
            text = f.read()
    except OSError:
        return 0
    n = 0
    if TOKEN.search(text):
        new, n = fix_text(text, env, os.path.basename(path))
        if n:
            with open(path, 'w', encoding='utf-8', errors='surrogateescape') as f:
                f.write(new)
    for inc in INCLUDE.findall(text):                   # 遞迴(以改寫後的 host 路徑找檔)
        cands = [inc] if os.path.isabs(inc) else [
            os.path.join(os.path.dirname(path), inc),   # 含入檔所在目錄優先,其次 cwd
            os.path.join(os.getcwd(), inc)]
        for cand in cands:
            if os.path.isfile(cand) and sandbox_ok(cand, deck_dir, env):
                n += fix_file(cand, deck_dir, env, seen)
                break
    return n


def main(argv):
    if len(argv) < 2:
        return 2
    env = dict(os.environ)
    try:
        for deck in argv[1:]:
            n = fix_file(deck, os.path.dirname(os.path.abspath(deck)), env, set())
            if n:
                sys.stderr.write('ADB-DECKFIX: %s — 容器路徑改寫 %d 處\n' % (os.path.basename(deck), n))
    except ValueError as e:
        sys.stderr.write('ADB-DECKFIX FAIL: %s\n' % e)
        return 1
    return 0


if __name__ == '__main__':
    sys.exit(main(sys.argv))
