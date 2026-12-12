// Generated file. Do not edit. (gen_xls_cmake.py; 仿 upstream codegen_pass_registration.cc.tmpl)


#include "xls/codegen_v_1_5/signature_generation_pass.h"

#include "absl/log/check.h"
#include "xls/codegen_v_1_5/codegen_pass_registry.h"
#include "xls/common/module_initializer.h"

namespace xls::codegen::pass_registration {

XLS_REGISTER_MODULE_INITIALIZER(xls_codegen_v_1_5_signature_generation_pass, {
  CHECK_OK(::xls::codegen::RegisterCodegenPass<SignatureGenerationPass>(SignatureGenerationPass::kName));
});

}  // namespace xls::codegen::pass_registration
