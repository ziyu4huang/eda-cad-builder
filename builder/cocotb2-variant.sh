#!/usr/bin/env bash
# cocotb2-variant — E4 腳手架:cocotb 2.0.1 + pytest 8.3.2(+iniconfig/pluggy/
# packaging)side-install 到 _variants/cocotb2(PYTHONPATH 前綴切換;不進
# stage/pack;§3.3 多版本並存 = 鑑別腳手架,消解即拆。docs/cvdp-plan-v1.md §3)。
#
# 裝法(stage 無 pip;離線契約禁 pip install 觸網):以 setuptools.build_meta
# 直接建 wheel → zipfile 解壓。wheel 佈局 = 最終佈局,VPI .so 落位正確;
# entry-point console scripts 不落地 → 一律走 `python -m pytest`(cocotb 2 的
# pytest plugin 經 dist-info entry_points 由 importlib.metadata 載入,不受影響)。
# cocotb 2 runtime 依賴 = find_libpython(stage unit A 已有;PYTHONPATH 前綴
# 不隔離 sys.path)。VPI 模組連 stage shared libpython(與 pypkgs 的 cocotb
# 1.9.2 同契約;consumer 端 LD_LIBRARY_PATH 已涵蓋)。
set -e
V="$REPO_ROOT/_variants/cocotb2"
PY="$STAGE_ROOT/bin/python3"
rm -rf "$V"; mkdir -p "$V"

build_install() { # <pkg> — 依 [build-system] 分派 backend,建 wheel → 解壓進 variant
    local pkg="$1" src backend mod wheel
    src="$(prepare_src "$pkg")"
    # setuptools 79 強制 PEP 639:pyproject [project] classifiers 帶舊式
    # 「License :: OSI Approved :: …」即 InvalidConfigError(pyprojecttoml 路徑
    # 專屬;setup.cfg classifiers 走經典路徑不受影響)。patch 副本不動 vendor
    # 真相 — 無此行時 sed 為 no-op。
    sed_i '/License :: OSI Approved/d' "$src/pyproject.toml" 2>/dev/null || true
    # backend 分派:只接 setuptools / flit_core(兩者 stage 或 vendor 自含;
    # hatchling 依賴樹(hatch-vcs/setuptools-scm)不進 scaffold — 選題版本時避開)
    backend="$(grep -m1 '^build-backend' "$src/pyproject.toml" 2>/dev/null \
        | sed 's/.*= *"//; s/".*//' || true)"   # || true:grep 無 match × pipefail
        # × set -e = assignment 靜默死(pitfalls 的 command substitution 教訓)
    [ -n "$backend" ] || backend="setuptools.build_meta"   # 老派 setup.py 專案(setuptools 隱含)
    if [ "$pkg" = setuptools_scm ]; then
        # 自舉悖論:它的 pyproject 用 dynamic version + 本地 wrapper attr(要 import
        # 尚未裝好的自己)→ 副本 patch 成 static 版本;PKG-INFO 已帶 8.1.0,純文字替換
        "$PY" -c 'import sys
p = sys.argv[1]
s = open(p).read()
new = s.replace("dynamic = [\n  \"version\",\n]", "version = \"8.1.0\"")
assert new != s, "setuptools_scm pyproject dynamic-version 形狀變了,patch 要跟著改"
open(p, "w").write(new)' "$src/pyproject.toml"
    fi
    case "$backend" in
        # *build_meta*:含「setuptools.build_meta:<attr>」變體,以及 setuptools_scm
        # 的本地 wrapper backend「_own_version_helper:build_meta」(backend-path
        # 指自身檔案,只為解「用自己的版本」自舉悖論 — 標準 setuptools 路徑照樣可建)
        *build_meta*)        mod="setuptools.build_meta" ;;
        flit_core.buildapi)  mod="flit_core.buildapi" ;;
        *) die "cocotb2-variant:$pkg backend「${backend:-無}」未支援(見 builder 註解)" ;;
    esac
    # build_wheel 的 stdout = setuptools 的嘮叨建置 log + 最後一行 wheel 檔名
    # (flit_core 安靜,setuptools 多話)→ 只取最後一行
    out="$(cd "$src" && mkdir -p dist/wheel && "$PY" -c "import $mod as m; print(m.build_wheel('dist/wheel'))")"
    wheel="$(printf '%s\n' "$out" | tail -n 1)"
    step "$pkg($backend) → $(basename "$wheel")"
    "$PY" -c 'import zipfile, sys; zipfile.ZipFile(sys.argv[1]).extractall(sys.argv[2])' \
        "$src/dist/wheel/$wheel" "$V"
}

# 裝序:flit_core(建 packaging 用)→ packaging(setuptools-scm 的 runtime 依賴)
# → setuptools_scm(iniconfig/pluggy 的 use_scm_version)→ 其餘。
# PYTHONPATH 前綴讓每步 build 看得見已裝好的伙伴(均純 python,無 self-import 風險)。
export PYTHONPATH="$V:${PYTHONPATH:-}"
for pkg in flit_core packaging setuptools_scm iniconfig pluggy pytest cocotb2; do
    build_install "$pkg"
done

# smoke:PYTHONPATH 前綴下版本可辨(cocotb/pytest 取自 variant,版本釘死)
PYTHONPATH="$V" "$PY" -c "
import cocotb, pytest, pluggy, iniconfig, packaging
assert cocotb.__version__ == '2.0.1', cocotb.__version__
assert pytest.__version__ == '8.3.2', pytest.__version__
print('cocotb2-variant OK: cocotb', cocotb.__version__, '| pytest', pytest.__version__)
"
step "cocotb2-variant 完成 → $V"
