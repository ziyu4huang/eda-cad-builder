#!/usr/bin/env bash
# xls — Google XLS HLS(ir_converter_main / opt_main / codegen_main)
# DSLX spec → XLS IR → 優化 IR → Verilog 的離線前端;之後交 yosys/OpenROAD 下游。
#
# 上游 Bazel-only(MODULE.bazel;依賴 grpc/boringssl 等重 deps)→ 離線路線:
#   1. tools/gen_xls_cmake.py 已把 BUILD 閉包轉成 builder/xls-cmake/(commit 產物)
#   2. 本腳本:prepare(複製 vendor → 建置副本)→ grpc 剪除 patch →
#      configure-time python 產生器(delay/area model lookup .cc)→
#      兩段式 cmake(subprocess_helper 先行,再全量)→ install 到 stage
#
# 依賴(全在 stage/_libs):abseil / protobuf(protoc + libprotobuf)/ re2 /
# or-tools(scheduling 的 math_opt)/ z3(LEC+graph coloring);python 側
# absl-py + protobuf runtime + jinja2(builder/pypkgs.sh)。
set -e
src="$(prepare_src xls)"

# grpc 剪除(套在建置副本;vendor pristine)— 見 patches/xls-grpc-cut.patch 與
# patches/README.md:只留 in-process RunSynthesis/RunNextPNR/RunSTA
patch -d "$src" -p1 < "$PATCHES_DIR/xls-grpc-cut.patch"
# vendored abseil 20250512 與 XLS pin(上游用 20260107)的 API 相容補丁
# (升 abseil 會迫使 protobuf→ortools→openroad 整條鏈重編;改 XLS 端一行式便宜)
patch -d "$src" -p1 < "$PATCHES_DIR/xls-abseil-compat.patch"
# StatusOr<T&>:2026 abseil 才有 → 改 owned 值(見 patches/README.md)
patch -d "$src" -p1 < "$PATCHES_DIR/xls-statusor-ref.patch"
# std::strong_ordering 比較器 → absl::strong_ordering(舊 btree 不吃 std 版)
patch -d "$src" -p1 < "$PATCHES_DIR/xls-strong-ordering.patch"
# subprocess.cc 是 Linux-only target(memfd);macOS guard + stub
patch -d "$src" -p1 < "$PATCHES_DIR/xls-subprocess-linux-only.patch"
# gcc 的 most-vexing-parse:宣告參數位置 IrAnnotatorRef(annotate) 被 parse 成
# placeholder 宣告(clang 走 CTAD;見 patches/xls-gcc13-ctad.patch)
patch -d "$src" -p1 < "$PATCHES_DIR/xls-gcc13-ctad.patch"
# in-class template specialization(clang 擴充,gcc 嚴格拒收)→ if constexpr 合併
patch -d "$src" -p1 < "$PATCHES_DIR/xls-inclass-specialization.patch"
# in-class 宣告器帶模板實參(同上 clang 擴充家族;lazy_dag_cache.h)
patch -d "$src" -p1 < "$PATCHES_DIR/xls-inclass-ctor-name.patch"

# absl 20260107 加了 MutexLock(Mutex&) overload;20250512 只有指標版 — 把
# 「以參考(裸識別子)呼叫」的 MutexLock 一律改成取址。負向 lookahead 避開
# 已寫 & 者;已是指標變數的呼叫(罕見)若被誤改會在編譯期現形,屆時個案處理
find "$src/xls" \( -name '*.cc' -o -name '*.h' \) -print0 |
    xargs -0 perl -pi -e 's/\babsl::MutexLock (\w+)\((?!\s*&)([A-Za-z_][A-Za-z0-9_.>:\-]*)\);/absl::MutexLock $1(&$2);/g' 

BUILD_DIR_XLS="$BUILD_DIR/xls-build"
BUILD_GEN="$BUILD_DIR_XLS/xls-gen"
mkdir -p "$BUILD_GEN/py" \
         "$BUILD_GEN/xls/estimators/delay_model" \
         "$BUILD_GEN/xls/estimators/area_model" \
         "$BUILD_GEN/xls/common"

