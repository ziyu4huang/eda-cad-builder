// XLS 離線建置相容層 — absl::down_cast 還原。
//
// vendored abseil 20250512(開鏈時的 pin)已移除 down_cast;XLS v0.0.0-10303
// (上游配 abseil 20260107)大量使用。此 header 經 include_directories 排序疊在
// _libs/abseil/include 之前,以 include_next 取得真 absl 的 casts.h(implicit_cast
// / bit_cast),再補回 down_cast 經典實作(Lawson..? 不,這是 Meyers/Chromium
// 式 checked static_cast;abseil 上游 2024 前的版本即此內容)。
// 升級 abseil(≥ 恢復 down_cast 的版本)時整個 tools/xls_compat_include/ 可刪。
#pragma once

#include_next "absl/base/casts.h"

#include <cassert>
#include <type_traits>

namespace absl {

// classic absl::down_cast(cast.h 版本史前內容;檢查在 debug 生效)
template <typename Dest, typename Source>
inline Dest down_cast(Source* f) {
  static_assert(
      std::is_base_of<Source, std::remove_pointer_t<Dest>>::value ||
          std::is_same<std::remove_pointer_t<Dest>, void>::value,
      "down_cast: Dest must derive from Source");
  static_assert(std::is_pointer<Dest>::value, "Target down_cast must be a pointer.");

#if !defined(NDEBUG)
  assert((f == nullptr) || (dynamic_cast<Dest>(f) != nullptr));
#endif

  return static_cast<Dest>(f);
}

// 新版 abseil(2026)加的 reference overload — XLS 亦有使用
template <typename Dest, typename Source>
inline Dest down_cast(Source& f) {
  using DestRaw = std::remove_reference_t<Dest>;
  static_assert(
      std::is_base_of<std::remove_const_t<Source>,
                      std::remove_const_t<DestRaw>>::value,
      "down_cast: Dest must derive from Source");
#if !defined(NDEBUG)
  assert(dynamic_cast<std::add_pointer_t<std::remove_const_t<DestRaw>>>(
             &const_cast<std::remove_const_t<Source>&>(f)) != nullptr);
#endif
  return static_cast<Dest>(f);
}

}  // namespace absl
