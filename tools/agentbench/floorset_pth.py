#!/usr/bin/env python3
# floorset_pth.py — FloorSet taskpack 的純 python .pth(PyTorch save 格式)讀取層。
#
# stage python 沒有 torch;FloorSet-Lite validation 案例是 torch.save() 的 zip
# (archive/data.pkl + archive/data/<key>),pickle 內以
# torch._utils._rebuild_tensor_v2(storage, offset, size, stride, ...) 描述張量。
# 本檔用 pickle.Unpickler 的 persistent_load + numpy frombuffer/as_strided 原地
# 重建張量(只支援連續 stride 的 dense tensor;storage dtype 白名單見 _DTYPES)。
#
# fail-closed:未知 dtype / 非 torch 格式 / 尺寸不符 → PthError(轉錄端拒收該題)。
# 只讀 zip 內容,不執行任何上游代碼(下載資料視為不可信:不走 __reduce__ 等還原)。

import io
import pickle
import zipfile

import numpy as np

_DTYPES = {
    'FloatStorage': ('<f4', 4),
    'DoubleStorage': ('<f8', 8),
    'HalfStorage': ('<f2', 2),
    'LongStorage': ('<i8', 8),
    'IntStorage': ('<i4', 4),
    'ShortStorage': ('<i2', 2),
    'CharStorage': ('|i1', 1),
    'ByteStorage': ('|u1', 1),
    'BoolStorage': ('|b1', 1),
}


class PthError(Exception):
    pass


class _Storage:
    __slots__ = ('arr',)


def load_pth(path):
    """讀 torch.save 的檔案 → 還原成 list/tuple/OrderedDict + numpy ndarray。

    張量以 numpy 傳回(float32 storage 的數值與 torch.load 完全一致 —
    兩者都是同一段 little-endian 原始 bytes)。
    """
    try:
        zf = zipfile.ZipFile(path)
    except zipfile.BadZipFile as e:
        raise PthError('%s: not a torch zip archive: %s' % (path, e))

    blob = {}
    for name in zf.namelist():
        parts = name.split('/')
        if len(parts) == 3 and parts[0] == 'archive' and parts[1] == 'data':
            key = parts[2]
            if key in blob:
                raise PthError('%s: duplicate storage key %s' % (path, key))
            blob[key] = zf.read(name)

    def persistent_load(pid):
        # pid = ('storage', <storage 類>, key, device, numel)
        if not (isinstance(pid, tuple) and len(pid) == 5 and pid[0] == 'storage'):
            raise PthError('%s: unsupported persistent id %r' % (path, pid))
        cls, key, numel = pid[1], pid[2], pid[4]
        name = getattr(cls, '__name__', str(cls))
        if name not in _DTYPES:
            raise PthError('%s: unsupported storage dtype %s' % (path, name))
        if key not in blob:
            raise PthError('%s: storage %s not in archive' % (path, key))
        fmt, esize = _DTYPES[name]
        raw = blob[key]
        if len(raw) != numel * esize:
            raise PthError('%s: storage %s size %d != numel %d * %d'
                           % (path, key, len(raw), numel, esize))
        s = _Storage()
        s.arr = np.frombuffer(raw, dtype=np.dtype(fmt), count=numel)
        return s

    class _Unpickler(pickle.Unpickler):
        def find_class(self, module, name):
            if module == 'torch' and name in _DTYPES:
                return type(name, (), {})          # stub:只需在 pid 裡帶 __name__
            if module == 'torch._utils' and name == '_rebuild_tensor_v2':
                return _rebuild_tensor_v2
            if module == 'collections' and name == 'OrderedDict':
                import collections
                return collections.OrderedDict
            raise PthError('%s: unexpected global %s.%s (fail-closed:只支援 '
                           'tensor 欄位的 torch save)' % (path, module, name))

        def persistent_load(self, pid):
            return persistent_load(pid)

    try:
        with open(path, 'rb') as f:
            head = f.read(4)
        if head[:2] not in (b'\x80\x02', b'\x80\x04', b'\x80\x05'):
            # 非 zip 命名的舊式 tar 格式也不接受:本資料集全為 zip 格式,未知一律拒收
            if not zipfile.is_zipfile(path):
                raise PthError('%s: not a torch zip archive' % path)
        obj = _Unpickler(io.BytesIO(zf.read('archive/data.pkl'))).load()
    except PthError:
        raise
    except (KeyError, pickle.UnpicklingError, ValueError, AttributeError) as e:
        raise PthError('%s: unpickle failed: %s' % (path, e))

    return _finalize(obj)


def _rebuild_tensor_v2(storage, storage_offset, size, stride, requires_grad,
                       backward_hooks):
    return (storage, storage_offset, tuple(size), tuple(stride))


def _finalize(o):
    if isinstance(o, list):
        return [_finalize(x) for x in o]
    if isinstance(o, tuple):
        c = tuple(_finalize(x) for x in o)
        if len(c) == 4 and isinstance(c[0], _Storage):
            return _materialize(c)
        return c
    return o


