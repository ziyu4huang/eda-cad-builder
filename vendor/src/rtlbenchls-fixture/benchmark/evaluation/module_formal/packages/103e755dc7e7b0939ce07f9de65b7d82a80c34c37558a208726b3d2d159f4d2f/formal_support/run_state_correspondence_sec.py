#!/usr/bin/env python3
"""Checked SEC from named, shared unknown initial state; no reset assumption.

Both the initial domain and temporal base case are checked. State equality is a
proved induction invariant, not an assumption about output equality in the past.
Unsupported mapping or auxiliary-invariant failures remain inconclusive.
"""

import argparse
import copy
import hashlib
import json
from pathlib import Path
import shutil
import subprocess

import run_reset_sec as support


def initialization(module):
    values = {}
    for net in module['netnames'].values():
        value = net.get('attributes', {}).get('init')
        if value is None:
            continue
        if len(value) != len(net['bits']):
            raise ValueError('Malformed initialization attribute')
        for bit, initial in zip(net['bits'], reversed(value)):
            if initial not in ('0', '1'):
                continue
            if bit in values and values[bit] != initial:
                raise ValueError('Contradictory initialization attributes')
            values[bit] = initial
    return values


def exposed_state(module):
    module = copy.deepcopy(module)
    bits = []
    for cell in module['cells'].values():
        if cell['type'] in support.SUPPORTED_STATE:
            bits.extend(cell['connections']['Q'])
    if len(set(bits)) != len(bits) or not all(isinstance(bit, int) for bit in bits):
        raise ValueError('State bit drivers need further review')
    if 'evaluation_state' in module['ports'] or 'evaluation_state' in module['netnames']:
        raise ValueError('Reserved state interface name collision')
    module['ports']['evaluation_state'] = {'direction': 'output', 'bits': bits or ['0']}
    module['attributes'] = {}
    return module, bits


def state_aliases(module, bits, prefix=''):
    positions = {bit: index for index, bit in enumerate(bits)}
    aliases = {}
    for name, net in module['netnames'].items():
        attributes = net.get('attributes', {})
        explicit_local_hdl_name = (isinstance(attributes.get('hdlname'), str)
                                   and bool(attributes['hdlname'])
                                   and isinstance(attributes.get('src'), str)
                                   and bool(attributes['src']))
        if net.get('hide_name') and not explicit_local_hdl_name:
            continue
        if prefix and name.startswith(prefix):
            name = name[len(prefix):]
        width = len(net['bits'])
        offset = net.get('offset', 0)
        for index, bit in enumerate(net['bits']):
            if bit not in positions:
                continue
            logical = offset + (width - 1 - index if net.get('upto') else index)
            aliases[(name, logical)] = positions[bit]
    return aliases


def mapping(gold, gate, gold_bits, gate_bits, prefix):
    left = state_aliases(gold, gold_bits)
    right = state_aliases(gate, gate_bits, prefix)
    pairs = {}
    used_right = set()
    for alias in sorted(set(left) & set(right)):
        lhs, rhs = left[alias], right[alias]
        if lhs in pairs or rhs in used_right:
            continue
        pairs[lhs] = rhs
        used_right.add(rhs)
    if len(pairs) != len(gold_bits) or len(used_right) != len(gate_bits):
        raise ValueError('Complete state correspondence could not be established from named signals')
    return sorted(pairs.items())


def validate_clock(module, clock):
    support.validate_state(module, clock)
    clock_bits = module['ports'][clock]['bits']
    if module['ports'][clock]['direction'] != 'input':
        raise ValueError('Clock must be an input')
    if not isinstance(clock_bits[0], int):
        raise ValueError('Clock must be an unconstrained input signal, not a constant')
    for name, port in module['ports'].items():
        if port['direction'] == 'inout':
            raise ValueError('Bidirectional ports need another harness')
        if port['direction'] == 'output' and set(port['bits']) & set(clock_bits):
            raise ValueError('Clock forwarded as data needs an event-based harness')
    for cell in module['cells'].values():
        for name, connected in cell['connections'].items():
            if cell['port_directions'].get(name) != 'input' or not set(connected) & set(clock_bits):
                continue
            if cell['type'] not in support.SUPPORTED_STATE or name != 'CLK':
                raise ValueError('Clock used as data or a derived clock needs another harness')


def interface(module):
    return {name: (port['direction'], len(port['bits']), port.get('offset', 0), port.get('upto', 0))
            for name, port in module['ports'].items()}


