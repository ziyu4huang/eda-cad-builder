#!/usr/bin/env python3
"""Prove single-clock synchronous equivalence after a declared reset edge.

The first abstract rising edge has reset asserted. Afterwards reset and other
inputs are unconstrained defined values. State before reset is arbitrary.
The base case and induction step are both checked; a bounded pass is never
reported as equivalence. Unsupported clock/reset structures are holds.
"""

import argparse
import hashlib
import json
from pathlib import Path
import re
import shutil
import subprocess
import time


PINNED_YOSYS = Path("yosys")
SUPPORTED_STATE = {'$dff', '$dffe', '$sdff', '$sdffe', '$sdffce'}


def identifier(value):
    if not re.fullmatch(r'[A-Za-z_][A-Za-z0-9_$]*', value):
        raise ValueError(f'Unsupported identifier: {value!r}')
    return value


def quote(path):
    text = str(path)
    if any(char in text for char in ('\n', '\r', '\x00')):
        raise ValueError('Unsafe source path')
    return '"' + text.replace('\\', '\\\\').replace('"', '\\"') + '"'


def preparation(golden, revised, top):
    commands = []
    for source, saved in ((golden, 'gold'), (revised, 'gate')):
        commands += ['design -reset', f'read_verilog -sv {quote(source)}',
                     f'hierarchy -check -top {top}',
                     'proc; opt; memory; opt; flatten; check -assert',
                     f'write_json {saved}.json',
                     f'design -stash {saved}']
    commands += ['design -reset', f'design -copy-from gold -as gold {top}',
                 f'design -copy-from gate -as gate {top}',
                 'miter -equiv -flatten gold gate miter', 'prep -top miter',
                 'write_json miter.json', 'write_verilog miter.v']
    return '\n'.join(commands) + '\n'


def validate_state(module, clock_port):
    ports = module['ports']
    if clock_port not in ports or len(ports[clock_port]['bits']) != 1:
        raise ValueError('Clock must be a scalar port')
    clock_bit = ports[clock_port]['bits']
    for cell in module['cells'].values():
        kind = cell['type']
        if kind in SUPPORTED_STATE:
            if cell['connections']['CLK'] != clock_bit:
                raise ValueError('Gated or multiple clock domains require a separate harness')
            if int(cell['parameters']['CLK_POLARITY'], 2) != 1:
                raise ValueError('Only rising-edge clock contracts are supported')
        elif any(token in kind.lower() for token in ('ff', 'latch', 'mem')):
            raise ValueError(f'Unsupported state/reset structure: {kind}')


def contract_wrapper(module, clock, reset, active):
    ports = module['ports']
    clock_port = 'in_' + clock
    reset_port = 'in_' + reset
    for name in (clock_port, reset_port):
        if name not in ports or ports[name]['direction'] != 'input' or len(ports[name]['bits']) != 1:
            raise ValueError(f'Contract requires a scalar input: {name}')
    validate_state(module, clock_port)
    inputs = [(name, port) for name, port in ports.items() if port['direction'] == 'input']
    declarations = []
    for name, port in inputs:
        identifier(name)
        declarations.append(f'input wire [{len(port["bits"])-1}:0] {name}')
    connections = [f'.{name}({name})' for name, _ in inputs]
    connections.append('.trigger(trigger)')
    return '\n'.join([
        'module sec_contract(' + ', '.join(declarations) + ');',
        'wire trigger;',
        'miter dut(' + ', '.join(connections) + ');',
        "reg started = 1'b0;",
        f"always @(posedge {clock_port}) started <= 1'b1;",
        'always @* begin',
        f"  if (!started) assume({reset_port} == 1'b{active});",
        '  assert(!started || !trigger);',
        'end', 'endmodule', '',
    ])


def run_stage(yosys, script, output, timeout, stem):
    command = [yosys, '-s', script]
    try:
        completed = subprocess.run(command, cwd=output, text=True, capture_output=True, timeout=timeout)
    except subprocess.TimeoutExpired as error:
        stdout = error.stdout or b''
        stderr = error.stderr or b''
        if isinstance(stdout, bytes):
            stdout = stdout.decode(errors='replace')
        if isinstance(stderr, bytes):
            stderr = stderr.decode(errors='replace')
        (output / f'{stem}.log').write_text(stdout + stderr)
        raise
    log = completed.stdout + completed.stderr
    (output / f'{stem}.log').write_text(log)
    return completed.returncode, log


