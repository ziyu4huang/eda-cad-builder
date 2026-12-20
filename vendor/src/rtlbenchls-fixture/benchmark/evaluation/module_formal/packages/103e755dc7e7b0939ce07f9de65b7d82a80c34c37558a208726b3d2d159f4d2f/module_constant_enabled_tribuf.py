"""Explicit package/scoring contract for checked constant-enabled tri-buffers."""

from pathlib import Path

import artifacts
import issue_preservation as runtime
import constant_enabled_tribuf_lowering as lowering
import constant_enabled_tribuf_refinement as kernel

PROOF_MODE = 'constant_enabled_tribuf_refinement'
CONTRACT = kernel.CONTRACT


def require(value, message):
    if not value:
        raise ValueError(message)


def descriptor(golden_sha256):
    return {
        'profile': lowering.PROFILE,
        'golden_preprocessed_sha256': golden_sha256,
        'primitive_definition_sha256': lowering.SIMCELLS_SHA256,
        'normalizer_sha256': artifacts.digest(Path(lowering.__file__)),
        'graph_rule': 'only_original_scalar_TBUF_E_literal1_unique_driver_Y_to_original_A',
        'readback': 'complete_graph_equality_modulo_integer_wire_numbering',
        'source_guard': 'reject_numeric_Z_wildcards_and_multiple_physical_output_drivers',
        'state': 'none', 'input_or_reset_assumptions': [],
        'reference_definedness': 'every_reference_defined_primary_output_bit',
        'candidate_X': 'reject_where_reference_defined',
        'nonvacuity': 'exists_input_with_all_reference_outputs_defined',
    }


def validate_contract(package):
    require(package.get('proof_mode') == PROOF_MODE and package.get('refinement_contract') == CONTRACT,
            'Exact constant-enabled reference-defined profile required')
    binding = package['source_binding']
    require(package.get('constant_enabled_tribuf_contract') == descriptor(binding['preprocessed_sha256']),
            'Exact golden-bound primitive definition, graph rule, guards and proof obligations required')
    require(binding['parameters'] == 'retained defaults' and package['defines'] == binding['defines'],
            'Original task defines and parameter defaults must be retained')
    require(not package.get('normalization'), 'Source rewrites are outside the constant-enabled graph method')
    require(artifacts.digest(lowering.SIMCELLS) == lowering.SIMCELLS_SHA256,
            'Exact packaged primitive truth definition changed')


def load_package(path, expected_sha256=None):
    path = Path(path).resolve(strict=True)
    if expected_sha256:
        require(artifacts.digest(path) == expected_sha256, 'Module package hash differs')
    package = runtime.read_json(path)
    require(package['schema'] == 'rtl_benchls.module_formal_package.v1'
            and package['control_evidence']['both_tools_control_pairs_verified'] is True,
            'Module package needs both actual verified control pairs')
    require(package['control_evidence'].get('reference_bit_semantics_reviewed') is True
            and package['control_evidence'].get('constant_enabled_tribuf_reviewed') is True,
            'Source-derived definedness and exact constant-enabled graph normalization must be reviewed')
    validate_contract(package)
    for name, entry in package['files'].items():
        source = artifacts.safe_path(path.parent, name)
        require((source.stat().st_size, artifacts.digest(source)) == (entry['size'], entry['sha256']),
                'Module package file integrity differs: ' + name)
    require(artifacts.digest(path.parent / 'reference.v') == package['source_binding']['source_sha256'],
            'Reference source differs from the frozen case source')
    return package


def prove(package, original, candidate, output, backend, **tools):
    """Use actual submitted bytes and the original full-output care proof."""
    validate_contract(package)
    require(artifacts.digest(original) == package['constant_enabled_tribuf_contract']['golden_preprocessed_sha256'],
            'Actual complete golden preprocessing differs from the bound original')
    return kernel.prove(package, original, candidate, output, backend, **tools)
