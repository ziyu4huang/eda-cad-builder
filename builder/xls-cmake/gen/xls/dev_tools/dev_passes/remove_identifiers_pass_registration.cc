// Generated file. Do not edit. (gen_xls_cmake.py; 仿 upstream pass_registration.cc.tmpl)


#include "xls/dev_tools/dev_passes/remove_identifiers_pass.h"

#include "absl/log/check.h"
#include "xls/common/module_initializer.h"
#include "xls/passes/optimization_pass_registry.h"

namespace xls::pass_registration {

XLS_REGISTER_MODULE_INITIALIZER(xls_dev_tools_dev_passes_remove_identifiers_pass, {
  CHECK_OK(RegisterOptimizationPass<RemoveIdentifiersPass>(RemoveIdentifiersPass::kName));
  RegisterOptimizationPassInfo(RemoveIdentifiersPass::kName,
                               "RemoveIdentifiersPass",
                               "xls/dev_tools/dev_passes/remove_identifiers_pass.h");
});

}  // namespace xls::pass_registration
