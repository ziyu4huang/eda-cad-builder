// Generated file. Do not edit. (gen_xls_cmake.py; 仿 upstream pass_registration.cc.tmpl)


#include "xls/passes/channel_legalization_pass.h"

#include "absl/log/check.h"
#include "xls/common/module_initializer.h"
#include "xls/passes/optimization_pass_registry.h"

namespace xls::pass_registration {

XLS_REGISTER_MODULE_INITIALIZER(xls_passes_channel_legalization_pass, {
  CHECK_OK(RegisterOptimizationPass<ChannelLegalizationPass>(ChannelLegalizationPass::kName));
  RegisterOptimizationPassInfo(ChannelLegalizationPass::kName,
                               "ChannelLegalizationPass",
                               "xls/passes/channel_legalization_pass.h");
});

}  // namespace xls::pass_registration
