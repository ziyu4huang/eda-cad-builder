#!/usr/bin/env python3
"""Combine explicit startup observations with retained unbounded SEC."""

import argparse
import hashlib
import json
from pathlib import Path
import shutil

import check_sequential_startup as startup
import run_event_sec as event
import run_reset_sec as reset_sec
import run_state_correspondence_sec as no_reset


def verify(golden, revised, top, clock, mode, output, reset=None, active=1,
           yosys=None, timeout=30):
    output = Path(output).resolve()
    if (output / 'result.json').exists():
        raise ValueError('Use a fresh proof directory')
    yosys = yosys or shutil.which('yosys') or str(reset_sec.PINNED_YOSYS)
    if mode == 'state_correspondence_sec':
        retained = no_reset.verify(golden, revised, top, clock, output, yosys=yosys, timeout=timeout)
    elif mode == 'synchronous_sec':
        retained = reset_sec.verify(golden, revised, top, clock, reset, active, output,
                                   yosys=yosys, timeout=timeout)
    elif mode == 'event_sec':
        retained = event.verify(golden, revised, top, clock, reset, active, output,
                                yosys=yosys, timeout=timeout)
    else:
        raise ValueError('Unsupported checked SEC mode')
    (output / 'result.json').rename(output / 'induction_result.json')
    result = {**retained, 'runner_sha256': hashlib.sha256(Path(__file__).read_bytes()).hexdigest(),
              'retained_runner_sha256': retained['runner_sha256'],
              'startup_checker_sha256': hashlib.sha256(Path(startup.__file__).read_bytes()).hexdigest(),
              'startup_checked': False}
    if (output / 'proof.ys').exists():
        base = startup.verify(output, mode, output / 'startup', yosys, timeout)
        result['startup_checked'] = base['startup_checked']
        result['startup_result_sha256'] = hashlib.sha256((output / 'startup/result.json').read_bytes()).hexdigest()
        if base['counterexample']:
            result.update(status='non_equivalent', equivalent=False, counterexample=True)
        elif base['equivalent'] is not True:
            result.update(status='hold', equivalent=None, counterexample=False,
                          hold=base.get('hold', 'Startup observation proof did not qualify'))
        elif retained['equivalent'] is True:
            result.update(status='equivalent', equivalent=True, counterexample=False)
    (output / 'result.json').write_text(json.dumps(result, indent=2) + '\n')
    return result


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--golden', type=Path, required=True)
    parser.add_argument('--revised', type=Path, required=True)
    parser.add_argument('--top', required=True)
    parser.add_argument('--clock', required=True)
    parser.add_argument('--mode', choices=('state_correspondence_sec', 'synchronous_sec', 'event_sec'), required=True)
    parser.add_argument('--reset')
    parser.add_argument('--reset-active', type=int, choices=(0, 1), default=1)
    parser.add_argument('--output', type=Path, required=True)
    parser.add_argument('--yosys')
    parser.add_argument('--timeout', type=int, default=30)
    args = parser.parse_args()
    result = verify(args.golden, args.revised, args.top, args.clock, args.mode, args.output,
                    args.reset, args.reset_active, args.yosys, args.timeout)
    print(json.dumps(result, indent=2))
    return 0 if result['equivalent'] is True else 1 if result['counterexample'] else 2


if __name__ == '__main__':
    raise SystemExit(main())
