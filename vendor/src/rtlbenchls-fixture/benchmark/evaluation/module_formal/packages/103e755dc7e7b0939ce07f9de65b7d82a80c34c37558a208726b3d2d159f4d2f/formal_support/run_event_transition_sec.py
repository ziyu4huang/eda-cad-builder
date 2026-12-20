#!/usr/bin/env python3
"""SEC by a complete, initialized global-event state correspondence.

The transition theorem is stronger than reachable-state equivalence: it checks
every defined current state and input, every next-state bit and every output.
A total state bijection with identical initialization establishes the base case.
Together these checks prove the original event machines equivalent by induction.
A failed transition theorem is inconclusive unless startup BMC finds an actual
output counterexample. No cut-state mismatch alone produces a failing score.
"""

from __future__ import annotations

from collections import defaultdict
from copy import deepcopy
from pathlib import Path
import re

import run_reset_sec as support
import run_state_correspondence_sec as named_state
import run_unconstrained_event_sec as event


PROFILE = 'complete_event_transition_sec_v1'
RESERVED = {'event_source_state', 'event_all_state', 'cut_current', 'cut_next'}


def state_bits(module):
    bits = []
    for cell in module['cells'].values():
        if cell['type'] == '$ff':
            if len(cell['connections']['Q']) != len(cell['connections']['D']):
                raise ValueError('Malformed global-event register')
            bits.extend(cell['connections']['Q'])
        elif any(token in cell['type'].lower() for token in ('ff', 'latch', 'mem')):
            raise ValueError('Unconverted event state')
    if not bits or len(bits) != len(set(bits)) or not all(isinstance(bit, int) for bit in bits):
        raise ValueError('Event state is empty, aliased or multiply driven')
    return bits


def history_aliases(module, bits):
    """Use generated names only as mapping hints; the theorem checks the mapping."""
    positions = {bit: index for index, bit in enumerate(bits)}
    aliases = defaultdict(list)
    for name, net in module['netnames'].items():
        if name in RESERVED:
            continue
        canonical = re.sub(r'\$[0-9]+(?=\D|$)', '$ID', name)
        for offset, bit in enumerate(net['bits']):
            if bit in positions:
                aliases[positions[bit]].append((canonical, offset))
    return {index: tuple(sorted(values)) for index, values in aliases.items()}


def history_mapping(models, storage, source_pairs):
    """Map all state, pinning source storage to the reviewed source relation."""
    bits = [state_bits(model) for model in models]
    if len(bits[0]) != len(bits[1]):
        raise ValueError('Compiled event-state dimensions differ')
    positions = [{bit: index for index, bit in enumerate(side)} for side in bits]
    initial = [named_state.initialization(model) for model in models]
    pairs = {
        positions[0][storage[0][left]]: positions[1][storage[1][right]]
        for left, right in source_pairs
    }
    used = set(pairs.values())
    if len(pairs) != len(source_pairs) or len(used) != len(source_pairs):
        raise ValueError('Source-storage mapping is not one-to-one')
    groups = []
    for side in range(2):
        aliases = history_aliases(models[side], bits[side])
        grouped = defaultdict(list)
        for index, bit in enumerate(bits[side]):
            if (side == 0 and index in pairs) or (side == 1 and index in used):
                continue
            if index not in aliases:
                raise ValueError('Generated history bit has no mapping hint')
            grouped[(aliases[index], initial[side].get(bit))].append(index)
        groups.append(grouped)
    for key in set(groups[0]) & set(groups[1]):
        left, right = groups[0][key], groups[1][key]
        pairs.update(zip(left, right))
    # A changed expression can change a generated name. Remaining known history
    # may be paired by initialization; this is only a proposed relation. The
    # complete next-state theorem must still establish that relation. Unknown
    # source storage has already been pinned and cannot enter this fallback.
    used = set(pairs.values())
    remaining = []
    for side in range(2):
        grouped = defaultdict(list)
        for index, bit in enumerate(bits[side]):
            if (side == 0 and index in pairs) or (side == 1 and index in used):
                continue
            value = initial[side].get(bit)
            if value is None:
                raise ValueError('Unmapped unknown event history is forbidden')
            grouped[value].append(index)
        remaining.append(grouped)
    for value in set(remaining[0]) | set(remaining[1]):
        left, right = remaining[0][value], remaining[1][value]
        if len(left) != len(right):
            raise ValueError('Complete initialization-preserving history mapping is unavailable')
        pairs.update(zip(left, right))
    if set(pairs) != set(range(len(bits[0]))) or set(pairs.values()) != set(range(len(bits[1]))):
        raise ValueError('Event-history mapping does not cover every state bit')
    for left, right in pairs.items():
        if initial[0].get(bits[0][left]) != initial[1].get(bits[1][right]):
            raise ValueError('Mapped event initialization masks or values differ')
    # event_storage has already proved that unknown history is exactly the
    # unknown original source storage. This forbids extra free initial state.
    return sorted(pairs.items()), bits, initial


