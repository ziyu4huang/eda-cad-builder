// Generated file. Do not edit. (gen_xls_cmake.py; 仿 upstream pass_registration.cc.tmpl)


#include "xls/passes/non_synth_separation_pass.h"

#include "absl/log/check.h"
#include "xls/common/module_initializer.h"
#include "xls/passes/optimization_pass_registry.h"

namespace xls::pass_registration {

XLS_REGISTER_MODULE_INITIALIZER(xls_passes_non_synth_separation_pass, {
  CHECK_OK(RegisterOptimizationPass<NonSynthSeparationPass>(NonSynthSeparationPass::kName));
  RegisterOptimizationPassInfo(NonSynthSeparationPass::kName,
                               "NonSynthSeparationPass",
                               "xls/passes/non_synth_separation_pass.h");
});

}  // namespace xls::pass_registration
