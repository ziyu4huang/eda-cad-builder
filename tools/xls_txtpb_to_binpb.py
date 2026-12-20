#!/usr/bin/env python3
"""xls_txtpb_to_binpb.py — text proto → binary proto(建置期,stdlib+protobuf)。

上游 bazel 端由 xls_pass_registry 巨集做 _textproto_to_binary 後 embed;離線建置
在 builder/xls.sh 以本腳本(protoc --python_out 的 pb2 + 純 python runtime)等價
產出,再交 tools/xls_embed_data_emitter.py 內嵌。
用法: xls_txtpb_to_binpb.py <module_pb2 搜尋根> <proto 檔(相對根)> <txtpb> <binpb 輸出>
"""
import os
import sys

os.environ.setdefault('PROTOCOL_BUFFERS_PYTHON_IMPLEMENTATION', 'python')


def main():
    root, proto, txtpb, out = sys.argv[1:5]
    sys.path.insert(0, root)
    # proto 檔名 → pb2 module 名(a/b/c.proto → a.b.c_pb2;namespace package)
    mod = proto[:-6].replace('/', '.') + '_pb2'
    import importlib
    pb2 = importlib.import_module(mod)
    msgtype = None
    for name in dir(pb2):
        obj = getattr(pb2, name)
        if isinstance(obj, type) and hasattr(obj, 'DESCRIPTOR') and \
                getattr(obj.DESCRIPTOR, 'file', None).name == proto:
            msgtype = obj
    if msgtype is None:
        sys.exit(f'xls_txtpb_to_binpb: {proto} 找不到 top-level message')
    from google.protobuf import text_format
    m = msgtype()
    with open(txtpb, 'rb') as f:
        text_format.Parse(f.read().decode('utf-8'), m)
    data = m.SerializeToString(deterministic=True)
    with open(out, 'wb') as f:
        f.write(data)


if __name__ == '__main__':
    main()
