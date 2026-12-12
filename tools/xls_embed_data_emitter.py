#!/usr/bin/env python3
"""xls_embed_data_emitter.py — 仿上游 xls/dev_tools/embed_data/create_source_files.py
的輸出(同款模板;stdlib-only,免 absl/jinja2/runfiles)。

把資料檔(文字 proto 或 binary)烤成 .h/.cc:clang >= 19 走 C23 #embed,否則
退化為位元組陣列(與上游模板完全一致)。供 builder/xls.sh 於建置期呼叫:
  xls_embed_data_emitter.py --namespace xls --accessor get_subprocess_helper_embedded \
      --data_file <bin> --output_header <...embedded.h> --output_source <...embedded.cc>
"""
import argparse
from pathlib import Path

CC_TMPL = '''#include "{header_file}"

#include <cstdint>
#include "absl/types/span.h"

namespace {namespace} {{

absl::Span<uint8_t const> {accessor}() {{
  static constexpr uint8_t data[] = {{
#if (defined(__clang_major__) && __clang_major__ >= 19) && !defined(XLS_TEST_FORCE_DISABLE_HASH_EMBED)
#pragma clang diagnostic push
#pragma clang diagnostic ignored "-Wc23-extensions"

    #embed "{data_file}"

#pragma clang diagnostic pop
#else
#pragma clang diagnostic push
#pragma clang diagnostic warning "-W#warnings"
#warning "Unable to use #embed. Maybe update to a clang >= 19."
    {data_contents}
#pragma clang diagnostic pop
#endif
  }};
  return absl::MakeConstSpan(data);
}}

}}  // namespace {namespace}
'''

H_TMPL = '''#pragma once

#include <cstdint>
#include "absl/types/span.h"

namespace {namespace} {{
// Get the contents of {data_file}.
absl::Span<uint8_t const> {accessor}();
}}  // namespace {namespace}
'''


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('--namespace', required=True)
    ap.add_argument('--accessor', required=True)
    ap.add_argument('--data_file', required=True)
    ap.add_argument('--output_source', required=True)
    ap.add_argument('--output_header', required=True)
    a = ap.parse_args()

    contents = Path(a.data_file).read_bytes()
    data_contents = ', '.join(str(b) for b in contents)
    kw = dict(namespace=a.namespace, accessor=a.accessor,
              data_file=a.data_file, data_contents=data_contents)
    Path(a.output_source).write_text(
        '// Generated File. Do not edit.\n'
        + CC_TMPL.format(header_file=Path(a.output_header).name, **kw) + '\n')
    Path(a.output_header).write_text(
        '// Generated File. Do not edit.\n'
        + H_TMPL.format(**kw) + '\n')


if __name__ == '__main__':
    main()