def cut_models(models, pairs):
    cut = deepcopy(models)
    order = [[left for left, _ in pairs], [right for _, right in pairs]]
    for side, module in enumerate(cut):
        flops = [(name, cell) for name, cell in module['cells'].items() if cell['type'] == '$ff']
        current = [bit for _, cell in flops for bit in cell['connections']['Q']]
        following = [bit for _, cell in flops for bit in cell['connections']['D']]
        for name, _ in flops:
            del module['cells'][name]
        module['ports']['cut_current'] = {'direction': 'input', 'bits': [current[index] for index in order[side]]}
        module['ports']['cut_next'] = {'direction': 'output', 'bits': [following[index] for index in order[side]]}
        for name in ('event_source_state', 'event_all_state'):
            del module['ports'][name]
        for net in module['netnames'].values():
            net.get('attributes', {}).pop('init', None)
    return cut


def transition_contract(gold):
    declarations = []
    connections = {'gold': [], 'gate': []}
    lines = []
    outputs = []
    next_state = []
    defined = []
    for index, (name, port) in enumerate(gold['ports'].items()):
        if event.re.fullmatch(r'[A-Za-z_][A-Za-z0-9_$]*', name):
            identifier = support.identifier(name)
        elif name and all(33 <= ord(char) <= 126 for char in name):
            identifier = chr(92) + name + ' '
        else:
            raise ValueError('Unsupported transition port identifier')
        width = len(port['bits'])
        if port['direction'] == 'input':
            declarations.append(f'input wire [{width-1}:0] {identifier}')
            for side in connections:
                connections[side].append(f'.{identifier}({identifier})')
        elif port['direction'] == 'output':
            lines.append(f'wire [{width-1}:0] gold_{index}, gate_{index};')
            for side in connections:
                connections[side].append(f'.{identifier}({side}_{index})')
                defined.append(f'!((^{side}_{index}) === 1\'bx)')
            equality = f'(gold_{index} === gate_{index})'
            (next_state if name == 'cut_next' else outputs).append(equality)
        else:
            raise ValueError('Bidirectional ports require another contract')
    if not outputs or len(next_state) != 1:
        raise ValueError('The complete output/next-state contract is missing')
    declarations.extend(['output wire outputs_equal', 'output wire next_equal', 'output wire domain_defined'])
    lines.insert(0, 'module transition_contract(' + ',\n'.join(declarations) + ');')
    for side in connections:
        lines.append(side + ' dut_' + side + '(' + ', '.join(connections[side]) + ');')
    lines.extend([
        'assign outputs_equal = ' + ' && '.join(outputs) + ';',
        'assign next_equal = ' + ' && '.join(next_state) + ';',
        'assign domain_defined = ' + ' && '.join(defined) + ';',
        'endmodule', '',
    ])
    return '\n'.join(lines)


def reachable_output_counterexample(output, yosys, timeout):
    """Reject only with an output witness in the intact initialized machines."""
    setup = '\n'.join([
        'read_json exposed.json', 'read_verilog -formal -sv contract.sv',
        'hierarchy -check -top event_contract',
        'proc -noopt; flatten; opt_expr -keepdc; opt_clean; chformal -lower; check -assert', '',
    ])
    attempts = []
    for depth in (3, 9, 17, 33):
        label = 'startup_outputs' if depth == 3 else f'reachable_outputs_{depth}'
        witness = 'output_witness.json' if depth == 3 else f'output_witness_{depth}.json'
        script = output / (label + '.ys')
        script.write_text(setup + f'sat -seq {depth} -set-assumes -set-def-inputs -set-init-def '
                          f'-prove outputs_equal 1 -verify -show-ports -dump_json {witness}\n')
        code, log = support.run_stage(yosys, script.name, output, timeout, label)
        counterexample = ('SAT proof finished - model found: FAIL!' in log
                          and (output / witness).is_file())
        attempts.append({'depth': depth, 'returncode': code, 'counterexample': counterexample,
                         'script_sha256': event.digest(script),
                         'witness_sha256': event.digest(output / witness) if counterexample else None})
        event.write(output / 'reachable_output_search.json', {
            'attempts': attempts, 'counterexample': counterexample,
            'equivalence_proven_by_search': False,
        })
        if counterexample:
            return True
        if code != 0 or 'SAT proof finished - no model found: SUCCESS!' not in log:
            raise ValueError('Reachable-output search failed without a checked witness')
    return False


