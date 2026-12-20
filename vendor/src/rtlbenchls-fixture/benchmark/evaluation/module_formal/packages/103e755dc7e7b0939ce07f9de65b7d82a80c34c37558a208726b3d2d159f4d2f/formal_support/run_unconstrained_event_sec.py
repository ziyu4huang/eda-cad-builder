#!/usr/bin/env python3
"""Checked SEC over arbitrary clock/reset input changes, with no reset prefix.

The pinned clk2fflogic model retains its documented negative hold-time semantics.
Only corresponding unknown source-register bits share their initial values.
Generated event-history initialization is retained separately. A successful
induction proof alone is insufficient: startup observations and the nonempty
initial domain are checked independently.
"""

from __future__ import annotations

from copy import deepcopy
import hashlib
import json
from pathlib import Path
import re

import run_reset_sec as support
import run_state_correspondence_sec as named_state


STATE_TYPES = {'$dff', '$dffe', '$aldff', '$adff', '$adffe', '$dlatch'}
PROFILE = 'unconstrained_global_event_sec_v1'


def read(path):
    return json.loads(Path(path).read_text())


def write(path, value):
    Path(path).write_text(json.dumps(value, indent=2) + '\n')


def digest(path):
    return hashlib.sha256(Path(path).read_bytes()).hexdigest()


def source_state(module):
    bits = []
    for cell in module['cells'].values():
        if cell['type'] in STATE_TYPES:
            bits.extend(cell['connections']['Q'])
        elif any(token in cell['type'].lower() for token in ('ff', 'latch', 'mem')):
            raise ValueError('Unsupported source state: ' + cell['type'])
        elif cell['type'] in {'$assume', '$assert', '$cover', '$anyinit', '$anyseq', '$anyconst'}:
            raise ValueError('Source formal constructs need a separate review')
    if not bits or len(bits) != len(set(bits)) or not all(isinstance(bit, int) for bit in bits):
        raise ValueError('Source state has no unique complete register domain')
    if len(bits) > 4096:
        raise ValueError('Source state exceeds this profile resource limit')
    return bits


def event_storage(source, event, bits):
    """Locate each source Q's sampled storage, independently of auto-generated IDs."""
    aliases = named_state.state_aliases(source, bits)
    logical = {}
    for (name, index), position in aliases.items():
        net = event['netnames'].get(name)
        if net is None:
            continue
        offset = net.get('offset', 0)
        local = index - offset
        if net.get('upto'):
            local = len(net['bits']) - 1 - local
        if 0 <= local < len(net['bits']):
            bit = net['bits'][local]
            if position in logical and logical[position] != bit:
                raise ValueError('Event lowering changed a named source-state alias')
            logical[position] = bit
    if len(logical) != len(bits):
        raise ValueError('Event model lost named source state')
    initial = named_state.initialization(source)
    event_initial = named_state.initialization(event)
    sampled = {}
    all_event_bits = []
    for cell in event['cells'].values():
        if cell['type'] != '$ff':
            if any(token in cell['type'].lower() for token in ('ff', 'latch', 'mem')):
                raise ValueError('Event lowering left unsupported state')
            continue
        all_event_bits.extend(cell['connections']['Q'])
    positions = {bit: index for index, bit in enumerate(bits)}
    for source_cell in source['cells'].values():
        if source_cell['type'] not in STATE_TYPES:
            continue
        indices = [positions[bit] for bit in source_cell['connections']['Q']]
        current = [logical[index] for index in indices]
        matches = [cell['connections']['Q'] for cell in event['cells'].values()
                   if cell['type'] == '$ff' and cell['connections']['D'] == current
                   and all(event_initial.get(stored) == initial.get(bits[index])
                           for index, stored in zip(indices, cell['connections']['Q']))]
        if len(matches) > 1:
            # Each match is an unconditional $ff with the same full D vector.
            # Equal known Q initial values therefore imply equal Q forever.
            # Select one representation; retain every cell, bit and INIT in
            # the actual event model and in the full event-history proof.
            if (not all(initial.get(bits[index]) in {'0', '1'} for index in indices)
                    or any(len(match) != len(indices) for match in matches)):
                raise ValueError('Multiple sampled aliases require identical complete known initialization')
            matches = [min(matches, key=tuple)]
        if len(matches) != 1:
            raise ValueError('Source-register sampling does not have a unique complete mapping')
        for index, stored in zip(indices, matches[0]):
            sampled[index] = {stored}
    if set(sampled) != set(range(len(bits))) or any(len(value) != 1 for value in sampled.values()):
        raise ValueError('Source-register sampling does not have a unique complete mapping')
    storage = [next(iter(sampled[index])) for index in range(len(bits))]
    if len(set(storage)) != len(storage):
        raise ValueError('Event source-state storage was merged')
    unknown = {bit for bit in all_event_bits if bit not in event_initial}
    if unknown != {storage[index] for index, bit in enumerate(bits) if bit not in initial}:
        raise ValueError('Generated event history has an unreviewed unknown initial bit')
    return storage, event_initial


