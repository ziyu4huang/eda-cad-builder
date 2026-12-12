// Generated file. Do not edit. (gen_xls_cmake.py; 仿 upstream pipeline_registration.cc.tmpl)

#include "xls/passes/oss_optimization_passes_pipeline_data_embedded.h"
#include "absl/log/check.h"
#include "xls/common/module_initializer.h"
#include "xls/passes/optimization_pass_registry.h"

namespace xls::pass_registration {

XLS_REGISTER_MODULE_INITIALIZER(RegisterPipeline_xls_passes_oss_optimization_passes, {
  CHECK_OK(RegisterOptimizationPipelineProtoData(get_oss_optimization_passes_pipeline_data(), "xls/passes/optimization_pass_pipeline.txtpb"));
});

}  // namespace xls::pass_registration
