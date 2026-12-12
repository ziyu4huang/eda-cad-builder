#!/usr/bin/env python3
"""gen_xls_cmake.py — 由 vendored XLS 的 Bazel BUILD 檔產生離線 CMake 建置。

上游 google/xls 是 Bazel-only(MODULE.bazel);本 repo 以「解析 BUILD 閉包 →
產生 CMakeLists」的方式離線建置 XLS 核心流程三工具:
  ir_converter_main(DSLX spec → IR)、opt_main(IR 優化)、codegen_main(IR → Verilog)。

設計(對應 docs/pitfalls.md 的 XLS 條目):
- 只編譯三工具的傳遞依賴閉包(非測試目標),testonly 一律剪除。
- 每個 cc_library 對應一個 OBJECT 庫;三個 binary 直接 $<TARGET_OBJECTS:> 收物件 —
  XLS 大量依賴 static initializer(pass/delay-model 註冊),static archive 會把
  未引用物件丟掉,物件直鏈才能保留 alwayslink 語意。
- genrule 複製:builtin_stubs.h(字串內嵌)直接產出 commit;
  stdlib_builtins.inc 由 host tool generate_stdlib_builtins_main 在建置期生成。
- xls_pass / xls_codegen_pass:impl + 註冊檔(仿 pass_registration.cc.tmpl)合成
  同一個 object 庫。
- xls_pass_registry 聚合註冊檔;xls_default_*_registry 釘到 OSS 預設鏈
  (xls/common/toolchains/config/BUILD:oss_optimization_passes / codegen_passes)。
- delay_model / area_model:上游 python 產生器(generate_*_lookup.py)由 builder/xls.sh
  在 configure 期先跑好,產物放到 -D 指定的 gen 目錄。

重產:python3 tools/gen_xls_cmake.py(離線可跑 — 只讀 vendor/src/xls 的 BUILD)。
產物 builder/xls-cmake/ 一併 commit(離線端不跑本腳本也能建)。
"""
import argparse
import fnmatch
import re
import sys
from pathlib import Path

REPO = Path(__file__).resolve().parent.parent

# ---------------- Starlark(BUILD)子集解析 ------------------------------------

STR_AWARE_SPLIT = True


def _split_top(body):
    """以 depth-0 逗號切開;略過字串內容(內含逗號的 genrule cmd 等)。"""
    parts, cur, depth = [], '', 0
    in_str = False
    quote = ''
    i = 0
    while i < len(body):
        c = body[i]
        if in_str:
            cur += c
            if c == '\\':
                cur += body[i + 1] if i + 1 < len(body) else ''
                i += 2
                continue
            if c == quote:
                in_str = False
            i += 1
            continue
        if c in '"\'':
            in_str = True
            quote = c
            cur += c
            i += 1
            continue
        if c in '([{':
            depth += 1
        elif c in ')]}':
            depth -= 1
        if c == ',' and depth == 0:
            parts.append(cur.strip())
            cur = ''
            i += 1
            continue
        cur += c
        i += 1
    if cur.strip():
        parts.append(cur.strip())
    return parts


def _parse_attrs(body):
    """回傳 {attr: 原始字串值}(含 select()/glob() 未展開形態)。"""
    body = re.sub(r'(?<!["\'\\])#[^\n]*', '', body)  # 去註解(不誤刪字串內 #)
    attrs = {}
    for st in _split_top(body):
        m = re.match(r'^([a-zA-Z_]\w*)\s*=\s*(.*)$', st, re.S)
        if m:
            attrs[m.group(1)] = m.group(2).strip()
    return attrs


def _string_list(raw):
    """從屬性原始值抽字串清單;select() 兩臂併集、glob() 標記待展開。"""
    out = []
    if raw is None:
        return out
    raw = raw.strip()
    if raw.startswith('"') and raw.endswith('"'):
        return [raw[1:-1]]
    if raw.startswith('glob('):
        inner = raw[len('glob('):raw.rindex(')')]
        out.append('GLOB:' + inner.strip())
        return out
    # 抓所有 [ ... ] 區塊(select 兩臂/glob 內清單),每塊抽字串
    for sm in re.finditer(r'\[([^\[\]]*)\]', raw, re.S):
        out += re.findall(r'"((?:[^"\\]|\\.)*)"', sm.group(1))
    # select({':config': [...], '//conditions:default': [...]}) 的 dict key 不會被
    # 上面抓到;兩臂併集是過度近似,但閉包階段足以(我們只編linux/mac 預設條件)
    if not out and raw.startswith('select('):
        raise SystemExit(f'gen_xls_cmake: 無法解析 select(): {raw[:120]}')
    return out


def _scalar_str(raw):
    m = re.match(r'^"((?:[^"\\]|\\.)*)"$', raw.strip())
    return m.group(1) if m else raw.strip()


class Target:
    __slots__ = ('pkg', 'name', 'kind', 'attrs')

    def __init__(self, pkg, name, kind, attrs):
        self.pkg = pkg
        self.name = name
        self.kind = kind
        self.attrs = attrs

    @property
    def label(self):
        return f'{self.pkg}:{self.name}'


def load_targets(xls_root):
    targets = {}
    build_files = sorted(xls_root.rglob('BUILD')) + sorted(xls_root.rglob('BUILD.bazel'))
    for bf in build_files:
        pkg = str(bf.parent.relative_to(xls_root))
        txt = bf.read_text()
        # 去掉 load(...)(跨行)避免巨集名混淆解析
        txt = re.sub(r'^load\((?:[^()]|\([^)]*\))*?\)\s*$', '', txt, flags=re.S | re.M)
        txt = re.sub(r'(?<!["\'\\])#[^\n]*', '', txt)
        for m in re.finditer(r'^(\w+)\(\s*\n(.*?)^\)\s*$', txt, re.S | re.M):
            kind, body = m.group(1), m.group(2)
            attrs = _parse_attrs(body)
            if 'name' not in attrs:
                continue
            name = _scalar_str(attrs['name'])
            t = Target(pkg, name, kind, attrs)
            if t.label in targets:
                raise SystemExit(f'gen_xls_cmake: 重複 target {t.label}')
            targets[t.label] = t
        # 單行 target:area_model(name = "x") 等(不吃屬性字串內的括號配對;夠用)
        used_spans = []
        for m in re.finditer(r'^(\w+)\(\s*name\s*=\s*"([^"]+)"\s*(?:,\s*([^\n()]*)\s*)?\)\s*$', txt, re.M):
            kind, name, rest = m.group(1), m.group(2), m.group(3) or ''
            if kind == 'package':
                continue
            attrs = {'name': f'"{name}"'}
            for st in _split_top(rest):
                am = re.match(r'^([a-zA-Z_]\w*)\s*=\s*(.*)$', st.strip(), re.S)
                if am:
                    attrs[am.group(1)] = am.group(2).strip()
            t = Target(pkg, name, kind, attrs)
            if t.label not in targets:
                targets[t.label] = t
    return targets


