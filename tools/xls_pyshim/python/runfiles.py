"""bazel python runfiles shim — 離線建置期替身。

上游 XLS 的建置期 python 產生器(generate_delay_lookup.py 等)經
`from python.runfiles import runfiles` 取樣板檔;本 shim 把
`com_google_xls/<rel>` 對應到建置副本源碼樹(env XLS_BUILD_SOURCE_ROOT,
由 builder/xls.sh 設定)。PYTHONPATH 前置本目錄即生效,免改上游腳本。
"""
import os


class runfiles:  # noqa: N801 — 上游 import 名即此
    _PREFIX = 'com_google_xls/'

    def __init__(self):
        self._root = os.environ['XLS_BUILD_SOURCE_ROOT']

    def Rlocation(self, path: str) -> str:
        if path.startswith(self._PREFIX):
            path = path[len(self._PREFIX):]
        return os.path.join(self._root, path)

    @classmethod
    def Create(cls):
        return cls()