def verify(golden, revised, top, clock, reset, active, output, timeout=30, maxsteps=8, yosys=None):
    if min(timeout, maxsteps) < 1 or active not in (0, 1):
        raise ValueError('Invalid proof settings')
    for name in (top, clock, reset):
        identifier(name)
    golden = golden.resolve(strict=True)
    revised = revised.resolve(strict=True)
    output = output.resolve()
    output.mkdir(parents=True, exist_ok=True)
    if (output / 'result.json').exists():
        raise ValueError('Use a new output directory to preserve prior proof evidence')
    yosys = yosys or shutil.which('yosys') or str(PINNED_YOSYS)
    started = time.monotonic()
    result = {'status': 'hold', 'equivalent': None, 'counterexample': False,
              'runner_sha256': hashlib.sha256(Path(__file__).read_bytes()).hexdigest(),
              'top': top, 'clock': clock, 'reset': reset, 'reset_active': active,
              'golden_sha256': hashlib.sha256(golden.read_bytes()).hexdigest(),
              'revised_sha256': hashlib.sha256(revised.read_bytes()).hexdigest(),
              'contract': 'single_rising_edge_clock; synchronous reset on first edge; independent arbitrary defined states for uninitialized registers; RTL initialization retained; arbitrary later reset and inputs; default parameters',
              'max_induction_steps': maxsteps}
    try:
        version = subprocess.run([yosys, '-V'], text=True, capture_output=True, check=True, timeout=15)
        result['tool_version'] = version.stdout.strip()
        (output / 'prepare.ys').write_text(preparation(golden, revised, top))
        code, log = run_stage(yosys, 'prepare.ys', output, timeout, 'prepare')
        if code != 0:
            raise ValueError('Frontend/elaboration failed; see prepare.log')
        for side in ('gold', 'gate'):
            design = json.loads((output / f'{side}.json').read_text())['modules'][top]
            validate_state(design, clock)
        module = json.loads((output / 'miter.json').read_text())['modules']['miter']
        (output / 'contract.sv').write_text(contract_wrapper(module, clock, reset, active))
        proof = '\n'.join([
            'read_verilog -formal -sv miter.v contract.sv',
            'prep -flatten -top sec_contract', 'opt; chformal -lower; check -assert',
            f'sat -seq 2 -tempinduct -maxsteps {maxsteps} -set-assumes -set-def-inputs '
            '-set-init-def -prove-asserts -verify -show-ports -dump_json witness.json', '',
        ])
        (output / 'proof.ys').write_text(proof)
        code, log = run_stage(yosys, 'proof.ys', output, timeout, 'proof')
        proved = code == 0 and 'Induction step proven: SUCCESS!' in log
        # A failed induction step is inconclusive. Only a failed reset-aware
        # base case with a dumped concrete trace establishes inequivalence.
        counterexample = ('model found for base case' in log.lower()
                          and (output / 'witness.json').is_file())
        result.update(returncode=code, counterexample=counterexample,
                      equivalent=True if proved else False if counterexample else None,
                      status='equivalent' if proved else 'non_equivalent' if counterexample else 'hold')
    except (ValueError, OSError, subprocess.SubprocessError) as error:
        result['error'] = str(error)
    result['elapsed_seconds'] = round(time.monotonic() - started, 3)
    result['artifact_sha256'] = {
        name: hashlib.sha256((output / name).read_bytes()).hexdigest()
        for name in ('prepare.ys', 'gold.json', 'gate.json', 'miter.json', 'miter.v', 'contract.sv', 'proof.ys')
        if (output / name).exists()
    }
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
    parser.add_argument('--maxsteps', type=int, default=8)
    parser.add_argument('--yosys')
    args = parser.parse_args()
    result = verify(args.golden, args.revised, args.top, args.clock, args.reset,
                    args.reset_active, args.output, args.timeout, args.maxsteps, args.yosys)
    print(json.dumps(result, indent=2))
    return 0 if result['equivalent'] is True else 1 if result['counterexample'] else 2


if __name__ == '__main__':
    raise SystemExit(main())