# ---------------- 閉包行走 ----------------------------------------------------

# OSS 預設 toolchain 釘點(xls/common/toolchains/config/BUILD):
# default_configuration 的 pass_registry / codegen_pass_registry / delay/area models
KIND_ALIASES = {
    'xls_default_pass_registry': '//xls/passes:oss_optimization_passes',
    'xls_default_codegen_pass_registry': '//xls/codegen_v_1_5:codegen_passes',
    'xls_default_delay_models': '//xls/estimators/delay_model/models:oss_models',
    'xls_default_area_models': '//xls/estimators/area_model/models:oss_models',
}

# registry/group 類以這些屬性聚合(等同 deps)
AGGREGATE_ATTRS = ('passes', 'models')

# 剪除的 target(grpc 服務面;builder/xls-patches/grpc-cut.patch 同步剪掉使用端)
PRUNE_TARGETS = {
    'xls/synthesis:synthesis_service_cc_grpc',  # cc_grpc_library(grpc stub 生成)
    'xls/synthesis:synthesis_client',
    'xls/synthesis:credentials',
    'xls/fdo:grpc_synthesizer',
    'xls/fdo:delay_synthesis_service',
}

SKIP_KINDS_TEST = ('cc_test', 'test_suite', 'sh_test', 'py_test', 'dslx_lang_test',
                   'xls_dslx_test', 'dslx_fuzz_test', 'iverilog_test', 'xls_diff_test',
                   'xls_eval_ir_test', 'xls_dslx_fmt_test', 'xls_dslx_opt_ir_test',
                   'xls_dslx_prove_quickcheck_test', 'xls_ir_equivalence_test',
                   'build_test', 'check_sha256sum_test', 'xls_ir_verilog_test',
                   'xls_benchmark_ir', 'xls_benchmark_verilog', 'benchmark_synth',
                   'synthesize_rtl', 'place_and_route', 'gds_write', 'run_opensta',
                   'xls_dslx_ir_wrapper', 'cc_xls_ir_jit_wrapper', 'xls_aot_generate',
                   'aot_protobuf', 'xls_ir_jit_wrapper_macro', 'xls_ir_jit_wrapper',
                   'xls_model_generation', 'xls_release', 'stardoc', 'bzl_library',
                   'license', 'pkg_files', 'pkg_tar', 'test_suite', 'py_test',
                   'pytype_strict_binary', 'pytype_strict_library',
                   'pytype_strict_contrib_test', 'py_proto_library',
                   'closure_js_library', 'closure_js_binary', 'proto_to_dslx',
                   'refresh_compile_commands', 'compile_pip_requirements',
                   'generate_crasher_regression_tests', 'xls_codegen_fdo',
                   'xls_ir_verilog_fdo', 'xls_synthesis_metrics',
                   'check_sha256sum_frozen', 'xls_cc_verilog', 'expand_template',
                   'td_library', 'toolchain', 'xls_toolchain',
                   'xls_configuration_toolchain', 'bool_config_setting',
                   'config_setting', 'package_group', 'string_list_flag',
                   'string_flag', 'bool_flag', 'opt_filegroup',
                   'list_filegroup_files', 'dslx_strip_comments',
                   'xls_cc_ir_native_rule', 'xls_cc_verilog_native_rule',
                   'xls_dslx_ir_native_rule', 'xls_ir_opt_ir_native_rule',
                   'xls_ir_verilog_native_rule', 'xls_dslx_opt_ir_native_rule',
                   'xls_dslx_verilog_native_rule', 'xls_ir_cc_library_macro',
                   'xls_codegen_pass_registry_native', 'filegroup',
                   'xls_dslx_cpp_type_library', 'verilog_library')


def attr_list(t, key):
    return _string_list(t.attrs.get(key))


class Closure:
    def __init__(self, targets):
        self.targets = targets
        self.visited = {}       # label -> Target
        self.gen_outputs = set()  # genrule 產物 + checked-in .inc(相對 pkg 路徑)
        self.buildgen_outputs = set()  # 真正建置期生成的(outs_index 命中者)
        # genrule outs 索引:pkg → {out_name: genrule_target_label}
        self.outs_index = {}
        for lab, t in targets.items():
            if t.kind == 'genrule':
                for o in attr_list(t, 'outs'):
                    self.outs_index.setdefault(t.pkg, {})[o] = lab

    def resolve(self, label, cur_pkg):
        if label.startswith('//'):
            lab = label[2:]
            if ':' in lab:
                pkg, name = lab.split(':', 1)
            else:
                pkg, name = lab, lab.rsplit('/', 1)[-1]
            return pkg, name
        if label.startswith('@'):
            return None  # 外部 repo,由 CMake 端映射
        if ':' in label:
            return cur_pkg, label.split(':', 1)[1]
        return cur_pkg, label

    def walk(self, label, cur_pkg):
        r = self.resolve(label, cur_pkg)
        if r is None:
            return None
        pkg, name = r
        # genrule 輸出的 file-reference(:name / //pkg:name)→ 記錄並追 genrule 本體
        if name in self.outs_index.get(pkg, {}):
            self.gen_outputs.add(f'{pkg}/{name}')
            self.buildgen_outputs.add(f'{pkg}/{name}')
            gr = self.targets[self.outs_index[pkg][name]]
            glab = gr.label
            if glab not in self.visited:
                self.visited[glab] = gr
                for dep in attr_list(gr, 'tools') + attr_list(gr, 'deps') + attr_list(gr, 'srcs'):
                    self.walk(dep, gr.pkg)
            return gr
        lab = f'{pkg}:{name}'
        if lab in self.visited:
            return self.visited[lab]
        if lab in PRUNE_TARGETS:
            return None
        t = self.targets.get(lab)
        if t is None:
            raise SystemExit(
                f'gen_xls_cmake: 找不到 target {lab}(自 {cur_pkg} 的 {label})')
        # xls_default_*_registry / xls_default_*_models → 釘到 OSS 具體 target
        if t.kind in KIND_ALIASES:
            aliased = self.walk(KIND_ALIASES[t.kind], t.pkg)
            self.visited[lab] = aliased
            return aliased
        if t.kind == 'alias':
            # alias 的依賴掛在 actual 屬性(deps 不存在)
            actual = _scalar_str(t.attrs.get('actual', ''))
            if actual:
                aliased = self.walk(actual, t.pkg)
                self.visited[lab] = aliased
                return aliased
        if t.kind in SKIP_KINDS_TEST:
            # filegroup 例外:它可能是資料來源(stdlib x_files),保留成 data
            if t.kind == 'filegroup':
                self.visited[lab] = t
                return t
            return None
        self.visited[lab] = t
        for dep in attr_list(t, 'deps') + attr_list(t, 'tools'):
            self.walk(dep, pkg)
        for key in AGGREGATE_ATTRS:
            if key in t.attrs:
                for dep in attr_list(t, key):
                    self.walk(dep, pkg)
        for src in attr_list(t, 'srcs'):
            # 相對檔名:若為 .inc/.binarypb/.textpb 之類產物 → 記錄為 gen 輸出
            if not src.startswith('//') and ':' not in src:
                if src.endswith(('.inc', '.binarypb', '.textpb', '.pb', '_pb')):
                    self.gen_outputs.add(f'{pkg}/{src}')
            else:
                self.walk(src, pkg)
        for h in attr_list(t, 'hdrs'):
            if h.startswith('//') or ':' in h:
                self.walk(h, pkg)
        for d in attr_list(t, 'data'):
            if d.startswith('//') or ':' in d:
                self.walk(d, pkg)
        return t


