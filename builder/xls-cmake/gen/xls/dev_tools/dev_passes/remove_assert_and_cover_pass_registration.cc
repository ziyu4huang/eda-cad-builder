// Generated file. Do not edit. (gen_xls_cmake.py; 仿 upstream pass_registration.cc.tmpl)


#include "xls/dev_tools/dev_passes/remove_assert_and_cover_pass.h"

#include "absl/log/check.h"
#include "xls/common/module_initializer.h"
#include "xls/passes/optimization_pass_registry.h"

namespace xls::pass_registration {

XLS_REGISTER_MODULE_INITIALIZER(xls_dev_tools_dev_passes_remove_assert_and_cover_pass, {
  CHECK_OK(RegisterOptimizationPass<AssertAndCoverRemovalPass>(AssertAndCoverRemovalPass::kName));
  RegisterOptimizationPassInfo(AssertAndCoverRemovalPass::kName,
                               "AssertAndCoverRemovalPass",
                               "xls/dev_tools/dev_passes/remove_assert_and_cover_pass.h");
});

}  // namespace xls::pass_registration
