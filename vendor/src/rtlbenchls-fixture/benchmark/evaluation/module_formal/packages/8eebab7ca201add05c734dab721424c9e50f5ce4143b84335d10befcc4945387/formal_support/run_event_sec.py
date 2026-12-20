#!/usr/bin/env python3
"""Experimental SEC over global input-change steps using clk2fflogic.

Initialization holds reset while the clock visits 0, 1, 0. Later clock/reset
values are arbitrary. Yosys's documented negative-hold-time model is retained.
Results need a matching commercial timing-contract review before admission.
"""

import argparse
import hashlib
import json
from pathlib import Path
import shutil
import subprocess

import run_reset_sec as support


def verify(golden, revised, top, clock, reset, active, output, timeout=30, maxsteps=12, yosys=None):
    for name in (top, clock, reset):
        support.identifier(name)
    output = Path(output).resolve()
    output.mkdir(parents=True, exist_ok=True)
    if (output / 'result.json').exists():
        raise ValueError('Use a new directory to preserve event-proof evidence')
    golden, revised = Path(golden).resolve(strict=True), Path(revised).resolve(strict=True)
    yosys = yosys or shutil.which('yosys') or str(support.PINNED_YOSYS)
    result = {
        'status': 'hold', 'equivalent': None, 'counterexample': False,
        'top': top, 'clock': clock, 'reset': reset, 'reset_active': active,
        'runner_sha256': hashlib.sha256(Path(__file__).read_bytes()).hexdigest(),
        'golden_sha256': hashlib.sha256(golden.read_bytes()).hexdigest(),
        'revised_sha256': hashlib.sha256(revised.read_bytes()).hexdigest(),
        'contract_parity_reviewed': False,
        'contract': 'global input-change steps; reset active while clock visits 0,1,0; arbitrary later inputs/reset/clock; clk2fflogic negative-hold-time model',
    }
    try:
        lines = []
        for path, label in ((golden, 'gold'), (revised, 'gate')):
            lines += ['design -reset', f'read_verilog -sv {support.quote(path)}',
                      f'hierarchy -check -top {top}',
                      'proc; opt; memory; opt; flatten; check -assert',
                      f'write_json {label}.json', f'design -stash {label}']
        lines += ['design -reset', f'design -copy-from gold -as gold {top}',
                  f'design -copy-from gate -as gate {top}',
                  'miter -equiv -flatten gold gate miter',
                  'clk2fflogic', 'write_json miter.json']
        (output / 'prepare.ys').write_text('\n'.join(lines) + '\n')
        code, log = support.run_stage(yosys, 'prepare.ys', output, timeout, 'prepare')
        if code != 0:
            raise ValueError('Event-model elaboration failed')
        for side in ('gold', 'gate'):
            module = json.loads((output / (side + '.json')).read_text())['modules'][top]
            for name in (clock, reset):
                if name not in module['ports'] or module['ports'][name]['direction'] != 'input' or len(module['ports'][name]['bits']) != 1:
                    raise ValueError('Clock/reset must be scalar inputs')
            allowed = support.SUPPORTED_STATE | {'$adff', '$adffe'}
            state_bits = 0
            for cell in module['cells'].values():
                if cell['type'] in allowed:
                    if cell['connections']['CLK'] != module['ports'][clock]['bits']:
                        raise ValueError('Additional/gated clocks need a reviewed initialization sequence')
                    state_bits += len(cell['connections']['Q'])
                elif any(word in cell['type'].lower() for word in ('ff', 'latch', 'mem')):
                    raise ValueError('Unsupported event initialization state: ' + cell['type'])
            if state_bits > 4096:
                raise ValueError('State exceeds event-probe resource limit')
        miter = json.loads((output / 'miter.json').read_text())['modules']['miter']
        inputs = [(name, port) for name, port in miter['ports'].items() if port['direction'] == 'input']
        declarations = [f'input wire [{len(port["bits"])-1}:0] {support.identifier(name)}' for name, port in inputs]
        connections = [f'.{name}({name})' for name, port in inputs] + ['.trigger(trigger)']
        text = '\n'.join([
            'module event_contract(' + ',\n'.join(declarations) + ');',
            'wire trigger;', 'miter dut(' + ', '.join(connections) + ');',
            "reg [1:0] phase = 2'b00;",
            "always @($global_clock) if (phase < 3) phase <= phase + 1'b1;",
            'always @* begin',
            'if (phase < 3) begin',
            f'assume(in_{reset} == 1\'b{active});',
            f'assume(in_{clock} == (phase == 1));',
            'end', 'assert(phase < 3 || !trigger);', 'end', 'endmodule', '',
        ])
        (output / 'contract.sv').write_text(text)
        script = '\n'.join([
            'read_json miter.json', 'read_verilog -formal -sv contract.sv',
            'prep -flatten -top event_contract', 'opt; chformal -lower; check -assert',
            f'sat -seq 4 -tempinduct -maxsteps {maxsteps} -set-assumes -set-def-inputs '
            '-set-init-def -prove-asserts -verify -show-ports -dump_json witness.json', '',
        ])
        (output / 'proof.ys').write_text(script)
        code, log = support.run_stage(yosys, 'proof.ys', output, timeout, 'proof')
        equivalent = code == 0 and 'Induction step proven: SUCCESS!' in log
        counterexample = 'model found for base case' in log.lower() and (output / 'witness.json').exists()
        result.update(equivalent=True if equivalent else False if counterexample else None,
                      counterexample=counterexample,
                      status='equivalent' if equivalent else 'non_equivalent' if counterexample else 'hold')
    except (ValueError, KeyError, OSError, subprocess.SubprocessError) as error:
        result['hold'] = str(error)
    result['artifact_sha256'] = {path.name: hashlib.sha256(path.read_bytes()).hexdigest()
                                for path in output.iterdir() if path.name in
                                {'prepare.ys','gold.json','gate.json','miter.json','contract.sv','proof.ys','proof.log','witness.json'}}
    (output / 'result.json').write_text(json.dumps(result, indent=2) + '\n')
    return result


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--golden', type=Path, required=True)
    parser.add_argument('--revised', type=Path, required=True)
    parser.add_argument('--top', required=True)
    parser.add_argument('--clock', required=True)
    parser.add_argument('--reset', required=True)
    parser.add_argument('--reset-active', type=int, choices=(0, 1), required=True)
    parser.add_argument('--output', type=Path, required=True)
    parser.add_argument('--timeout', type=int, default=30)
    parser.add_argument('--yosys')
    args = parser.parse_args()
    result = verify(args.golden, args.revised, args.top, args.clock, args.reset,
                    args.reset_active, args.output, args.timeout, yosys=args.yosys)
    print(json.dumps(result, indent=2))
    return 0 if result['equivalent'] is True else 1 if result['counterexample'] else 2


if __name__ == '__main__':
    raise SystemExit(main())