# ---------------- CMake 產生 --------------------------------------------------

ABS_LABEL_MAP = {
    '@protobuf//:protobuf': ['protobuf::libprotobuf'],
    '@protobuf': ['protobuf::libprotobuf'],
    '@protobuf//bazel:...': ['protobuf::libprotobuf'],
    '@re2//re2:re2': ['re2::re2'],
    '@or-tools//ortools/...': ['ortools::ortools'],
    '@z3//...': ['z3::libz3'],
    '@cppitertools//:...': ['CPPITERTICLES_INCLUDE'],
    '@googleapis//...': [],
    '@at_clifford_yosys//...': [],
    '@bazel_tools//...': [],
}


# bazel 依賴 label → abseil CMake 匯出 target(以 stage 安裝的 abslTargets 實名為準)
ABSL_DIR_AGGREGATE = {  # 無 colon 的 dir-level 依賴(bazel 聚合目標)
    'base': ['base'],
    'container': ['flat_hash_map', 'flat_hash_set', 'node_hash_map',
                  'node_hash_set', 'btree', 'container_common'],
    'types': ['span', 'optional', 'variant', 'any'],
    'numeric': ['numeric'],
    'debugging': ['debugging'],
    'algorithm': ['algorithm', 'algorithm_container'],
    'time': ['time'],
    'memory': ['memory'],
    'meta': ['meta'],
    'hash': ['hash'],
    'status': ['status'],
    'strings': ['strings'],
    'synchronization': ['synchronization'],
    'random': ['random_random'],
    'flags': ['flags'],
    'log': ['log'],
    'profiling': ['exponential_biased', 'periodic_sampler'],
    'functional': ['bind_front', 'function_ref', 'any_invocable', 'overload'],
    'cleanup': ['cleanup'],
    'bits': ['bits'],
}

ABSL_SPECIAL = {  # (dir, comp) 例外:bazel 名 ≠ cmake 名
    ('flags', 'flag'): ['flags'],
    ('flags', 'parse'): ['flags_parse'],
    ('flags', 'usage'): ['flags_usage'],
    ('flags', 'marshalling'): ['flags_marshalling'],
    ('flags', 'reflection'): ['flags_reflection'],
    ('flags', 'commandlineflag'): ['flags_commandlineflag'],
    ('flags', 'internal'): ['flags_internal'],
    ('flags', 'config'): ['flags_config'],
    ('flags', 'program_name'): ['flags_program_name'],
    ('flags', 'path_util'): ['flags_path_util'],
    ('flags', 'private_handle_accessor'): ['flags_private_handle_accessor'],
    ('log', 'check'): ['check'],
    ('log', 'log'): ['log'],
    ('log', 'log_entry'): ['log_entry'],
    ('log', 'globals'): ['log_globals'],
    ('log', 'log_sink'): ['log_sink'],
    ('log', 'log_sink_registry'): ['log_sink_registry'],
    ('log', 'flags'): ['log_flags'],
    ('log', 'initialize'): ['log_initialize'],
    ('log', 'vlog_is_on'): ['vlog_is_on'],
    ('log', 'structured'): ['log_structured'],
    ('random', 'random'): ['random_random'],
    ('random', 'distributions'): ['random_distributions'],
    ('random', 'bit_gen_ref'): ['random_bit_gen_ref'],
    ('random', 'seed_sequences'): ['random_seed_sequences'],
    ('random', 'seed_gen_exception'): ['random_seed_gen_exception'],
    ('types', 'optional_ref'): ['meta'],
    ('strings', 'str_format'): ['str_format'],
    ('algorithm', 'container'): ['algorithm_container'],
}


def absl_targets(dep):
    """@abseil-cpp//absl/flags:flag → ['absl::flags'] / 聚合 → 多 target。"""
    lab = dep[len('@abseil-cpp//'):]
    if lab.startswith('absl/'):
        lab = lab[len('absl/'):]
    if ':' in lab:
        d, c = lab.split(':', 1)
        if (d, c) in ABSL_SPECIAL:
            return [f'absl::{t}' for t in ABSL_SPECIAL[(d, c)]]
        if c == d and d in ABSL_DIR_AGGREGATE:
            # //absl/container:container = dir 聚合自引用
            return [f'absl::{t}' for t in ABSL_DIR_AGGREGATE[d]]
        return [f'absl::{c}']
    return [f'absl::{t}' for t in ABSL_DIR_AGGREGATE.get(lab, [lab])]


def cmake_name(t):
    n = f"xls__{t.pkg.replace('/', '__')}__{t.name}"
    return re.sub(r'\W', '_', n)


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('--xls-src', default=str(REPO / 'vendor/src/xls'))
    ap.add_argument('--out', default=str(REPO / 'builder/xls-cmake'))
    args = ap.parse_args()
    xls_root = Path(args.xls_src).resolve()
    out_dir = Path(args.out)
    out_dir.mkdir(parents=True, exist_ok=True)

    targets = load_targets(xls_root)
    print(f'parsed targets: {len(targets)}')

    roots = ['//xls/dslx/ir_convert:ir_converter_main',
             '//xls/tools:opt_main',
             '//xls/tools:codegen_main',
             '//xls/dslx:generate_stdlib_builtins_main']
    clo = Closure(targets)
    for r in roots:
        clo.walk(r, '')

    kinds = {}
    for t in clo.visited.values():
        kinds[t.kind] = kinds.get(t.kind, 0) + 1
    print('closure kinds:', dict(sorted(kinds.items(), key=lambda x: -x[1])))
    print('closure size:', len(clo.visited))
    print('gen outputs:', sorted(clo.gen_outputs))

    gen = Emitter(xls_root, out_dir, clo)
    gen.emit()
    gen.emit_builtin_stubs()
    gen.emit_registrations()
    gen.emit_models_manifest()
    print(f'wrote {out_dir}/CMakeLists.txt')


