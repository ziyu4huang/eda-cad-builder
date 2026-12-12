// Generated file. Do not edit. (gen_xls_cmake.py; 仿 upstream pass_registration.cc.tmpl)


#include "xls/passes/label_recovery_pass.h"

#include "absl/log/check.h"
#include "xls/common/module_initializer.h"
#include "xls/passes/optimization_pass_registry.h"

namespace xls::pass_registration {

XLS_REGISTER_MODULE_INITIALIZER(xls_passes_label_recovery_pass, {
  CHECK_OK(RegisterOptimizationPass<LabelRecoveryPass>(LabelRecoveryPass::kName));
  RegisterOptimizationPassInfo(LabelRecoveryPass::kName,
                               "LabelRecoveryPass",
                               "xls/passes/label_recovery_pass.h");
});

}  // namespace xls::pass_registration
