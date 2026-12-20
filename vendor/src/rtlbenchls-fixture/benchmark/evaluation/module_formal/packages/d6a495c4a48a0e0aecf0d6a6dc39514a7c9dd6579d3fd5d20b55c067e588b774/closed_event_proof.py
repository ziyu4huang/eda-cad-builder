"""Replay a closed licensed result only for an exactly rebuilt event model."""

from hashlib import sha256
import json
from pathlib import Path
import re


HERE = Path(__file__).resolve().parent


def digest(path):
    return sha256(path.read_bytes()).hexdigest()


def replay_closed(package, output, prepared, native):
    model = output / 'native_model/combined.v'
    sha = digest(model)
    if prepared['combined_sha256'] != sha:
        raise ValueError('The regenerated event model digest differs')
    row = package['closed_event_proofs'].get(sha)
    if row is None:
        return None
    directory = HERE / 'licensed' / sha
    artifacts = {}
    evidence_kind = row['closure_evidence']
    evidence_file = {'original_receipt': 'closure.json', 'approved_read_only_check': 'inactivity.json'}[evidence_kind]
    for name in ('receipt.json', 'proof.tcl', 'transcript.log', evidence_file):
        path = directory / name
        if digest(path) != row[name]:
            raise ValueError('A retained licensed artifact changed')
        artifacts[name] = path
    result = json.loads(artifacts['receipt.json'].read_text())
    closure = json.loads(artifacts[evidence_file].read_text())
    identity = result['case_id']
    closure_valid = closure['closed'] is True and closure['native_active_jobs'] == closure['EDA_jobs_started'] == 0
    if evidence_kind == 'original_receipt':
        closure_valid = closure_valid and closure['native_identities'] == [identity]
    else:
        closure_valid = (closure_valid and closure['read_only'] is True and closure['host'] == 'acf3036'
                         and closure['expected_native_ids'] == len(set(closure['native_identities']))
                         == row['observed_identities']
                         and closure['signals_sent'] == 0 and not closure['active_matches']
                         and not closure['unreadable_same_uid_nontransport']
                         and identity in closure['native_identities'])
    script = artifacts['proof.tcl'].read_text()
    log = artifacts['transcript.log'].read_text(errors='replace')
    valid = (result['server'] == 'acf3036' and result['mode'] == 'sec' and result['top_module'] == 'event_contract'
             and not result['both_edges'] and not result['fatal_error'] and result['finished_at']
             and result['properties_considered'] == result['elaborated_tops'] == 1
             and result['golden_sha256'] == result['revised_sha256'] == sha
             and result['custom_tcl']['sha256'] == row['proof.tcl']
             and result['classification_source_log']['sha256'] == row['transcript.log']
             and script == native.script(identity, prepared)
             and not prepared['reset_assumptions'] and not prepared['source_clock_constraints']
             and closure_valid)
    if not valid or re.search(r'(?im)^ERROR\b|automatically black boxed|used as a cutpoint', log):
        raise ValueError('The original exact proof script or strict scheduler closure differs')
    outcome = native.classify(log, prepared['known_initial_bits'])
    verdict = outcome['verdict']
    if verdict != row['verdict'] or verdict not in ('equivalent', 'non_equivalent'):
        raise ValueError('The original licensed transcript does not prove the expected property')
    (output / 'closed_native_replay.json').write_text(json.dumps({
        'identity': identity, 'model_sha256': sha, 'verdict': verdict,
        'strict_closure': evidence_kind == 'original_receipt', 'closure_evidence': evidence_kind,
        'original_receipt_sha256': row['receipt.json'], 'new_licensed_starts': 0,
    }, indent=2) + '\n')
    return verdict
