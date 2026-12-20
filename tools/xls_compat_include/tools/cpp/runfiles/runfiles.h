// XLS 離線建置相容層 — bazel runfiles C++ 庫。
//
// XLS(v0.0.0-10303)expect `bazel::tools::cpp::runfiles::Runfiles`(bazel 8 的
// forwarder header);真實作在 rules_cc(vendor/src/bazel-runfiles,pin 0.2.25 =
// XLS MODULE 的 rules_cc pin)。此 header 經 include_directories 排序疊在 vendor
// 之前,include_next 取真 header,再補 bazel 命名空間 alias。
#pragma once

#include_next "tools/cpp/runfiles/runfiles.h"

namespace bazel {
namespace tools {
namespace cpp {
namespace runfiles {
// bazel 8 forwarder header 的等價 alias
using rules_cc::cc::runfiles::Runfiles;
}  // namespace runfiles
}  // namespace cpp
}  // namespace tools
}  // namespace bazel
