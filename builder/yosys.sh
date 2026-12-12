#!/usr/bin/env bash
# yosys — RTL 綜合核心(yosys-0.44 用 Makefile 建置;含樹內 ABC)
# readline/zlib 連 vendored 靜態庫;flex/bison/pkg-config 用 _toolchain。
set -e
cd "$(prepare_src yosys)"

# Makefile 以 `python3 -c ""` 探測直譯器(生成 simlib_help.inc 等);裸機無 python3
# 會退回 `python` → Error 127 → PATH 前置套件 python(self-contained)
export PATH="$STAGE_ROOT/bin:$PATH"

# vendored readline/zlib/libffi/tcl 優先於系統/brew(離線機一致性)
# 注意:yosys Makefile 用 LINKFLAGS(非 LDFLAGS);env 值會排在 brew -L 之前,
# 確保 -lreadline/-lz/-lffi/-ltcl 命中 vendored 靜態庫而非 brew dylib(否則套件不可搬遷)
export CXXFLAGS="-I$LIBS_ROOT/zlib/include -I$LIBS_ROOT/readline/include -I$LIBS_ROOT/libffi/include -I$LIBS_ROOT/tcl/include ${CXXFLAGS:-}"
export LINKFLAGS="-L$LIBS_ROOT/zlib/lib -L$LIBS_ROOT/readline/lib -L$LIBS_ROOT/libffi/lib -L$LIBS_ROOT/tcl/lib ${LINKFLAGS:-}"
# darwin:static libtcl8.6.a 引用 CoreFoundation/CoreServices(與 OpenSTA 同坑)
if [ "$ARCH_BASE" = "darwin" ]; then
    export LINKFLAGS="-framework CoreFoundation -framework CoreServices $LINKFLAGS"
fi
# libffi 的 .pc(vendored)給 Makefile 的 pkg-config 呼叫;BREW_PREFIX 清空避免
# darwin 上 Makefile 把 brew libffi 前置到 PKG_CONFIG_PATH(會連到 brew dylib)
export PKG_CONFIG_PATH="$LIBS_ROOT/libffi/lib/pkgconfig:${PKG_CONFIG_PATH:-}"

case "$ARCH_BASE" in
    darwin) make config-clang ;;
    *)      make config-gcc ;;
esac

# vendored 樹無 .git:以「tarball 來源」標記通過 check-git-abc
# (Makefile 視非佔位符 .gitcommit 為 release tarball 佈局)
echo "vendored" > abc/.gitcommit

# Phase 2:ENABLE_TCL=1 + ENABLE_PLUGINS=1(vendored tcl 8.6 / libffi 全靜態連結)
# TCL_VERSION 固定,避免 Makefile 以不存在的 tclsh 探測;TCL_INCLUDE/TCL_LIBS 指向 vendored
# darwin:LINK_CURSES=1(vendored readline 的 tgetstr/tputs 需連 libcurses;ABC 亦同)
# linux:ENABLE_READLINE=0 — 離線 Linux 通常無 ncurses/termcap dev,readline 靜態庫
#        的 curses 依賴無解;捨 readline 換穩定(互動 shell 退步為純 stdin)
# ABC_USE_NO_READLINE=1:同上,ABC 端也不連 readline
case "$ARCH_BASE" in
    darwin) EXTRA_MAKE=(LINK_CURSES=1 "ABCMKARGS+=ABC_USE_NO_READLINE=1") ;;
    *)      EXTRA_MAKE=(ENABLE_READLINE=0 "ABCMKARGS+=ABC_USE_NO_READLINE=1") ;;
esac
COMMON_MAKE=(PREFIX=/ ENABLE_PLUGINS=1 ENABLE_TCL=1 \
    TCL_VERSION=tcl8.6 \
    TCL_INCLUDE="$LIBS_ROOT/tcl/include" \
    TCL_LIBS="-L$LIBS_ROOT/tcl/lib -ltcl8.6" \
    BREW_PREFIX=)
make -j"$NPROC" "${COMMON_MAKE[@]}" "${EXTRA_MAKE[@]}"
make install PREFIX=/ DESTDIR="$OUTPUT_DIR" "${COMMON_MAKE[@]}" "${EXTRA_MAKE[@]}"

# smtbmc 的 bitwuzla 呼叫面:yosys-0.44 smtio 用舊版旗標(--smt2/-i),
# bitwuzla >= 0.8 已移除 → smtbmc 專屬 branch(bitwuzla 無旗標;boolector 維持原樣)
"$STAGE_ROOT/bin/python3" - "$STAGE_ROOT/share/yosys/python3/smtio.py" <<'EOF'
import sys
p = sys.argv[1]
s = open(p).read()
old = """        if self.solver in ["boolector", "bitwuzla"]:
            if self.noincr:
                self.popen_vargs = [self.solver, '--smt2'] + self.solver_opts
            else:
                self.popen_vargs = [self.solver, '--smt2', '-i'] + self.solver_opts"""
new = """        if self.solver == "bitwuzla":
            # bitwuzla >= 0.8:smt2 auto-detected, incremental via push/pop (no flags)
            self.popen_vargs = [self.solver] + self.solver_opts
        elif self.solver in ["boolector"]:
            if self.noincr:
                self.popen_vargs = [self.solver, '--smt2'] + self.solver_opts
            else:
                self.popen_vargs = [self.solver, '--smt2', '-i'] + self.solver_opts"""
assert old in s, "smtio bitwuzla pattern mismatch"
open(p, "w").write(s.replace(old, new))
print("smtio bitwuzla patch OK")
EOF

# mac 上 share 路徑已進 binary;確認 abc 一併裝入
ls -la "$OUTPUT_DIR/bin" | head -10