def prepare_event(source_json, top, work, yosys, timeout):
    work.mkdir()
    (work / 'source.json').write_bytes(Path(source_json).read_bytes())
    script = '\n'.join([
        'read_json source.json', 'clk2fflogic -nopeepopt',
        'opt_expr -keepdc; opt_clean; check -assert', 'write_json event.json', '',
    ])
    (work / 'event.ys').write_text(script)
    code, _ = support.run_stage(yosys, 'event.ys', work, timeout, 'event')
    if code != 0:
        raise ValueError('Conservative global-event conversion failed')
    return read(work / 'event.json')['modules'][top]


def balanced_conjunction(terms):
    """Keep every ordered term, with logarithmic parser nesting depth."""
    terms = tuple(terms)
    if not terms:
        return "1'b1"
    def emit(start, end):
        if end - start == 1:
            return terms[start]
        middle = (start + end) // 2
        return '(' + emit(start, middle) + ' && ' + emit(middle, end) + ')'
    return emit(0, len(terms))


def contract_source(gold, pairs, initial):
    declarations = []
    connections = {'gold': [], 'gate': []}
    equality = []
    defined = []
    lines = []
    for index, (name, port) in enumerate(gold['ports'].items()):
        if name in ('event_source_state', 'event_all_state'):
            continue
        if re.fullmatch(r'[A-Za-z_][A-Za-z0-9_$]*', name) is None:
            if not name or not all(33 <= ord(char) <= 126 for char in name):
                raise ValueError('Unsupported event port identifier')
            identifier = chr(92) + name + ' '
        else:
            identifier = name
        width = len(port['bits'])
        if port['direction'] == 'input':
            declarations.append(f'input wire [{width-1}:0] {identifier}')
            for side in connections:
                connections[side].append(f'.{identifier}({identifier})')
        elif port['direction'] == 'output':
            lines.append(f'wire [{width-1}:0] gold_out_{index}, gate_out_{index};')
            for side in connections:
                connections[side].append(f'.{identifier}({side}_out_{index})')
            equality.append(f'(gold_out_{index} === gate_out_{index})')
            defined.extend(f'!(gold_out_{index}[{bit}] === 1\'bx)' for bit in range(width))
        else:
            raise ValueError('Bidirectional ports require another event contract')
    if not equality:
        raise ValueError('No observable source outputs')
    declarations.extend(['output wire outputs_equal', 'output wire reference_defined',
                         'output wire states_equal', 'output wire initial_relation'])
    lines.insert(0, 'module event_contract(' + ',\n'.join(declarations) + ');')
    lines.append(f'wire [{len(pairs)-1}:0] gold_state, gate_state;')
    all_width = len(gold['ports']['event_all_state']['bits'])
    lines.append(f'wire [{all_width-1}:0] gold_all_state, gate_all_state;')
    for side in connections:
        connections[side].append(f'.event_source_state({side}_state)')
        connections[side].append(f'.event_all_state({side}_all_state)')
        lines.append(side + ' dut_' + side + '(' + ', '.join(connections[side]) + ');')
    shared = [f'(gold_state[{left}] == gate_state[{right}])' for left, right in pairs
              if left not in initial]
    lines.extend([
        'assign outputs_equal = ' + balanced_conjunction(equality) + ';',
        'assign reference_defined = ' + balanced_conjunction(defined) + ';',
        'assign states_equal = ' + balanced_conjunction(f'(gold_state[{left}] === gate_state[{right}])' for left, right in pairs) + ';',
        'assign initial_relation = ' + balanced_conjunction(shared) + ';',
        "reg started = 1'b0;",
        "always @($global_clock) started <= 1'b1;",
        'wire all_state_defined = ' + balanced_conjunction(
            f'!({side}_all_state[{bit}] === 1\'bx)'
            for side in ('gold', 'gate') for bit in range(all_width)) + ';',
        'always @* begin', 'if (!started) assume(initial_relation);',
        "assert(!(started === 1'bx));", 'assert(all_state_defined);',
        'assert(reference_defined);', 'assert(outputs_equal);', 'assert(states_equal);',
        'end', 'endmodule', '',
    ])
    return '\n'.join(lines)