# ---- configure-time 產生器 1:protoc --python_out(estimator model pb2)--------
# python-protobuf runtime 走純 python impl(stage 無 upb C ext)
PY="$STAGE_ROOT/bin/python3"
export PROTOCOL_BUFFERS_PYTHON_IMPLEMENTATION=python
export XLS_BUILD_SOURCE_ROOT="$src"
# xls.common.runfiles 需要 bazel runfiles → shim(PYTHONPATH 前置,免改上游)
export PYTHONPATH="$BUILD_GEN/py:$src:$REPO_ROOT/tools/xls_pyshim"

"$LIBS_ROOT/protobuf/bin/protoc" -I "$src" --python_out="$BUILD_GEN/py" \
    "$src/xls/estimators/estimator_model.proto"

# ---- configure-time 產生器 2:delay/area model lookup .cc(上游 python 腳本)----
# 清單由 tools/gen_xls_cmake.py 產出(builder/xls-cmake/estimator_models.txt):
#   kind \t pkg \t target \t model_name \t precedence \t textproto 相對路徑
step "xls: generate estimator model lookup .cc"
while IFS=$'\t' read -r kind pkg tname model_name precedence proto_path; do
    [ -n "$kind" ] || continue
    case "$kind" in
        delay_model)
            tool="$src/xls/estimators/delay_model/generate_delay_lookup.py"
            args="--model_name=$model_name --precedence=$precedence" ;;
            # (precedence '-' = 無此欄位;IFS tab whitespace 會吞空欄位,見 generator)
        area_model)
            tool="$src/xls/estimators/area_model/generate_area_lookup.py"
            args="--model_name=$model_name" ;;
        *) die "xls: 未知 model kind $kind" ;;
    esac
    out="$BUILD_GEN/$pkg/$tname.cc"
    mkdir -p "$(dirname "$out")"
    if [ "$precedence" = "-" ]; then
        args="$(printf '%s' "$args" | sed 's/ --precedence=-//')"
    fi
    "$PY" "$tool" $args "$src/$proto_path" > "$out" \
        || die "xls: lookup 產生器失敗($kind $model_name)"
done < "$REPO_ROOT/builder/xls-cmake/estimator_models.txt"

# ---- configure-time 產生器 3:預設 pass pipeline 註冊鏈 --------------------------
# 上游 bazel:xls_pass_registry 巨集把 pipeline txtpb 轉 binpb → embed_data →
# pipeline_registration.cc(ModuleInitializer 註冊 default_pipeline)。離線等價:
# (a) pb2(protoc --python_out)→ (b) txtpb→binpb → (c) emitter 內嵌 →
# (d) builder/xls-cmake/gen/ 的 pipeline_registration.cc(generator 預產,commit)
step "xls: pass pipeline 註冊鏈(txtpb → binpb)"
PB2_SRCS="xls/passes/pass_pipeline.proto xls/passes/optimization_pass_pipeline.proto xls/codegen_v_1_5/codegen_pass_pipeline.proto"
for ps in $PB2_SRCS; do
    "$LIBS_ROOT/protobuf/bin/protoc" -I "$src" --python_out="$BUILD_GEN/py" "$src/$ps" \
        || die "xls: pb2 生成失敗($ps)"
done
for pair in "xls/passes:optimization_pass_pipeline.txtpb" \
            "xls/codegen_v_1_5:codegen_pass_pipeline.txtpb"; do
    pkg="${pair%%:*}"; tx="${pair##*:}"
    mkdir -p "$BUILD_GEN/$pkg"
    "$PY" "$REPO_ROOT/tools/xls_txtpb_to_binpb.py" "$BUILD_GEN/py" \
        "$pkg/${tx%.txtpb}.proto" "$src/$pkg/$tx" "$BUILD_GEN/$pkg/${tx%.txtpb}.binpb" \
        || die "xls: txtpb→binpb 失敗($tx)"
done