def verify(golden_json, revised_json, top, output, yosys, timeout=60):
    output = Path(output)
    output.mkdir(parents=True, exist_ok=False)
    result = {
        'profile': PROFILE, 'status': 'hold', 'equivalent': None, 'counterexample': False,
        'runner_sha256': event.digest(__file__), 'reset_assumptions': [], 'clock_constraints': [],
        'golden_model_sha256': event.digest(golden_json), 'revised_model_sha256': event.digest(revised_json),
    }
    try:
        sources = [event.read(path)['modules'][top] for path in (golden_json, revised_json)]
        if named_state.interface(sources[0]) != named_state.interface(sources[1]):
            raise ValueError('Source interfaces differ')
        if any(RESERVED & (set(model['ports']) | set(model['netnames'])) for model in sources):
            raise ValueError('Reserved event-contract identifier collision')
        source_bits = [event.source_state(model) for model in sources]
        source_pairs = named_state.mapping(sources[0], sources[1], *source_bits, '')
        source_initial = [named_state.initialization(model) for model in sources]
        for left, right in source_pairs:
            if source_initial[0].get(source_bits[0][left]) != source_initial[1].get(source_bits[1][right]):
                raise ValueError('Source initialization masks or values differ')
        models = [event.prepare_event(path, top, output / side, yosys, timeout)
                  for path, side in ((golden_json, 'golden'), (revised_json, 'revised'))]
        storage = [event.event_storage(source, model, bits)[0]
                   for source, model, bits in zip(sources, models, source_bits)]
        pairs, all_bits, initial = history_mapping(models, storage, source_pairs)
        known_source = {index: source_initial[0][bit] for index, bit in enumerate(source_bits[0])
                        if bit in source_initial[0]}
        # The total initialization-preserving bijection proves the initial
        # relation for every source valuation, and an all-zero valuation of the
        # free paired source bits is a concrete nonempty-domain witness.
        witness = [initial[0].get(bit, '0') for bit in all_bits[0]]
        event.write(output / 'initial_correspondence.json', {
            'state_mapping': pairs, 'source_mapping': source_pairs,
            'golden_values_lsb_first': ''.join(witness),
            'revised_values_in_mapping_order_lsb_first': ''.join(witness),
            'known_initial_bits_per_side': len(initial[0]),
            'unknown_source_bits_per_side': len(source_bits[0])-len(known_source),
            'all_initial_valuations_covered': True,
        })
        for model, stored, bits in zip(models, storage, all_bits):
            model['attributes'] = {}
            model['ports']['event_source_state'] = {'direction': 'output', 'bits': stored}
            model['ports']['event_all_state'] = {'direction': 'output', 'bits': bits}
        event.write(output / 'exposed.json', {'modules': dict(zip(('gold', 'gate'), models))})
        (output / 'contract.sv').write_text(event.contract_source(models[0], source_pairs, known_source))
        cut = cut_models(models, pairs)
        event.write(output / 'cut.json', {'modules': dict(zip(('gold', 'gate'), cut))})
        (output / 'transition_contract.sv').write_text(transition_contract(cut[0]))
        result.update(
            source_state_bits=len(source_bits[0]), source_known_initial_bits=len(known_source),
            event_state_bits=len(all_bits[0]), event_known_initial_bits=len(initial[0]),
            initial_domain_nonempty=True, initial_correspondence_proven=True,
            state_mapping=source_pairs, event_state_mapping=pairs,
        )
        setup = '\n'.join([
            'read_json cut.json', 'read_verilog -formal -sv transition_contract.sv',
            'hierarchy -check -top transition_contract',
            # There are no registers in this graph; merging combinational
            # cells cannot conflate independent unknown initial registers.
            'proc -noopt; flatten; opt_expr -keepdc; opt_clean; opt_merge; check -assert', '',
        ])
        checks = {}
        for name in ('domain_defined', 'outputs_equal', 'next_equal'):
            script = output / (name + '.ys')
            script.write_text(setup + f'sat -set-def-inputs -prove {name} 1 -verify '
                              f'-show-ports -dump_json {name}_witness.json\n')
            code, log = support.run_stage(yosys, script.name, output, timeout, name)
            checks[name] = code == 0 and 'SAT proof finished - no model found: SUCCESS!' in log
            if name == 'domain_defined' and not checks[name]:
                break
        result['transition_checks'] = checks
        if len(checks) == 3 and all(checks.values()):
            result.update(status='equivalent', equivalent=True, reference_domain_defined=True,
                          complete_transition_induction_proven=True)
        elif checks.get('domain_defined') and reachable_output_counterexample(output, yosys, timeout):
            result.update(status='non_equivalent', equivalent=False, counterexample=True)
        else:
            result['hold'] = 'Complete transition theorem or reachable output counterexample remains unproven'
    except Exception as error:
        result['hold'] = f'{type(error).__name__}: {error}'
    event.write(output / 'result.json', result)
    return result