def _materialize(t):
    s, off, size, stride = t
    arr = s.arr
    if off < 0 or off >= len(arr):
        raise PthError('storage offset out of range')
    for dim, (sz, st) in enumerate(zip(size, stride)):
        if sz > 0 and off + (sz - 1) * st >= len(arr):
            raise PthError('tensor extends past storage end')
    if list(stride) == _contiguous_stride(size):
        n = int(np.prod(size)) if len(size) else 1
        return arr[off:off + n].reshape(size).copy()
    return np.lib.stride_tricks.as_strided(
        arr[off:], shape=tuple(size),
        strides=[st * arr.itemsize for st in stride]).copy()


def _contiguous_stride(size):
    stride, acc = [], 1
    for sz in reversed(size):
        stride.append(acc)
        acc *= sz
    return list(reversed(stride))


# ---------------------------------------------------------------------------
# S0 單元自檢用:合成 torch-format zip 寫出(不依賴 torch;pickle 層面與
# torch.save 同構 — GLOBAL torch.FloatStorage / torch._utils._rebuild_tensor_v2)。
# 造一個假的 sys.modules['torch'](僅存在於 pickle 期間,收尾移除)讓 Pickler
# 編出與 torch.save 相同的 GLOBAL 引用;讀取層對這些 GLOBAL 有白名單,可回讀。
# ---------------------------------------------------------------------------
def write_pth_torchlike(path, tree):
    """tree = 巢狀 list/tuple + numpy ndarray(C-contiguous)→ torch zip 格式。

    僅供單元自檢合成樣本;不是通用 writer。
    """
    import sys
    import types

    blobs = {}   # key -> bytes

    _DT_CLS = {
        '<f4': 'FloatStorage', '<f8': 'DoubleStorage', '<f2': 'HalfStorage',
        '<i8': 'LongStorage', '<i4': 'IntStorage', '<i2': 'ShortStorage',
        '|i1': 'CharStorage', '|u1': 'ByteStorage', '|b1': 'BoolStorage',
    }

    def storage_cls(arr):
        name = _DT_CLS[arr.dtype.str]
        return getattr(torch_mod, name)

    def _rebuild_marker(storage, off, size, stride, rg, bw):
        return (storage, off, size, stride, rg, bw)

    _rebuild_marker.__module__ = 'torch._utils'
    _rebuild_marker.__qualname__ = '_rebuild_tensor_v2'
    _rebuild_marker.__name__ = '_rebuild_tensor_v2'

    class _FakeStorageCls:
        pass

    class _RebuildMarker:
        def __init__(self, pid, off, size, stride):
            self.pid, self.off, self.size, self.stride = pid, off, size, stride

        def __reduce__(self):
            return (_rebuild_marker, (self.pid, self.off, tuple(self.size),
                                      tuple(self.stride), False, None))

    torch_mod = types.ModuleType('torch')
    for _st_name in _DTYPES:
        _cls = type(_st_name, (_FakeStorageCls,), {})
        _cls.__module__ = 'torch'
        setattr(torch_mod, _st_name, _cls)
    utils_mod = types.ModuleType('torch._utils')
    utils_mod._rebuild_tensor_v2 = _rebuild_marker
    torch_mod._utils = utils_mod
    sys.modules['torch'] = torch_mod
    sys.modules['torch._utils'] = utils_mod
    try:
        seen = {}

        def reg(arr):
            key = str(100000000 + 7919 * len(blobs) + 3)
            blobs[key] = arr.tobytes()
            seen[id(arr)] = key
            return key

        def walk(o):
            if isinstance(o, list):
                return [walk(x) for x in o]
            if isinstance(o, tuple):
                return tuple(walk(x) for x in o)
            if isinstance(o, np.ndarray):
                return _RebuildMarker(('storage', storage_cls(o),
                                       reg(o.copy()), 'cpu', o.size), 0,
                                      o.shape, _contiguous_stride(o.shape))
            raise PthError('write_pth_torchlike: unsupported leaf %r' % type(o))

        payload = walk(tree)

        class _P(pickle.Pickler):
            def persistent_id(self, obj):
                if isinstance(obj, tuple) and obj and obj[0] == 'storage':
                    return obj
                return None

        bio = io.BytesIO()
        _P(bio, protocol=2).dump(payload)
        pkl = bio.getvalue()
    finally:
        sys.modules.pop('torch', None)
        sys.modules.pop('torch._utils', None)

    with zipfile.ZipFile(path, 'w', zipfile.ZIP_STORED) as zf:
        zf.writestr('archive/data.pkl', pkl)
        for key, raw in sorted(blobs.items()):
            zf.writestr('archive/data/%s' % key, raw)
        zf.writestr('archive/version', b'2')
    return sorted(blobs.keys())
