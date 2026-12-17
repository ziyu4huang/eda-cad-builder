#!/usr/bin/env bash
# fftw — FFTW 3(靜態;→ _libs/fftw,建置期依賴):ngspice `fft` 指令的後端。
# 官方 ADB verifier image 的 ngspice 連 libfftw3;無 FFTW 的 ngspice `fft` 走內建實作,
# 矩形窗下的頻譜行為不同(頻譜純度 / IIP3 檢查不可比)→ 與官方組態對齊。
# - ngspice configure 的 --with-fftw3(預設 yes)靠 AC_CHECK_HEADERS / AC_CHECK_LIB 找
#   fftw3.h / libfftw3:CPPFLAGS / LDFLAGS 由 ngspice.sh 指到這裡,絕不解析到系統標頭
# - 只要雙精度 libfftw3(ngspice 用 fftw_plan_dft_1d / r2c / c2r);靜態連進 ngspice binary,
#   runtime 不多一條 shared lib 路徑契約
# - release tarball 的 AC_CONFIG_FILES 列了 tests/、doc/、mpi/、libbench2/ → 這些目錄不可 slim
# - AM_MAINTAINER_MODE 預設關(configure --help 只有 --enable-maintainer-mode)→ 不需
#   touch 鏈;git 傳輸後的 mtime 偏移不會觸發重生
# 授權 GPL-2.0-or-later;ngspice 為 BSD/GPL 雙授權 → 連結後的 ngspice binary 以 GPL 面發佈
set -e
cd "$(prepare_src fftw)"

./configure --prefix="$LIBS_ROOT/fftw" \
    --disable-shared \
    --enable-static \
    --disable-fortran \
    CFLAGS="-O2 -fPIC"
make -j"$NPROC" >/dev/null
make install >/dev/null

# 驗證:標頭 + 靜態庫 + ngspice 實際用到的進入點(nm 輸出寫檔再 grep — 鐵則 5;
# macOS 的 Mach-O 符號帶前導底線,ELF 不帶)
[ -f "$LIBS_ROOT/fftw/include/fftw3.h" ] || { echo "fftw3.h 缺" >&2; exit 1; }
[ -f "$LIBS_ROOT/fftw/lib/libfftw3.a" ] || { echo "libfftw3.a 缺" >&2; exit 1; }
nm "$LIBS_ROOT/fftw/lib/libfftw3.a" > nm.txt 2>/dev/null || true
for sym in fftw_plan_dft_1d fftw_plan_dft_r2c_1d fftw_plan_dft_c2r_1d fftw_execute; do
    grep -qE " T _?${sym}\$" nm.txt || { echo "libfftw3.a 缺符號 $sym" >&2; exit 1; }
done
rm -f nm.txt
echo "fftw static lib smoke OK"
