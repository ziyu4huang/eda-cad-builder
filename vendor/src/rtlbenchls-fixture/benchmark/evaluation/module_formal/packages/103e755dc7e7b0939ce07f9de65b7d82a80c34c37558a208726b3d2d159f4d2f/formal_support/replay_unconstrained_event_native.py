#!/usr/bin/env python3
"""Prepare and classify an independent FPV replay of the compiled event graph.

Both engines use the pinned conservative source/event frontend. Native replay
replaces only implicit global $ff ticks with an artificial clock. Original clock
inputs stay unrestricted data inputs. No reset prefix or frequency relationship
is introduced, and every generated/source initialization literal is explicit.
"""

from copy import deepcopy
import hashlib
import json
from pathlib import Path
import re

import run_reset_sec as support
import run_unconstrained_event_sec as event
import run_state_correspondence_sec as named_state


PROPERTY = 'event_contract.observations_match'
INITIALIZER = re.compile(
    r"^\s*reg\s+(?:\[[^]]+\]\s+)?(\w+)\s*=\s*(\d+'[bdh][0-9a-fxz]+);\s*$",
    re.MULTILINE | re.IGNORECASE,
)


def connect_emitted_port_aliases(wrapper, design, output):
    """Carry only actual emitted port renames into the two DUT connections."""
    bindings = {}
    for side, module in design['modules'].items():
        mapping = event.read(output / (side + '.identifier_map.json'))
        readback = event.read(output / (side + '.readback.json'))['modules'][side]
        prefix = side + ' dut_' + side + '('
        lines = wrapper.splitlines(keepends=True)
        selected = [index for index, line in enumerate(lines) if line.startswith(prefix)]
        if len(selected) != 1:
            raise ValueError('Native contract must contain exactly one matching DUT instance')
        index = selected[0]
        line = lines[index]
        aliases = {}
        for name, port in module['ports'].items():
            simple = re.fullmatch(r'[A-Za-z_][A-Za-z0-9_$]*', name) is not None
            original_identifier = name if simple else chr(92) + name + ' '
            token = chr(92) + name
            emitted_name = mapping.get(token, name)
            recovered = readback['ports'].get(emitted_name)
            if (recovered is None or recovered['direction'] != port['direction']
                    or len(recovered['bits']) != len(port['bits'])):
                raise ValueError('Native emitted port alias lost its complete original interface')
            expected = '.' + original_identifier + '('
            if line.count(expected) != 1:
                raise ValueError('Original native contract port connection is missing or duplicated')
            if emitted_name != name:
                if not re.fullmatch(r'native_event_net_[0-9a-f]{20}', emitted_name):
                    raise ValueError('Native port alias is not an actual deterministic emitter name')
                line = line.replace(expected, '.' + emitted_name + '(', 1)
                aliases[name] = emitted_name
        if len(set(aliases.values())) != len(aliases):
            raise ValueError('Original native ports collided during identifier transport')
        lines[index] = line
        wrapper = ''.join(lines)
        bindings[side] = aliases
    event.write(output / 'public_port_aliases.json', bindings)
    return wrapper


