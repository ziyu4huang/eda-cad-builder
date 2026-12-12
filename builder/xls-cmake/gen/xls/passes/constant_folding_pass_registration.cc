// Generated file. Do not edit. (gen_xls_cmake.py; 仿 upstream pass_registration.cc.tmpl)


#include "xls/passes/constant_folding_pass.h"

#include "absl/log/check.h"
#include "xls/common/module_initializer.h"
#include "xls/passes/optimization_pass_registry.h"

namespace xls::pass_registration {

XLS_REGISTER_MODULE_INITIALIZER(xls_passes_constant_folding_pass, {
  CHECK_OK(RegisterOptimizationPass<ConstantFoldingPass>(ConstantFoldingPass::kName));
  RegisterOptimizationPassInfo(ConstantFoldingPass::kName,
                               "ConstantFoldingPass",
                               "xls/passes/constant_folding_pass.h");
});

}  // namespace xls::pass_registration