def wrapper(gold, gate, gold_bits, gate_bits, pairs, clock):
    inputs = [(name, port) for name, port in gold['ports'].items() if port['direction'] == 'input']
    outputs = [(name, port) for name, port in gold['ports'].items()
               if port['direction'] == 'output' and name != 'evaluation_state']
    if not outputs:
        raise ValueError('No observable outputs')
    declarations = [f'input wire [{len(port["bits"])-1}:0] {support.identifier(name)}' for name, port in inputs]
    declarations += ['output wire outputs_equal', 'output wire reference_defined', 'output wire states_equal']
    connections = [f'.{name}({name})' for name, port in inputs]
    lines = ['module state_contract(' + ',\n'.join(declarations) + ');',
             f'wire [{max(1,len(gold_bits))-1}:0] gold_state;',
             f'wire [{max(1,len(gate_bits))-1}:0] gate_state;']
    gold_connections = list(connections)
    gate_connections = list(connections)
    equality = []
    defined = []
    for index, (name, port) in enumerate(outputs):
        width = len(port['bits'])
        lines.append(f'wire [{width-1}:0] gold_out_{index}, gate_out_{index};')
        gold_connections.append(f'.{name}(gold_out_{index})')
        gate_connections.append(f'.{name}(gate_out_{index})')
        equality.append(f'(gold_out_{index} === gate_out_{index})')
        defined += [f'!(gold_out_{index}[{bit}] === 1\'bx)' for bit in range(width)]
    gold_connections.append('.evaluation_state(gold_state)')
    gate_connections.append('.evaluation_state(gate_state)')
    lines += ['gold dut_gold(' + ', '.join(gold_connections) + ');',
              'gate dut_gate(' + ', '.join(gate_connections) + ');',
              'assign outputs_equal = ' + ' && '.join(equality) + ';',
              'assign reference_defined = ' + ' && '.join(defined) + ';']
    state_equality = [f'(gold_state[{left}] === gate_state[{right}])' for left, right in pairs]
    lines.append('assign states_equal = ' + (' && '.join(state_equality) or "1'b1") + ';')
    gold_init, gate_init = initialization(gold), initialization(gate)
    free_pairs = [(left, right) for left, right in pairs
                  if gold_bits[left] not in gold_init and gate_bits[right] not in gate_init]
    conditions = [f'(gold_state[{left}] == gate_state[{right}])' for left, right in free_pairs]
    lines += ["reg started = 1'b0;", f'always @(posedge {clock}) started <= 1\'b1;',
              'always @* begin']
    if conditions:
        lines.append('if (!started) assume(' + ' && '.join(conditions) + ');')
    lines += ['assert(reference_defined);', 'assert(outputs_equal);', 'assert(states_equal);',
              'end', 'endmodule', '']
    return '\n'.join(lines), len(free_pairs)


def witness_has_zero(path, signal):
    if not path.exists():
        return False
    data = json.loads(path.read_text())
    return any(row.get('name') == signal and '0' in row.get('wave', '') for row in data.get('signal', []))


