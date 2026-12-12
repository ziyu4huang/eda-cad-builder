# patches/ — 建置期 patch 套用清單(builder/*.sh 於 prepare 後套用;vendor 樹保持 pristine)

## XLS(Phase 5)

- `xls-grpc-cut.patch`:剪除 `xls/synthesis/yosys/yosys_synthesis_service` 的 grpc
  服務面(grpcpp includes、`SynthesisService::Service` 基底、`Compile(grpc::ServerContext*)`
  override)。上游 opt/codegen 的 FDO 迭代排程鏈會拉進這支(gRPC + boringssl 依賴面),
  但實際被用的只有 in-process `RunSynthesis/RunNextPNR/RunSTA`(純 subprocess)。
  剪掉 grpc 後 compile 過;只在 `--scheduler=fdo_*` 旗標路徑才會走到合成器。
  升級 XLS 時重套;衝突時比照檔內 offline build note 重做。

- `xls-abseil-compat.patch`:vendored abseil 20250512(開鏈時 pin)與 XLS
  v0.0.0-10303(上游配 20260107)的 API 相容補丁。升 abseil = protobuf→
  ortools→openroad 整條鏈重編,改 XLS 端呼叫處一行式便宜得多。目前僅
  `absl::MutexLock` reference 建構子一處;之後再撞到就續補同一檔。
- `xls-statusor-ref.patch`:`absl::StatusOr<const std::vector<Node*>&>`(abseil
  2026 新 API)→ owned `StatusOr<std::vector<Node*>>`,僅多一次 vector copy。
- `xls-strong-ordering.patch`:`CodegenContext::BlockByName` 的
  `std::strong_ordering` → `absl::strong_ordering`(abseil 20250512 的 btree
  static_assert 不接受 std ordering)。
- `xls-subprocess-linux-only.patch`:`xls/common/subprocess.cc` 上游是
  Linux-only target(memfd);macOS 加 guard,helper fd 路徑回 InternalError。
- `xls-gcc13-ctad.patch`:宣告參數位置的 `IrAnnotatorRef(annotate)` 被 gcc
  parse 成 placeholder 宣告(most-vexing-parse;clang 走 CTAD 暫存物)→
  外層加括號強制表達式解讀(block.cc/function_base.cc 兩處宣告;函式呼叫
  位置的 call sites 無歧義不動)。
- `xls-inclass-specialization.patch`:`ZipVisitor::MatchContent` 的 in-class
  explicit specialization(C++ 標準不允許;clang 擴充放行、gcc 拒收)→
  合併為單一 template + `if constexpr`(順帶補 `<type_traits>`)。
- `xls-inclass-ctor-name.patch`:`LazyDagCache` 的 in-class constructor/
  operator= 宣告器帶模板實參(`LazyDagCache<Key, Value>(...)`)— 標準要求
  injected-class-name;clang 擴充放行、gcc 拒收 → 改 `LazyDagCache(...)`。
