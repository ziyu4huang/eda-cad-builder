"""Immutable negative search hints indexed by complete original machine graph."""
import hashlib
import json
from pathlib import Path
import re
from types import MappingProxyType

INDEX = Path(__file__).with_name('literal_output_seed_index.json')
INDEX_SHA256 = '33abf004ded048c74be62522faf35f95a876543f26595ab89e8c92850a0f1181'


def require(condition, message):
    if not condition:
        raise ValueError(message)


def sha(path):
    return hashlib.sha256(Path(path).read_bytes()).hexdigest()


def unique_object(pairs):
    result = {}
    for key, value in pairs:
        require(key not in result, 'Duplicate key in immutable fixed stimulus data')
        result[key] = value
    return result


def ordinary(path, digest):
    require(path.is_file() and not path.is_symlink(), 'Ordinary packaged fixed stimulus data required')
    require(sha(path) == digest, 'Immutable packaged fixed stimulus data changed')


def load_inventory():
    ordinary(INDEX, INDEX_SHA256)
    value = json.loads(INDEX.read_text(), object_pairs_hook=unique_object)
    require(set(value) == {'schema', 'seeds'}
            and value['schema'] == 'rtl_benchls.fixed_output_seed_index.v1'
            and isinstance(value['seeds'], dict) and value['seeds'], 'Unknown fixed stimulus index schema')
    selected = {}
    bindings = {str(INDEX): INDEX_SHA256}
    scope_fields = {'source_state_bits', 'source_known_initial_bits',
                    'event_state_bits', 'event_known_initial_bits'}
    for fingerprint, entry in value['seeds'].items():
        require(re.fullmatch(r'[0-9a-f]{64}', fingerprint) is not None,
                'Complete semantic fingerprint required for every fixed stimulus')
        require(set(entry) == {'file', 'sha256', 'scope'} and isinstance(entry['scope'], dict)
                and set(entry['scope']) == scope_fields, 'Exact immutable stimulus scope and binding required')
        require(re.fullmatch(r'[A-Za-z_][A-Za-z0-9_.]*\.json', entry['file']) is not None
                and Path(entry['file']).name == entry['file'], 'A fixed stimulus must be an ordinary sibling JSON file')
        require(re.fullmatch(r'[0-9a-f]{64}', entry['sha256']) is not None,
                'Exact fixed stimulus digest required')
        for kind in ['source', 'event']:
            total = entry['scope'][kind + '_state_bits']
            known = entry['scope'][kind + '_known_initial_bits']
            require(type(total) is int and type(known) is int and 0 <= known <= total,
                    'Fixed stimulus full initialized-state scope is malformed')
        path = INDEX.parent / entry['file']
        ordinary(path, entry['sha256'])
        seed = json.loads(path.read_text(), object_pairs_hook=unique_object)
        require(seed['schema'] == 'rtl_benchls.fixed_output_literal.v1'
                and seed['machine_fingerprint'] == fingerprint and seed['scope'] == entry['scope'],
                'Index key, literal machine fingerprint and full original scope must agree')
        bindings[str(path)] = entry['sha256']
        selected[fingerprint] = {'seed': seed, 'sha256': entry['sha256'], 'file': entry['file']}
    return {'seeds': MappingProxyType(selected), 'bindings': MappingProxyType(bindings)}


def supports_scope(inventory, expected):
    return any(entry['seed']['scope'] == expected for entry in inventory['seeds'].values())


def select(inventory, fingerprint, expected):
    entry = inventory['seeds'].get(fingerprint)
    if entry is None or entry['seed']['scope'] != expected:
        return None
    return entry


def unchanged(inventory):
    for filename, digest in inventory['bindings'].items():
        ordinary(Path(filename), digest)
