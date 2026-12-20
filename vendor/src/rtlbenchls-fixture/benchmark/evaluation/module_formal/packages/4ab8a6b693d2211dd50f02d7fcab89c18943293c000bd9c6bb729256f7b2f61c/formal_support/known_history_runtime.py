"""Keep raw evidence and prove every exact known-history rewrite before use."""

import hashlib
import json
from pathlib import Path

import known_history_normalizer as normalizer
from known_history_alias_proof import prove_alias_invariant
import run_reset_sec as support


def digest(path):
    return hashlib.sha256(Path(path).read_bytes()).hexdigest()


def write(path, value):
    Path(path).write_text(json.dumps(value, indent=2) + '\n')


def normalize_prepared_event(original, source_json, top, work, yosys, timeout):
    work = Path(work)
    normalized, plan = normalizer.normalize(original)
    plan_path = work / 'normalization.json'
    write(plan_path, plan)
    if plan['removed']:
        proof = prove_alias_invariant(original, plan, top, work / 'raw_alias_proof',
                                      support, yosys=yosys, timeout=timeout)
        if (proof.get('alias_invariant_proven') is not True
                or proof.get('all_raw_state_defined_proven') is not True
                or proof.get('startup_alias_and_state_defined_proven') is not True
                or proof.get('initial_domain_nonempty') is not True
                or proof.get('normalization_receipt_sha256') != digest(plan_path)
                or proof.get('raw_model_sha256') != plan['original_model_sha256']):
            raise ValueError('Every intact raw-model alias and startup proof is required')
        proof_binding = {'path': 'raw_alias_proof/result.json',
                         'sha256': digest(work / 'raw_alias_proof/result.json')}
    else:
        if normalized != original:
            raise ValueError('An empty normalization plan must preserve the entire model')
        proof_binding = None
    normalized_path = work / 'normalized_event.json'
    write(normalized_path, {'modules': {top: normalized}})
    write(work / 'normalization_validation.json', {
        'schema': 'rtl_benchls.known_event_history_alias_validation.v1',
        'source_json_sha256': digest(source_json),
        'raw_event_json_sha256': digest(work / 'event.json'),
        'plan_sha256': digest(plan_path),
        'normalized_event_json_sha256': digest(normalized_path),
        'normalizer_sha256': digest(normalizer.__file__),
        'proof': proof_binding,
        'removed_known_bits': plan['removed_known_bits'],
        'unknown_storage_unchanged': plan['unknown_storage_before'] == plan['unknown_storage_after'],
        'original_kernel_checks_required': True,
        'normalization_checked': True,
    })
    return normalized