def verify(golden, revised, top, clock, output, candidate_prefix='', timeout=30, maxsteps=8, yosys=None):
    for name in (top, clock):
        support.identifier(name)
    golden, revised = Path(golden).resolve(strict=True), Path(revised).resolve(strict=True)
    output = Path(output).resolve()
    output.mkdir(parents=True, exist_ok=True)
    if (output / 'result.json').exists():
        raise ValueError('Use a new output directory for changed evidence')
    yosys = yosys or shutil.which('yosys') or str(support.PINNED_YOSYS)
    result = {'status': 'hold', 'equivalent': None, 'counterexample': False, 'top': top, 'clock': clock,
              'golden_sha256': hashlib.sha256(golden.read_bytes()).hexdigest(),
              'revised_sha256': hashlib.sha256(revised.read_bytes()).hexdigest(),
              'runner_sha256': hashlib.sha256(Path(__file__).read_bytes()).hexdigest(),
              'support_sha256': hashlib.sha256(Path(support.__file__).read_bytes()).hexdigest(),
              'contract': 'single rising-edge clock; no reset assumption; named unknown initial register bits shared; RTL initialization retained; all source outputs defined; checked base and temporal induction'}
    try:
        preparation = []
        for source, name in ((golden, 'gold'), (revised, 'gate')):
            preparation += ['design -reset', f'read_verilog -sv {support.quote(source)}',
                            f'hierarchy -check -top {top}', 'proc -noopt; flatten; opt_expr -keepdc; opt_clean',
                            'memory_collect; memory_map; opt_expr -keepdc; opt_clean; check -assert',
                            f'write_json {name}.json']
        (output / 'prepare.ys').write_text('\n'.join(preparation) + '\n')
        code, log = support.run_stage(yosys, 'prepare.ys', output, timeout, 'prepare')
        if code != 0:
            raise ValueError('Frontend or state lowering failed')
        modules = [json.loads((output / (name + '.json')).read_text())['modules'][top] for name in ('gold','gate')]
        for module in modules:
            validate_clock(module, clock)
        if interface(modules[0]) != interface(modules[1]):
            raise ValueError('Default interfaces differ')
        (gold, gold_bits), (gate, gate_bits) = map(exposed_state, modules)
        if max(len(gold_bits), len(gate_bits)) > 4096:
            raise ValueError('State exceeds this proof resource limit')
        try:
            pairs = mapping(gold, gate, gold_bits, gate_bits, candidate_prefix)
        except ValueError:
            marker = '__qualification_reference_' + result['golden_sha256'][:16]
            if candidate_prefix or marker not in revised.read_text():
                raise
            candidate_prefix = 'original.'
            pairs = mapping(gold, gate, gold_bits, gate_bits, candidate_prefix)
        result['candidate_state_prefix'] = candidate_prefix
        text, shared = wrapper(gold, gate, gold_bits, gate_bits, pairs, clock)
        result.update(state_bits=len(gold_bits), shared_unknown_state_bits=shared,
                      state_mapping=[[left,right] for left,right in pairs])
        (output / 'exposed.json').write_text(json.dumps({'modules': {'gold': gold, 'gate': gate}}))
        (output / 'contract.sv').write_text(text)
        setup = '\n'.join(['read_json exposed.json', 'read_verilog -formal -sv contract.sv',
                           'hierarchy -check -top state_contract', 'proc -noopt; flatten',
                           'opt_expr -keepdc; opt_clean; chformal -lower; check -assert']) + '\n'
        initial = setup + 'sat -seq 1 -set-assumes -set-def-inputs -set-init-def -show-ports\n'
        (output / 'initial.ys').write_text(initial)
        code, log = support.run_stage(yosys, 'initial.ys', output, timeout, 'initial')
        if code != 0 or 'SAT solving finished - model found:' not in log:
            raise ValueError('Initial state correspondence domain is empty or unproven')
        result['initial_domain_nonempty'] = True
        proof = setup + (f'sat -seq 2 -tempinduct -maxsteps {maxsteps} -set-assumes -set-def-inputs '
                         '-set-init-def -prove-asserts -verify -show-ports -dump_json witness.json\n')
        (output / 'proof.ys').write_text(proof)
        code, log = support.run_stage(yosys, 'proof.ys', output, timeout, 'proof')
        proved = code == 0 and 'Induction step proven: SUCCESS!' in log
        base_failure = 'model found for base case' in log.lower()
        reference_undefined = witness_has_zero(output / 'witness.json', 'reference_defined')
        counterexample = (base_failure and not reference_undefined and
                          witness_has_zero(output / 'witness.json', 'outputs_equal'))
        result.update(equivalent=True if proved else False if counterexample else None,
                      counterexample=counterexample, reference_domain_defined=not reference_undefined,
                      status='equivalent' if proved else 'non_equivalent' if counterexample else 'hold')
        if not proved and not counterexample:
            result['hold'] = 'Reference domain, state invariant or induction requires further review'
    except (ValueError, OSError, KeyError, subprocess.SubprocessError) as error:
        result['hold'] = str(error)
    result['artifact_sha256'] = {path.name: hashlib.sha256(path.read_bytes()).hexdigest()
                                for path in output.iterdir() if path.name in
                                {'prepare.ys','gold.json','gate.json','exposed.json','contract.sv','initial.ys','initial.log','proof.ys','proof.log','witness.json'}}
    (output / 'result.json').write_text(json.dumps(result, indent=2) + '\n')
    return result


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--golden', type=Path, required=True)
    parser.add_argument('--revised', type=Path, required=True)
    parser.add_argument('--top', required=True)
    parser.add_argument('--clock', required=True)
    parser.add_argument('--output', type=Path, required=True)
    parser.add_argument('--candidate-prefix', default='')
    parser.add_argument('--yosys')
    parser.add_argument('--timeout', type=int, default=30)
    args = parser.parse_args()
    result = verify(args.golden, args.revised, args.top, args.clock, args.output,
                    args.candidate_prefix, args.timeout, yosys=args.yosys)
    print(json.dumps(result, indent=2))
    return 0 if result['equivalent'] is True else 1 if result['counterexample'] else 2


if __name__ == '__main__':
    raise SystemExit(main())