# ---- cmake configure ----------------------------------------------------------
# CMAKE_PROGRAM_PATH 指到 stage protoc(CMakeLists find_program 用);
# Z3 config 在 stage(prefix=/ 的安裝)→ CMAKE_PREFIX_PATH 前置 $STAGE_ROOT
cmake -B "$BUILD_DIR_XLS" -S "$REPO_ROOT/builder/xls-cmake" \
    -DCMAKE_BUILD_TYPE=Release \
    -DCMAKE_PREFIX_PATH="$STAGE_ROOT;$LIBS_ROOT/abseil;$LIBS_ROOT/protobuf;$LIBS_ROOT/re2;$LIBS_ROOT/ortools" \
    -DCMAKE_PROGRAM_PATH="$LIBS_ROOT/protobuf/bin" \
    -DZLIB_ROOT="$LIBS_ROOT/zlib" \
    -DBZIP2_INCLUDE_DIR="$LIBS_ROOT/bzip2/include" \
    -DBZIP2_LIBRARY_RELEASE="$LIBS_ROOT/bzip2/lib/libbz2.a" \
    -DBZIP2_LIBRARY_DEBUG="$LIBS_ROOT/bzip2/lib/libbz2.a" \
    -DBZIP2_LIBRARIES="$LIBS_ROOT/bzip2/lib/libbz2.a" \
    -DEigen3_DIR="$LIBS_ROOT/eigen/share/eigen3/cmake" \
    -DXLS_SOURCE_ROOT="$src" \
    -DXLS_BUILD_GEN="$BUILD_GEN" \
    -DXLS_VENDOR_ROOT="$SRC_DIR" \
    -DXLS_LIBS_ROOT="$LIBS_ROOT" \
    -DXLS_ORTOOLS_INCLUDE="$LIBS_ROOT/ortools/include" \
    -DXLS_STAGE_ROOT="$STAGE_ROOT" \
    -DXLS_PY="$STAGE_ROOT/bin/python3" \
    -DXLS_REPO_ROOT="$REPO_ROOT"

# ---- 建置(subprocess_helper 的 embed data 走 custom command,自動排序)--------
step "xls: build"
cmake --build "$BUILD_DIR_XLS" -j"$NPROC" \
    --target xls__xls__dslx__ir_convert__ir_converter_main \
             xls__xls__tools__opt_main \
             xls__xls__tools__codegen_main

# ---- install ------------------------------------------------------------------
# bins(命名去前綴:stage bin 即最終工具名)
for pair in "xls__xls__dslx__ir_convert__ir_converter_main:ir_converter_main" \
            "xls__xls__tools__opt_main:opt_main" \
            "xls__xls__tools__codegen_main:codegen_main"; do
    src_bin="$BUILD_DIR_XLS/${pair%%:*}"
    dst="$OUTPUT_DIR/bin/${pair##*:}"
    install -m 755 "$src_bin" "$dst"
done
# DSLX stdlib(ir_converter --dslx_stdlib_path 指此;runtime import 解析用)
mkdir -p "$OUTPUT_DIR/share/xls/dslx/stdlib"
cp "$src"/xls/dslx/stdlib/*.x "$OUTPUT_DIR/share/xls/dslx/stdlib/"

# ---- smoke(建置自證;完整 gate 在 tools/verify.sh)----------------------------
step "xls: smoke"
SMOKE="$(mktemp -d)"
trap 'rm -rf "$SMOKE"' EXIT
cat > "$SMOKE/add3.x" <<'EOF'
fn add3(a: u32, b: u32, c: u32) -> u32 {
    a + b + c
}
EOF
"$OUTPUT_DIR/bin/ir_converter_main" \
    --dslx_stdlib_path="$OUTPUT_DIR/share/xls/dslx/stdlib" \
    --top=add3 "$SMOKE/add3.x" > "$SMOKE/add3.ir"
grep -q '^fn __add3__add3' "$SMOKE/add3.ir" || grep -q 'fn ' "$SMOKE/add3.ir"
"$OUTPUT_DIR/bin/opt_main" "$SMOKE/add3.ir" > "$SMOKE/add3.opt.ir"
"$OUTPUT_DIR/bin/codegen_main" --generator=combinational \
    --output_verilog_path="$SMOKE/add3.v" "$SMOKE/add3.opt.ir" > /dev/null
grep -q 'module __add3__add3' "$SMOKE/add3.v"
step "xls: smoke OK"