class Emitter:
    def __init__(self, xls_root, out_dir, closure):
        self.xls_root = xls_root
        self.out_dir = out_dir
        self.clo = closure
        self.gen_dir = out_dir / 'gen'
        self.gen_dir.mkdir(parents=True, exist_ok=True)
        self.unhandled = set()

    # ---- builtin_stubs.h:字串內嵌 genrule ------------------------------------
    def emit_builtin_stubs(self):
        src = self.xls_root / 'xls/dslx/frontend/builtin_stubs.x'
        content = src.read_text()
        assert ')stubs"' not in content, 'builtin_stubs.x 含結尾 token'
        out = self.gen_dir / 'xls/dslx/frontend/builtin_stubs.h'
        out.parent.mkdir(parents=True, exist_ok=True)
        out.write_text(
            '#pragma once\n#include <string_view>\n'
            'inline constexpr std::string_view kBuiltinStubs = R"stubs('
            + content + ')stubs";\n')

    # ---- xls_pass 註冊檔 -----------------------------------------------------
    REG_TEMPLATE = '''// Generated file. Do not edit. (gen_xls_cmake.py; 仿 upstream pass_registration.cc.tmpl)

{HEADERS}

#include "absl/log/check.h"
#include "xls/common/module_initializer.h"
#include "xls/passes/optimization_pass_registry.h"

namespace xls::pass_registration {{

XLS_REGISTER_MODULE_INITIALIZER({REGISTRATION_NAME}, {{
  CHECK_OK(RegisterOptimizationPass<{NAME}>({SHORT_NAME}));
  RegisterOptimizationPassInfo({SHORT_NAME},
                               "{NAME}",
                               "{FIRST_HEADER_FILE}");
}});

}}  // namespace xls::pass_registration
'''

    def registration_cc(self, t):
        """xls_pass/xls_codegen_pass → 註冊 .cc 內容(路徑相對 xls root)。"""
        pass_class = _scalar_str(t.attrs['pass_class'])
        hdrs = attr_list(t, 'hdrs')
        if not hdrs:
            hdrs = attr_list(t, 'srcs')
        # bazel 的 direct_public_headers 路徑是 exec-root 相對(repo 根起);
        # BUILD 內的相對 hdrs 要補 pkg 前綴(// 起頭的已是完整路徑)
        hdrs_full = [h if h.startswith('//') else f'{t.pkg}/{h}' for h in hdrs]
        headers = ''.join(f'\n#include "{h}"' for h in hdrs_full)
        return self.REG_TEMPLATE.format(
            HEADERS=headers,
            REGISTRATION_NAME=f'{t.pkg.replace("/", "_")}_{t.name}',
            NAME=pass_class,
            SHORT_NAME=f'{pass_class}::kName',
            FIRST_HEADER_FILE=hdrs_full[0] if hdrs_full else 'UNKNOWN',
        )

    def emit_registrations(self):
        for t in self.clo.visited.values():
            if t.kind in ('xls_pass', 'xls_codegen_pass'):
                out = self.gen_dir / t.pkg / f'{t.name}_registration.cc'
                out.parent.mkdir(parents=True, exist_ok=True)
                out.write_text(self.registration_cc(t))

    # ---- 依賴映射 -------------------------------------------------------------
    def map_dep(self, dep, cur_pkg):
        if dep.startswith('@abseil-cpp//'):
            return absl_targets(dep)
        if dep.startswith('@protobuf'):
            return ['protobuf::libprotobuf']
        if dep.startswith('@re2'):
            return ['re2::re2']
        if dep.startswith('@or-tools'):
            return ['ortools::ortools']
        if dep.startswith('@z3'):
            return ['z3::libz3']
        if dep.startswith(('@nlohmann_json', '@json11', '@at_clifford_yosys')):
            # @at_clifford_yosys//:json11 = 我們 vendor 的 json11;此 repo 的其他
            # 依賴(yosys binary 本身)不在 C++ 閉包
            return ['json11']
        if dep.startswith('@pprof'):
            return ['pprof__profile_proto']
        if dep.startswith('@bazel_tools//tools/cpp/runfiles'):
            return ['bazel__runfiles']
        if dep.startswith('@boringssl'):
            return ['boringssl::crypto']
        if dep.startswith('@cppitertools'):
            return []  # header-only,由全域 include 覆蓋
        if dep.startswith(('@bitwuzla', '@linenoise')):
            return []  # 非核心依賴(bare label;dfs closure 未用到其源)
        if dep.startswith('@'):
            # googleapis / bazel_tools 等:header-only 或資料,不 link
            return []
        r = self.clo.resolve(dep, cur_pkg)
        if r is None:
            return []
        pkg, name = r
        lab = f'{pkg}:{name}'
        t = self.clo.visited.get(lab)
        if t is None:
            # 剪除的(test/filegroup-as-data 等):無連結義務
            return []
        return [cmake_name(t)]

    def target_sources(self, t):
        out = []
        for s in attr_list(t, 'srcs'):
            if s.startswith('GLOB:'):
                out.append(('glob', s[5:]))
            elif ':' in s or s.startswith('//'):
                out.append(('dep', s))
            else:
                out.append(('file', f'{t.pkg}/{s}'))
        return out

    # ---- CMakeLists 本體 -------------------------------------------------------
    def emit_models_manifest(self):
        """delay/area model 清單:xls.sh 據此呼叫上游 python 產生器。"""
        lines = []
        for t in sorted(self.clo.visited.values(),
                        key=lambda t: (t.pkg, t.name)):
            if t.kind not in ('delay_model', 'area_model'):
                continue
            srcs = attr_list(t, 'srcs')
            model_name = _scalar_str(t.attrs.get('model_name', t.name))
            precedence = _scalar_str(t.attrs.get('precedence', ''))
            lines.append('\t'.join([t.kind, t.pkg, t.name, model_name,
                                    precedence or '-',
                                    f'{t.pkg}/{srcs[0]}' if srcs else '']))
        (self.out_dir / 'estimator_models.txt').write_text(
            '\n'.join(lines) + ('\n' if lines else ''))

    def emit(self):
        clo = self.clo
        L = []
        w = L.append
        w('# Generated by tools/gen_xls_cmake.py — do not edit by hand.')
        w('# XLS @ v0.0.0-10303-gf677ff3a8;重產:python3 tools/gen_xls_cmake.py')
        w('cmake_minimum_required(VERSION 3.24)')
        w('project(xls LANGUAGES CXX)')
        w('')
        w('set(CMAKE_CXX_STANDARD 20)')
        w('set(CMAKE_CXX_STANDARD_REQUIRED ON)')
        w('set(CMAKE_POSITION_INDEPENDENT_CODE ON)')
        w('if(NOT XLS_SOURCE_ROOT)')
        w('  get_filename_component(XLS_SOURCE_ROOT "${CMAKE_CURRENT_LIST_DIR}/../../vendor/src/xls" ABSOLUTE)')
        w('endif()')
        w('if(NOT XLS_PY)')
        w('  message(FATAL_ERROR "XLS_PY(stage python3)未指定 — 由 builder/xls.sh 傳入")')
        w('endif()')
        w('if(NOT XLS_REPO_ROOT)')
        w('  message(FATAL_ERROR "XLS_REPO_ROOT(repo 根)未指定 — 由 builder/xls.sh 傳入")')
        w('endif()')
        w('if(NOT XLS_GEN_ROOT)')
        w('  get_filename_component(XLS_GEN_ROOT "${CMAKE_CURRENT_LIST_DIR}/gen" ABSOLUTE)')
        w('endif()')
        # or-tools 的 pb.h 用 OR_PROTO_DLL(非 Windows = 空;上游 cpp.cmake 定義)
        # — XLS 的 proto 編譯單元直接 include or-tools pb.h,故全專案補定義
        w('add_compile_definitions(OR_PROTO_DLL=)')
        w('# 建置期生成物(protoc 輸出、stdlib_builtins.inc、delay/area lookup .cc)')
        w('set(XLS_BUILD_GEN "${CMAKE_BINARY_DIR}/xls-gen" CACHE PATH "")')
        w('file(MAKE_DIRECTORY "${XLS_BUILD_GEN}")')
        w('')
        w('include_directories(')
        # abseil 相容層(down_cast 等;見 tools/xls_compat_include/)須排在 absl 前
        w('  "${XLS_REPO_ROOT}/tools/xls_compat_include"')
        w('  "${XLS_VENDOR_ROOT}/bazel-runfiles"  # bazel runfiles(rules_cc 實作)')
        w('  "${XLS_VENDOR_ROOT}/googletest/googletest/include"  # gtest_prod.h(header-only)')
        w('  "${XLS_SOURCE_ROOT}"')
        w('  "${XLS_GEN_ROOT}"')
        w('  "${XLS_BUILD_GEN}"')
        w('  "${XLS_VENDOR_ROOT}/cppitertools"  # cppitertools(header-only)')
        w(')')
        w('')
        w('find_package(absl REQUIRED)')
        w('find_package(re2 CONFIG REQUIRED)')
        w('find_package(ortools CONFIG REQUIRED)')  # ortoolsConfig 自帶 find_dependency(protobuf)
        w('# boringssl:只有 libcrypto 有用(big_int 的 BN);include + 靜態庫直指')
        w('if(NOT TARGET boringssl::crypto)')
        w('  add_library(boringssl::crypto STATIC IMPORTED)')
        w('  set_target_properties(boringssl::crypto PROPERTIES')
        w('    IMPORTED_LOCATION "${XLS_LIBS_ROOT}/boringssl/lib/libcrypto.a"')
        w('    INTERFACE_INCLUDE_DIRECTORIES "${XLS_LIBS_ROOT}/boringssl/include")')
        w('endif()')
        w('# z3:stage config 的 IMPORTED_LOCATION 記錄 usr/lib(prefix=/ + '
          'GNUInstallDirs 歷史)→')
        w('# 自製 imported target 直指 stage lib(見 docs/pitfalls.md z3 條目)')
        w('if(NOT TARGET z3::libz3)')
        w('  find_library(XLS_Z3_LIB NAMES z3 HINTS "${XLS_STAGE_ROOT}/lib")')
        w('  add_library(z3::libz3 STATIC IMPORTED)')
        w('  set_target_properties(z3::libz3 PROPERTIES')
        w('    IMPORTED_LOCATION "${XLS_Z3_LIB}"')
        w('    INTERFACE_INCLUDE_DIRECTORIES "${XLS_STAGE_ROOT}/include")')
        w('endif()')
        w('find_program(XLS_PROTOC protoc REQUIRED)')  # xls.sh 以 CMAKE_PROGRAM_PATH 指到 stage protoc
        w('')
        w('get_target_property(XLS_PROTOBUF_INCLUDE protobuf::libprotobuf INTERFACE_INCLUDE_DIRECTORIES)')
        w('# json11(yosys_util 的 JSON 解析;header+cpp 兩檔)')
        w('add_library(json11 OBJECT')
        w('  "${XLS_VENDOR_ROOT}/json11/libs/json11/json11.cpp")')
        w('target_include_directories(json11 PUBLIC "${XLS_VENDOR_ROOT}/json11")')
        w('')
        w('# bazel runfiles(rules_cc 0.2.25 實作;XLS 經 compat alias 使用)')
        w('add_library(bazel__runfiles OBJECT')
        w('  "${XLS_VENDOR_ROOT}/bazel-runfiles/tools/cpp/runfiles/runfiles_src.cc")')
        w('')
        w('# ---- protos:protoc 一次編一支(cpp)---------------------------------')
        # googleapis field_behavior:XLS 的 proto import 它;descriptor 註冊需要
        # 它的 .pb.cc 進 binary → 統一 object lib,_collect 對每個 binary 注入
        w('add_custom_command(')
        w('  OUTPUT ${XLS_BUILD_GEN}/google/api/field_behavior.pb.cc')
        w('         ${XLS_BUILD_GEN}/google/api/field_behavior.pb.h')
        w('  COMMAND ${XLS_PROTOC} -I ${XLS_VENDOR_ROOT}/googleapis'
          ' -I ${XLS_PROTOBUF_INCLUDE} --cpp_out=${XLS_BUILD_GEN}'
          ' ${XLS_VENDOR_ROOT}/googleapis/google/api/field_behavior.proto')
        w('  DEPENDS ${XLS_VENDOR_ROOT}/googleapis/google/api/field_behavior.proto')
        w('  COMMENT "protoc google/api/field_behavior.proto"')
        w('  VERBATIM)')
        w('add_library(googleapis__field_behavior_proto OBJECT')
        w('  ${XLS_BUILD_GEN}/google/api/field_behavior.pb.cc)')
        w('target_link_libraries(googleapis__field_behavior_proto PUBLIC protobuf::libprotobuf)')
        w('')
        w('')
        # pprof profile.proto(pass profiling;與 field_behavior 同款處理)
        w('add_custom_command(')
        w('  OUTPUT ${XLS_BUILD_GEN}/proto/profile.pb.cc ${XLS_BUILD_GEN}/proto/profile.pb.h')
        w('  COMMAND ${XLS_PROTOC} -I ${XLS_VENDOR_ROOT}/pprof'
          ' -I ${XLS_PROTOBUF_INCLUDE} --cpp_out=${XLS_BUILD_GEN}'
          ' ${XLS_VENDOR_ROOT}/pprof/proto/profile.proto')
        w('  DEPENDS ${XLS_VENDOR_ROOT}/pprof/proto/profile.proto')
        w('  COMMENT "protoc proto/profile.proto"')
        w('  VERBATIM)')
        w('add_library(pprof__profile_proto OBJECT')
        w('  ${XLS_BUILD_GEN}/proto/profile.pb.cc)')
        w('target_link_libraries(pprof__profile_proto PUBLIC protobuf::libprotobuf)')
        w('')
        # proto_library 目標
        emitted_labels = set()  # alias 後同一 Target 可能佔多個 key → 依 label 去重
        protos = [t for t in clo.visited.values() if t.kind == 'proto_library']
        for t in protos:
            if t.label in emitted_labels:
                continue
            emitted_labels.add(t.label)
            cn = cmake_name(t)
            srcs = []
            for kind, val in self.target_sources(t):
                if kind == 'file':
                    srcs.append(val)
                elif kind == 'dep':
                    raise SystemExit(f'proto_library {t.label} 有 target srcs: {val}')
            w(f'# {t.label}')
            for s in srcs:
                out_cc = f'${{XLS_BUILD_GEN}}/{s[:-6]}.pb.cc'  # .proto → .pb.cc
                out_h = f'${{XLS_BUILD_GEN}}/{s[:-6]}.pb.h'
                w(f'set(OUTS_{cn} {out_cc} {out_h})')
                w(f'add_custom_command(OUTPUT {out_cc} {out_h}')
                # VERBATIM 模式:args 內不可手動加引號(會變字面字元)
                # ortools/googleapis 的 proto 從 vendor 樹(非建置副本)取;
                # ortools include 供 XLS proto 的 import 生成碼引用 math_opt pb.h
                w(f'  COMMAND ${{XLS_PROTOC}} -I ${{XLS_SOURCE_ROOT}} -I ${{XLS_BUILD_GEN}}'
                  f' -I ${{XLS_VENDOR_ROOT}}/ortools -I ${{XLS_VENDOR_ROOT}}/googleapis'
                  f' -I ${{XLS_ORTOOLS_INCLUDE}} -I ${{XLS_PROTOBUF_INCLUDE}}'
                  f' --cpp_out=${{XLS_BUILD_GEN}} ${{XLS_SOURCE_ROOT}}/{s}')
                w(f'  DEPENDS ${{XLS_SOURCE_ROOT}}/{s}')
                w(f'  COMMENT "protoc {s}"')
                w(f'  VERBATIM)')
            w(f'add_custom_target({cn}_gen DEPENDS ${{OUTS_{cn}}})')
            w(f'add_library({cn} STATIC)')
            w(f'add_dependencies({cn} {cn}_gen)')
            w(f'set_source_files_properties(${{OUTS_{cn}}} PROPERTIES GENERATED TRUE)')
            w(f'target_sources({cn} PRIVATE ${{OUTS_{cn}}})')
            w(f'target_include_directories({cn} PUBLIC "${{XLS_BUILD_GEN}}"'
              f' "${{XLS_ORTOOLS_INCLUDE}}")')
            # .pb.cc 編譯需要 protobuf headers;link 由消費端(cc_proto)承擔
            w(f'target_link_libraries({cn} PUBLIC protobuf::libprotobuf)')
            for dep in attr_list(t, 'deps'):
                for md in self.map_dep(dep, t.pkg):
                    if md.startswith('xls__'):
                        w(f'add_dependencies({cn} {md}_gen)')
            w('')
        w('# ---- cc_proto_library:產物 .pb.cc 編譯 --------------------------------')

        # genrule:stdlib_builtins.inc(host tool + stdlib .x 檔)
        gr = clo.visited.get('xls/dslx:stdlib_builtins_inc')
        if gr is not None:
            cn_tool = 'xls__xls__dslx__generate_stdlib_builtins_main'
            x_files = []
            for s in attr_list(gr, 'srcs'):
                if s.startswith('//') or ':' in s:
                    p, n = clo.resolve(s, gr.pkg)
                    fg = clo.visited.get(f'{p}:{n}')
                    if fg is not None and fg.kind == 'filegroup':
                        for f in attr_list(fg, 'srcs'):
                            if f.startswith('GLOB:'):
                                # glob(["*.x"]) → 檔案系統展開(相對 filegroup 所在 pkg)
                                pat = re.findall(r'"([^"]+)"', f[5:])
                                for pt in pat:
                                    x_files += sorted(
                                        str(pp.relative_to(self.xls_root)) for pp in
                                        (self.xls_root / fg.pkg).glob(pt))
                            elif ':' not in f and not f.startswith('//'):
                                x_files.append(f'{fg.pkg}/{f}')
            q = lambda s: f'${{XLS_SOURCE_ROOT}}/{s}'  # noqa: E731
            w('# genrule stdlib_builtins_inc:generate_stdlib_builtins_main <out> <x_files...>')
            w('add_custom_command(')
            w('  OUTPUT ${XLS_BUILD_GEN}/xls/dslx/stdlib_builtins.inc')
            w(f'  COMMAND $<TARGET_FILE:{cn_tool}> ${{XLS_BUILD_GEN}}/xls/dslx/stdlib_builtins.inc'
              + ('' if not x_files else ' ' + ' '.join(q(x) for x in x_files)))
            w('  DEPENDS %s %s' % (cn_tool, ' '.join(q(x) for x in x_files)))
            w('  COMMENT "gen stdlib_builtins.inc"')
            w('  VERBATIM)')
            w('add_custom_target(stdlib_builtins_inc_gen DEPENDS ${XLS_BUILD_GEN}/xls/dslx/stdlib_builtins.inc)')
            w('')

        for t in [t for t in clo.visited.values() if t.kind == 'cc_proto_library']:
            if t.label in emitted_labels:
                continue
            emitted_labels.add(t.label)
            cn = cmake_name(t)
            actual = _scalar_str(t.attrs.get('actual', ''))
            if not actual:
                # 上游 cc_proto_library 由 macro 展開:srcs 為空,deps 指向 proto_library
                deps = [self.map_dep(d, t.pkg) for d in attr_list(t, 'deps')]
                flat = [x for lst in deps for x in lst if x.startswith('xls__')]
                w(f'# {t.label}(cc_proto of {flat})')
                w(f'add_library({cn} INTERFACE)')
                for f in flat:
                    w(f'target_link_libraries({cn} INTERFACE {f})')
                    w(f'add_dependencies({cn} {f}_gen)')
                w(f'target_link_libraries({cn} INTERFACE protobuf::libprotobuf)')
                w(f'target_include_directories({cn} INTERFACE "${{XLS_BUILD_GEN}}")')
                w('')
                continue
            # alias 形態
            mapped = self.map_dep(actual, t.pkg)
            w(f'# {t.label} → {actual}')
            w(f'add_library({cn} INTERFACE)')
            for md in mapped:
                w(f'target_link_libraries({cn} INTERFACE {md})')
            w('')

        w('# ---- 一般 cc 目標 ------------------------------------------------------')
        compiled = [t for t in clo.visited.values()
                    if t.kind in ('cc_library', 'cc_binary', 'xls_pass',
                                  'xls_codegen_pass', 'delay_model', 'area_model',
                                  'xls_cc_embed_data')]
        for t in compiled:
            if t.label in emitted_labels:
                continue
            emitted_labels.add(t.label)
            cn = cmake_name(t)
            srcs = []
            glob_rules = []
            extra = []
            for kind, val in self.target_sources(t):
                if kind == 'file':
                    srcs.append(val)
                elif kind == 'glob':
                    glob_rules.append(val)
                else:
                    dep_target = self.clo.resolve(val, t.pkg)
                    if dep_target:
                        lab = f'{dep_target[0]}:{dep_target[1]}'
                        dt = self.clo.visited.get(lab)
                        if dt and dt.kind == 'filegroup':
                            for fs in attr_list(dt, 'srcs'):
                                if ':' not in fs and not fs.startswith('//'):
                                    srcs.append(f'{dt.pkg}/{fs}')
                            continue
                        if dt and dt.kind in ('proto_library', 'cc_proto_library'):
                            extra.append(cmake_name(dt))
                            continue
                        raise SystemExit(f'{t.label}: srcs 依賴非 filegroup target {lab}')
            # xls_cc_embed_data:data 來源是 cc_binary(如 subprocess_helper)的
            # bytes → custom_command 先建 binary 再跑 emitter;configure 期不需存在
            if t.kind == 'xls_cc_embed_data':
                data_dep = attr_list(t, 'data')
                assert len(data_dep) == 1, f'{t.label}: data attr 異常 {data_dep}'
                dd = self.map_dep(data_dep[0], t.pkg)
                assert len(dd) == 1, f'{t.label}: data dep 映射異常 {dd}'
                srcs.append(f'"${{XLS_BUILD_GEN}}/{t.pkg}/{t.name}_embedded.cc"')
                w(f'# {t.label}(embedded data;custom command = emitter)')
                w('add_custom_command(')
                w(f'  OUTPUT "${{XLS_BUILD_GEN}}/{t.pkg}/{t.name}_embedded.cc"')
                w(f'         "${{XLS_BUILD_GEN}}/{t.pkg}/{t.name}_embedded.h"')
                w(f'  COMMAND ${{XLS_PY}} ${{XLS_REPO_ROOT}}/tools/xls_embed_data_emitter.py')
                w(f'      --namespace xls --accessor get_{t.name}')
                w(f'      --data_file $<TARGET_FILE:{dd[0]}>')
                w(f'      --output_header ${{XLS_BUILD_GEN}}/{t.pkg}/{t.name}_embedded.h')
                w(f'      --output_source ${{XLS_BUILD_GEN}}/{t.pkg}/{t.name}_embedded.cc')
                w(f'  DEPENDS {dd[0]}')
                w('  COMMENT "embed data for %s"' % t.label)
                w('  VERBATIM)')
            # delay/area model:巨集展開(build_defs.bzl)——srcs 只有產生的
            # lookup .cc(textproto 是產生器輸入,不可當源碼);deps 是巨集內
            # 寫死的清單(BUILD 呼叫點的 kwargs 只有 visibility)
            ESTIMATOR_DEPS = [
                '@abseil-cpp//absl/container:flat_hash_set',
                '@abseil-cpp//absl/log:check',
                '@abseil-cpp//absl/memory',
                '@abseil-cpp//absl/status',
                '@abseil-cpp//absl/status:statusor',
                '//xls/common:module_initializer',
                '//xls/common/status:status_macros',
                '//xls/ir',
            ]
            if t.kind in ('delay_model', 'area_model'):
                srcs = [x for x in srcs if x.endswith('.cc')]
                srcs.append(f'"${{XLS_BUILD_GEN}}/{t.pkg}/{t.name}.cc"')
                extra += self.map_dep('//xls/estimators/delay_model:delay_estimator'
                                      if t.kind == 'delay_model' else
                                      '//xls/estimators/area_model:area_estimator',
                                      t.pkg)
                for d in ESTIMATOR_DEPS:
                    extra += self.map_dep(d, t.pkg)
                w(f'# {t.label}(lookup .cc 由 builder/xls.sh configure 期產生)')
            has_linkstamp = False
            if t.kind in ('xls_pass', 'xls_codegen_pass'):
                srcs.append(f'gen/{t.pkg}/{t.name}_registration.cc')
            # bazel linkstamp(bazel stamping 期編入每個 binary)— 我們編進
            # 該 target 的物件,BUILD_EMBED_LABEL 以空字串定義(無 stamping)
            for ls in attr_list(t, 'linkstamp'):
                srcs.append(f'{t.pkg}/{ls}')
                has_linkstamp = True
            # genrule 產物:builtin_stubs.h 已 commit 在 gen/;其餘指到建置期 gen
            # (checked-in .inc 是 XLS_SOURCE_ROOT 檔,不重映射)
            remapped = []
            for s in srcs:
                if s.startswith('"$'):  # 已是字面 ${} 形態
                    remapped.append(s)
                    continue
                if s in self.clo.buildgen_outputs:
                    remapped.append(f'"${{XLS_BUILD_GEN}}/{s}"')
                elif s.startswith('gen/'):
                    remapped.append(f'"${{XLS_GEN_ROOT}}/{s[4:]}"')
                else:
                    remapped.append(f'"${{XLS_SOURCE_ROOT}}/{s}"')
            srcs = remapped
            if not srcs and t.kind in ('cc_library', 'xls_pass',
                                       'xls_codegen_pass'):
                # header-only cc_library(hdrs only)→ INTERFACE,不產物件
                w(f'# {t.label} (header-only)')
                w(f'add_library({cn} INTERFACE)')
                deps = []
                for dep in attr_list(t, 'deps'):
                    deps += self.map_dep(dep, t.pkg)
                seen = set()
                for d in deps:
                    if d in seen:
                        continue
                    seen.add(d)
                    w(f'target_link_libraries({cn} INTERFACE {d})')
                w('')
                continue
            w(f'# {t.label}')
            if t.kind == 'cc_binary':
                w(f'add_executable({cn}')
            else:
                w(f'add_library({cn} OBJECT')
            for s in srcs:
                w(f'  {s}')
            w(')')
            for gr in glob_rules:
                base = gr.split(',')[0].strip()
                base = base.strip('"')
                w(f'file(GLOB {cn}_GLOB RELATIVE "${{XLS_SOURCE_ROOT}}" "${{XLS_SOURCE_ROOT}}/{t.pkg}/{base}")')
                w(f'target_sources({cn} PRIVATE ${{XLS_SOURCE_ROOT}}/${{{cn}_GLOB}})')
            # hdrs/srcs 以 label 引用 genrule 輸出(如 :stdlib_builtins.inc)→
            # 編譯期依賴要手動掛到對應 custom target
            for h in attr_list(t, 'hdrs') + attr_list(t, 'srcs'):
                if h.startswith('//') or ':' in h:
                    hp, hn = clo.resolve(h, t.pkg)
                    if hp in clo.outs_index and hn in clo.outs_index[hp]:
                        genrule_label = clo.outs_index[hp][hn]
                        gen_target = clo.visited.get(genrule_label)
                        if genrule_label == 'xls/dslx:stdlib_builtins_inc':
                            w(f'add_dependencies({cn} stdlib_builtins_inc_gen)')
                        break
            deps = []
            for dep in attr_list(t, 'deps'):
                deps += self.map_dep(dep, t.pkg)
            for e in extra:
                deps.append(e)
            if has_linkstamp:
                w(f'target_compile_definitions({cn} PRIVATE "BUILD_EMBED_LABEL=\\"\\"")')
            seen = set()
            for d in deps:
                if d in seen:
                    continue
                seen.add(d)
                w(f'target_link_libraries({cn} PUBLIC {d})')
            if t.kind == 'xls_cc_embed_data' and 'absl::span' not in seen:
                w('target_link_libraries(%s PUBLIC absl::span)' % cn)
            w('')
            if t.kind == 'cc_binary':
                # binary:收所有傳遞 xls object 庫的物件 + 外部庫
                objs = self.transitive_objects(t)
                w(f'target_sources({cn} PRIVATE ' +
                  ' '.join(f'$<TARGET_OBJECTS:{o}>' for o in objs) + ')')
                ext = self.transitive_ext(t)
                if ext:
                    w(f'target_link_libraries({cn} PRIVATE ' + ' '.join(sorted(ext)) + ')')
                w('')
        # registry / group / alias 類(interface)
        w('# ---- 聚合/alias 類(interface)----------------------------------------')
        for t in clo.visited.values():
            if t.kind in ('xls_pass_registry', 'xls_codegen_pass_registry',
                          'estimator_model_group', 'xls_default_pass_registry',
                          'xls_default_codegen_pass_registry', 'alias',
                          'xls_dslx_library', 'xls_default_delay_models',
                          'xls_default_area_models'):
                if t.label in emitted_labels:
                    continue
                emitted_labels.add(t.label)
                cn = cmake_name(t)
                deps = []
                passes = attr_list(t, 'passes') + attr_list(t, 'models')
                actual = _scalar_str(t.attrs.get('actual', ''))
                if actual:
                    deps += self.map_dep(actual, t.pkg)
                for p in passes:
                    deps += self.map_dep(p, t.pkg)
                for dep in attr_list(t, 'deps'):
                    deps += self.map_dep(dep, t.pkg)
                w(f'# {t.label} ({t.kind})')
                w(f'add_library({cn} INTERFACE)')
                seen = set()
                for d in deps:
                    if d in seen:
                        continue
                    seen.add(d)
                    w(f'target_link_libraries({cn} INTERFACE {d})')
                w('')

        # binaries 的收尾(workspace 慣例)
        (self.out_dir / 'CMakeLists.txt').write_text('\n'.join(L) + '\n')
        if self.unhandled:
            print('UNHANDLED:', self.unhandled, file=sys.stderr)

    # ---- binary 的傳遞物件/外部庫收集 -----------------------------------------
    def _collect(self, t, objs, ext, seen):
        lab = t.label
        if lab in seen:
            return
        seen.add(lab)
        cn = cmake_name(t)
        if t.kind in ('cc_library', 'xls_pass', 'xls_codegen_pass',
                      'delay_model', 'area_model', 'xls_cc_embed_data'):
            # header-only(hdrs only)→ INTERFACE,無物件
            has_srcs = (bool(attr_list(t, 'srcs'))
                        or t.kind in ('delay_model', 'area_model',
                                      'xls_cc_embed_data'))
            if has_srcs:
                objs.add(cn)
        dep_labels = attr_list(t, 'deps')
        if 'actual' in t.attrs:  # alias → 跟到實體 target
            dep_labels += attr_list(t, 'actual')
        for key in AGGREGATE_ATTRS:
            if key in t.attrs:
                dep_labels += attr_list(t, key)
        for dep in dep_labels:
            ext_deps = self.map_dep(dep, t.pkg)
            for e in ext_deps:
                if not e.startswith('xls__'):
                    ext.add(e)
                else:
                    r = self.clo.resolve(dep, t.pkg)
                    if r:
                        dt = self.clo.visited.get(f'{r[0]}:{r[1]}')
                        if dt is not None:
                            self._collect(dt, objs, ext, seen)
            r = self.clo.resolve(dep, t.pkg)
            if r:
                dt = self.clo.visited.get(f'{r[0]}:{r[1]}')
                if dt is not None and dt.kind in ('cc_library', 'xls_pass',
                                                  'xls_codegen_pass',
                                                  'delay_model', 'area_model',
                                                  'xls_cc_embed_data',
                                                  'estimator_model_group',
                                                  'xls_pass_registry',
                                                  'xls_codegen_pass_registry'):
                    self._collect(dt, objs, ext, seen)

    def transitive_objects(self, t):
        objs, ext, seen = set(), set(), set()
        self._collect(t, objs, ext, seen)
        # google/api/field_behavior descriptor 註冊:三個主工具注入;host tool 免
        if t.name != 'generate_stdlib_builtins_main':
            objs.add('googleapis__field_behavior_proto')
            objs.add('pprof__profile_proto')
        return sorted(objs)

    def transitive_ext(self, t):
        objs, ext, seen = set(), set(), set()
        self._collect(t, objs, ext, seen)
        return sorted(ext)


if __name__ == '__main__':
    main()
