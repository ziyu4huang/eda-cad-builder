"""Recognize an approved, exact Conformal result after rebuilding both proof inputs."""

from hashlib import sha256
import json
from pathlib import Path
import re

from issue_preservation import commercial_verdict


HERE = Path(__file__).resolve().parent


def digest(path):
    return sha256(path.read_bytes()).hexdigest()


def replay_closed(package, sources, script, domain, output, review_mapping):
    pair = tuple(digest(sources[side]) for side in ('golden', 'revised'))
    key = ':'.join(pair)
    proof = package['closed_conformal_proofs'].get(key)
    if proof is None:
        return None
    folder = HERE / 'licensed' / sha256(key.encode()).hexdigest()
    files = {name: folder / name for name in ('receipt.json', 'transcript.log', 'inactivity.json')}
    if any(digest(path) != proof[name] for name, path in files.items()) or digest(script) != proof['script_sha256']:
        raise ValueError('The exact archived comparison inputs or evidence changed')
    data = json.loads(files['receipt.json'].read_text())
    closure = json.loads(files['inactivity.json'].read_text())
    identity = data['case_id']
    valid = (
        data['mode'] == 'lec' and data['server'] == 'acf3036' and data['top_module'] == package['top']
        and data['compare_ran'] and data['finished_at']
        and (data['golden_sha256'], data['revised_sha256']) == pair
        and data['custom_tcl']['sha256'] == proof['script_sha256']
        and data['classification_source_log']['sha256'] == proof['transcript.log']
        and closure['host'] == data['server'] and closure['read_only'] is True and closure['closed'] is True
        and closure['native_active_jobs'] == closure['EDA_jobs_started'] == closure['signals_sent'] == 0
        and not closure['active_matches'] and not closure['unreadable_same_uid_nontransport']
        and closure['expected_native_ids'] == len(set(closure['native_identities'])) == proof['observed_identities']
        and identity == proof['identity'] and identity in closure['native_identities']
    )
    text = files['transcript.log'].read_text(errors='replace')
    if not valid or re.search(r'(?im)^ERROR\b|automatically black boxed|used as a cutpoint', text):
        raise ValueError('The archived Conformal result does not bind a closed, exact comparison')
    mapping = review_mapping(text, domain)
    verdict = commercial_verdict(text, package['top'], package['output_bits'],
                                 reviewed_internal_x=mapping['internal_x_exception_used'])
    if verdict != proof['verdict'] or verdict != data['verdict']:
        raise ValueError('The archived Conformal transcript does not establish the expected score')
    (output / 'closed_native_replay.json').write_text(json.dumps({
        'identity': identity, 'model_pair': pair, 'verdict': verdict,
        'strict_closure': False, 'closure_evidence': 'approved_read_only_check',
        'original_receipt_sha256': proof['receipt.json'], 'new_licensed_starts': 0,
    }, indent=2) + '\n')
    return verdict
