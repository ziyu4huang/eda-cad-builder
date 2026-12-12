// Generated file. Do not edit. (gen_xls_cmake.py; 仿 upstream pass_registration.cc.tmpl)


#include "xls/dev_tools/dev_passes/proc_state_legalization_pass_shim.h"

#include "absl/log/check.h"
#include "xls/common/module_initializer.h"
#include "xls/passes/optimization_pass_registry.h"

namespace xls::pass_registration {

XLS_REGISTER_MODULE_INITIALIZER(xls_dev_tools_dev_passes_proc_state_legalization_pass_shim, {
  CHECK_OK(RegisterOptimizationPass<ProcStateLegalizationPassShim>(ProcStateLegalizationPassShim::kName));
  RegisterOptimizationPassInfo(ProcStateLegalizationPassShim::kName,
                               "ProcStateLegalizationPassShim",
                               "xls/dev_tools/dev_passes/proc_state_legalization_pass_shim.h");
});

}  // namespace xls::pass_registration
