"""Merge only exact redundant global-event registers with fully known startup.

This operates on private compiler output, never source RTL. Unknown startup
storage is never merged. The caller must prove the recorded alias invariant on
the intact original event model before using the normalized model in a proof.
"""

from copy import deepcopy
import json


def digest_object(value):
    import hashlib
    return hashlib.sha256(json.dumps(value, sort_keys=True, separators=(',', ':')).encode()).hexdigest()


def initialization(module):
    values = {}
    for net in module['netnames'].values():
        attribute = net.get('attributes', {}).get('init')
        if attribute is None:
            continue
        if len(attribute) != len(net['bits']):
            raise ValueError('Malformed event initialization attribute')
        for bit, value in zip(net['bits'], reversed(attribute)):
            if value not in ('0', '1'):
                continue
            if type(bit) is not int:
                raise ValueError('Initialized event storage must use ordinary signal bits')
            if bit in values and values[bit] != value:
                raise ValueError('Conflicting event initialization values')
            values[bit] = value
    return values


def state_cells(module):
    result = []
    seen = set()
    for name, cell in sorted(module['cells'].items()):
        if cell['type'] != '$ff':
            if any(token in cell['type'].lower() for token in ('ff', 'latch', 'mem')):
                raise ValueError('Normalize only an already lowered global-event machine')
            continue
        ports = cell['connections']
        if set(ports) != {'D', 'Q'} or not ports['Q'] or len(ports['D']) != len(ports['Q']):
            raise ValueError('A global-event register has an unreviewed port shape')
        if (set(cell['parameters']) != {'WIDTH'}
                or int(cell['parameters']['WIDTH'], 2) != len(ports['Q'])):
            raise ValueError('A global-event register has unreviewed parameters')
        for bit in ports['Q']:
            if type(bit) is not int or bit in seen:
                raise ValueError('Every event register bit must have one unique driver')
            seen.add(bit)
        if any(key not in ('src', 'clk2fflogic') for key in cell.get('attributes', {})):
            raise ValueError('Register attributes require separate normalization review')
        result.append((name, cell))
    if not result:
        raise ValueError('An event-state machine is required')
    return result


def rewrite_bits(module, aliases):
    for port in module['ports'].values():
        port['bits'] = [aliases.get(bit, bit) for bit in port['bits']]
    for net in module['netnames'].values():
        net['bits'] = [aliases.get(bit, bit) for bit in net['bits']]
    for cell in module['cells'].values():
        for name, bits in cell['connections'].items():
            cell['connections'][name] = [aliases.get(bit, bit) for bit in bits]


def normalize(module):
    """Return an exact rewrite and the alias invariant that still needs proof."""
    original_hash = digest_object(module)
    initial = initialization(module)
    registers = state_cells(module)
    groups = {}
    aliases = {}
    removed = []
    for name, cell in registers:
        data, stored = cell['connections']['D'], cell['connections']['Q']
        if any(bit not in initial for bit in stored):
            continue
        if any(bit in ('x', 'z') for bit in data):
            continue
        values = tuple(initial[bit] for bit in stored)
        key = (tuple(data), values, tuple(sorted(cell['parameters'].items())))
        if key not in groups:
            groups[key] = (name, cell)
            continue
        kept_name, kept = groups[key]
        kept_bits = kept['connections']['Q']
        if any(bit in aliases or target in aliases for bit, target in zip(stored, kept_bits)):
            raise ValueError('The alias relation must consist of disjoint register groups')
        aliases.update(zip(stored, kept_bits))
        removed.append({
            'removed_cell': name, 'kept_cell': kept_name,
            'removed_bits': list(stored), 'kept_bits': list(kept_bits),
            'data_bits': list(data), 'initial_values_lsb_first': list(values),
        })
    normalized = deepcopy(module)
    for item in removed:
        del normalized['cells'][item['removed_cell']]
    rewrite_bits(normalized, aliases)
    normalized_initial = initialization(normalized)
    unknown_before = {bit for _, cell in registers for bit in cell['connections']['Q'] if bit not in initial}
    remaining = state_cells(normalized)
    unknown_after = {bit for _, cell in remaining for bit in cell['connections']['Q'] if bit not in normalized_initial}
    if unknown_before != unknown_after:
        raise ValueError('Unknown event startup storage must remain byte-for-byte identified')
    if any(normalized_initial.get(target) != initial[bit] for bit, target in aliases.items()):
        raise ValueError('Known startup values changed during the exact alias rewrite')
    if digest_object(module) != original_hash:
        raise ValueError('The original compiled model changed')
    receipt = {
        'schema': 'rtl_benchls.known_event_history_aliases.v1',
        'original_model_sha256': original_hash,
        'normalized_model_sha256': digest_object(normalized),
        'removed': removed, 'removed_known_bits': len(aliases),
        'unknown_storage_before': sorted(unknown_before),
        'unknown_storage_after': sorted(unknown_after),
        'alias_invariant_proven': False,
        'source_rtl_modified': False,
    }
    return normalized, receipt