def prepare(local, output, yosys, timeout):
    local, output = Path(local), Path(output)
    output.mkdir(parents=True, exist_ok=False)
    receipt = event.read(local / 'result.json')
    if not receipt.get('initial_domain_nonempty'):
        raise ValueError('A checked nonempty source-state domain is required')
    design = deepcopy(event.read(local / 'exposed.json'))
    state_lines = []
    emitted = []
    total_known = 1  # The contract's startup marker is initialized, not source reset.
    for side, module in design['modules'].items():
        original_initial = named_state.initialization(module)
        original_state = {bit for cell in module['cells'].values() if cell['type'] == '$ff'
                          for bit in cell['connections']['Q']}
        expected_known = len(original_state.intersection(original_initial))
        # Port aliases become the emitter's canonical register names. Copy the
        # resolved bit initialization onto those aliases before Verilog emission.
        for name in ('event_source_state', 'event_all_state'):
            port = module['ports'][name]
            value = ''.join(original_initial.get(bit, 'x') for bit in reversed(port['bits']))
            module['netnames'][name] = {
                'hide_name': 0, 'bits': port['bits'],
                'attributes': {'init': value} if any(bit in '01' for bit in value) else {},
            }
        if 'formal_step_clk' in module['ports']:
            raise ValueError('Native global clock identifier collision')
        bits = [bit for net in module['netnames'].values() for bit in net['bits'] if isinstance(bit, int)]
        step = max(bits) + 1
        module['ports']['formal_step_clk'] = {'direction': 'input', 'bits': [step]}
        for cell in module['cells'].values():
            if cell['type'] == '$ff':
                cell['type'] = '$dff'
                cell['parameters']['CLK_POLARITY'] = '1'
                cell['connections']['CLK'] = [step]
                cell['port_directions']['CLK'] = 'input'
            elif any(token in cell['type'].lower() for token in ('ff', 'latch', 'mem')):
                raise ValueError('Native event graph contains unconverted state')
        event.write(output / (side + '.json'), {'modules': {side: module}})
        script = f'read_json {side}.json\nwrite_verilog -noattr -nohex {side}.raw.v\n'
        (output / (side + '.ys')).write_text(script)
        code, _ = support.run_stage(yosys, side + '.ys', output, timeout, side)
        if code != 0:
            raise ValueError('Native global-event model emission failed')
        raw_text = (output / (side + '.raw.v')).read_text()
        # Yosys emits escaped register identifiers for helper-vector slices.
        # Rename identifiers consistently; expressions and literals are retained.
        if 'native_event_net_' in raw_text:
            raise ValueError('Native event identifier prefix collision')
        escaped = set(re.findall(r'\\[^\s]+(?=\s)', raw_text))
        renames = {name: 'native_event_net_' + hashlib.sha256(name.encode()).hexdigest()[:20]
                   for name in escaped}
        text = re.sub(r'\\[^\s]+(?=\s)', lambda match: renames[match.group()], raw_text)
        from native_initial_literals import normalize_initializers
        text = normalize_initializers(text)
        (output / (side + '.v')).write_text(text)
        event.write(output / (side + '.identifier_map.json'), renames)
        values = INITIALIZER.findall(text)
        if len(values) != len(re.findall(r'^\s*reg\s+[^;]+=[^;]+;', text, re.M)):
            raise ValueError('Native initializer name cannot be resolved safely')
        resolved_known = 0
        for name, value in values:
            width, radix, digits = re.fullmatch(r"(\d+)'([bdh])([0-9a-fxz]+)", value, re.I).groups()
            if radix.lower() != 'b' or set(digits.lower()) - {'0', '1', 'x'} or len(digits) != int(width):
                raise ValueError('Native event initializer needs a fully resolved binary literal')
            known = sum(bit in '01' for bit in digits)
            if known:
                state_lines.append(f'dut_{side}.{name} {value}')
                resolved_known += known
        if resolved_known != expected_known:
            raise ValueError('Emitted native initializers omit or duplicate resolved event-state bits')
        total_known += resolved_known
        check_script = '\n'.join([
            f'read_verilog -sv {side}.v', f'hierarchy -check -top {side}',
            'proc -noopt; check -assert', f'write_json {side}.readback.json', '',
        ])
        (output / (side + '.readback.ys')).write_text(check_script)
        code, _ = support.run_stage(yosys, side + '.readback.ys', output, timeout, side + '.readback')
        if code != 0:
            raise ValueError('Emitted native model did not round-trip through the RTL frontend')
        readback = event.read(output / (side + '.readback.json'))['modules'][side]
        recovered_initial = named_state.initialization(readback)
        for name in ('event_source_state', 'event_all_state'):
            expected_values = [original_initial.get(bit) for bit in module['ports'][name]['bits']]
            recovered_values = [recovered_initial.get(bit) for bit in readback['ports'][name]['bits']]
            if expected_values != recovered_values:
                raise ValueError('Native RTL emission changed an initialization mask or value')
        emitted.append(text)
    wrapper = (local / 'contract.sv').read_text()
    marker = 'always @* begin\nif (!started) assume(initial_relation);'
    if wrapper.count(marker) != 1:
        raise ValueError('Local event assumption block is not unique')
    wrapper = wrapper[:wrapper.index(marker)]
    wrapper = wrapper.replace('module event_contract(', 'module event_contract(input wire formal_step_clk,\n', 1)
    wrapper = wrapper.replace('always @($global_clock)', 'always @(posedge formal_step_clk)')
    for side in ('gold', 'gate'):
        wrapper = wrapper.replace(f'{side} dut_{side}(', f'{side} dut_{side}(.formal_step_clk(formal_step_clk), ', 1)
    wrapper = connect_emitted_port_aliases(wrapper, design, output)
    wrapper += ('observations_match: assert property (@(posedge formal_step_clk) '
                'outputs_equal && states_equal);\nendmodule\n')
    state_lines.append("started 1'b0")
    (output / 'combined.v').write_text('\n'.join(emitted) + '\n' + wrapper)
    (output / 'initial_values.txt').write_text('\n'.join(state_lines) + '\n')
    result = {'profile': event.PROFILE, 'property': PROPERTY,
              'known_initial_bits': total_known, 'initial_values': state_lines,
              'local_result_sha256': event.digest(local / 'result.json'),
              'combined_sha256': event.digest(output / 'combined.v'),
              'frontend_shared': True, 'reset_assumptions': [], 'source_clock_constraints': []}
    event.write(output / 'preparation.json', result)
    return result


def script(identity, preparation):
    support.identifier(identity)
    lines = [
        'clear -all', f'analyze -sv ./input/rtl/{identity}.v0.v',
        'elaborate -top event_contract -disable_auto_bbox', 'clock formal_step_clk',
        'set init_file [open ./initial_values.txt w]',
    ]
    lines.extend('puts $init_file {' + value + '}' for value in preparation['initial_values'])
    lines.extend([
        'close $init_file', 'reset -init_state ./initial_values.txt',
        'assume -env {started || initial_relation}', 'prove -all', '',
    ])
    return '\n'.join(lines)


def classify(log, expected_known):
    errors = bool(re.search(r'(?m)^ERROR', log))
    blackboxed = 'automatically black boxed' in log.lower()
    proven = bool(re.search(r'IPF057[^\n]*property "' + re.escape(PROPERTY) + r'" was proven', log))
    cex = re.search(r'IPF055[^\n]*counterexample \(cex\) with (\d+) cycles[^\n]*property "'
                    + re.escape(PROPERTY) + '"', log)
    assigned = re.findall(r'Assigned values for (\d+) of \d+ design flops', log)
    covered = bool(assigned) and int(assigned[-1]) == expected_known
    verdict = 'inconclusive'
    if not errors and not blackboxed and covered:
        if cex:
            verdict = 'non_equivalent'
        elif proven:
            verdict = 'equivalent'
    return {'verdict': verdict, 'unbounded_property_proven': proven,
            'counterexample': bool(cex), 'property': PROPERTY,
            'tool_errors': errors, 'automatic_blackboxing': blackboxed,
            'initialization_covered': covered, 'expected_initial_bits': expected_known,
            'assigned_initial_bits': int(assigned[-1]) if assigned else None}
