// XLS 離線建置相容層 — bazel @z3 的 include 路徑(z3/src/api/z3.h)對映到
// stage 安裝版 include/z3.h(見 builder/z3.sh 的 prefix=/ 安裝)。
#pragma once
#include_next "z3.h"
