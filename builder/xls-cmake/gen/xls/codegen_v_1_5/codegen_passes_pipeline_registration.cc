// Generated file. Do not edit. (gen_xls_cmake.py; 仿 upstream codegen_pipeline_registration.cc.tmpl)

#include "absl/log/check.h"
#include "xls/codegen_v_1_5/codegen_pass_registry.h"
#include "xls/common/module_initializer.h"
#include "xls/codegen_v_1_5/codegen_passes_pipeline_data_embedded.h"

namespace xls::codegen::pass_registration {

XLS_REGISTER_MODULE_INITIALIZER(initializer_xls_codegen_v_1_5_codegen_passes, {
  CHECK_OK(::xls::codegen::RegisterCodegenPipelineProtoData(get_codegen_passes_pipeline_data(), "xls/codegen_v_1_5/codegen_pass_pipeline.txtpb"));
});

}  // namespace xls::codegen::pass_registration