def verify(golden_json, revised_json, top, output, yosys, timeout=60, maxsteps=8):
    output = Path(output)
    output.mkdir(parents=True, exist_ok=False)
    result = {'profile': PROFILE, 'status': 'hold', 'equivalent': None,
              'counterexample': False, 'startup_checked': False,
              'reset_assumptions': [], 'clock_constraints': [],
              'runner_sha256': digest(__file__),
              'golden_model_sha256': digest(golden_json), 'revised_model_sha256': digest(revised_json)}
    try:
        sources = [read(path)['modules'][top] for path in (golden_json, revised_json)]
        if named_state.interface(sources[0]) != named_state.interface(sources[1]):
            raise ValueError('Source interfaces differ')
        bits = [source_state(module) for module in sources]
        pairs = named_state.mapping(sources[0], sources[1], bits[0], bits[1], '')
        initial = [named_state.initialization(module) for module in sources]
        for left, right in pairs:
            if initial[0].get(bits[0][left]) != initial[1].get(bits[1][right]):
                raise ValueError('Source initialization masks or values differ')
        event = [prepare_event(path, top, output / side, yosys, timeout)
                 for path, side in ((golden_json, 'golden'), (revised_json, 'revised'))]
        storage = [event_storage(source, model, state_bits)[0]
                   for source, model, state_bits in zip(sources, event, bits)]
        for model, state_bits in zip(event, storage):
            if any(name in model['ports'] for name in ('event_source_state', 'event_all_state')):
                raise ValueError('Reserved event-state port collision')
            model['attributes'] = {}
            model['ports']['event_source_state'] = {'direction': 'output', 'bits': state_bits}
            model['ports']['event_all_state'] = {
                'direction': 'output',
                'bits': [bit for cell in model['cells'].values() if cell['type'] == '$ff'
                         for bit in cell['connections']['Q']],
            }
        if len(event[0]['ports']['event_all_state']['bits']) != len(event[1]['ports']['event_all_state']['bits']):
            raise ValueError('Compiled event-state dimensions differ')
        write(output / 'exposed.json', {'modules': dict(zip(('gold', 'gate'), event))})
        known = {index: initial[0][bit] for index, bit in enumerate(bits[0]) if bit in initial[0]}
        (output / 'contract.sv').write_text(contract_source(event[0], pairs, known))
        result.update(source_state_bits=len(bits[0]), source_known_initial_bits=len(known),
                      shared_unknown_source_bits=len(bits[0])-len(known), state_mapping=pairs)
        setup = '\n'.join([
            'read_json exposed.json', 'read_verilog -formal -sv contract.sv',
            'hierarchy -check -top event_contract',
            'proc -noopt; flatten; opt_expr -keepdc; opt_clean; chformal -lower; check -assert', '',
        ])
        commands = {
            'initial': 'sat -seq 1 -set-assumes -set-def-inputs -set-init-def -show-ports -dump_json initial_witness.json',
            'startup_reference': 'sat -seq 2 -set-assumes -set-def-inputs -set-init-def -prove reference_defined 1 -verify -show-ports -dump_json undefined_witness.json',
            'startup_outputs': 'sat -seq 2 -set-assumes -set-def-inputs -set-init-def -prove outputs_equal 1 -verify -show-ports -dump_json output_witness.json',
            'induction': f'sat -seq 2 -tempinduct -maxsteps {maxsteps} -set-assumes -set-def-inputs -set-init-def -prove-asserts -verify -show-ports -dump_json induction_witness.json',
        }
        for name, command in commands.items():
            (output / (name + '.ys')).write_text(setup + command + '\n')
            code, log = support.run_stage(yosys, name + '.ys', output, timeout, name)
            if name == 'initial':
                if code != 0 or 'SAT solving finished - model found:' not in log:
                    raise ValueError('Shared initial event domain is empty or unproven')
                result['initial_domain_nonempty'] = True
            elif name.startswith('startup'):
                passed = code == 0 and 'SAT proof finished - no model found: SUCCESS!' in log
                if not passed:
                    if (name == 'startup_outputs' and 'SAT proof finished - model found: FAIL!' in log
                            and (output / 'output_witness.json').is_file()):
                        result.update(status='non_equivalent', equivalent=False, counterexample=True)
                        break
                    raise ValueError('Reference startup output is undefined or its proof is incomplete')
                if name == 'startup_outputs':
                    result['startup_checked'] = True
            else:
                if code == 0 and 'Induction step proven: SUCCESS!' in log:
                    result.update(status='equivalent', equivalent=True, reference_domain_defined=True)
                else:
                    raise ValueError('Global-event invariant or unbounded induction remains unproven')
    except Exception as error:
        result['hold'] = f'{type(error).__name__}: {error}'
    write(output / 'result.json', result)
    return result


# The original DFF event constructor remains the actual delegated function.
_prepare_event_without_latch_normalization = prepare_event

def prepare_event(source_json, top, work, yosys, timeout):
    source = read(source_json)['modules'][top]
    if not any(cell['type'] == '$dlatch' for cell in source['cells'].values()):
        return _prepare_event_without_latch_normalization(source_json, top, work, yosys, timeout)
    import latch_inactive_data
    normalized = latch_inactive_data.normalize(source_json, top, work.parent / (work.name + '_latch_normalization'), yosys, timeout)
    return _prepare_event_without_latch_normalization(normalized, top, work, yosys, timeout)
