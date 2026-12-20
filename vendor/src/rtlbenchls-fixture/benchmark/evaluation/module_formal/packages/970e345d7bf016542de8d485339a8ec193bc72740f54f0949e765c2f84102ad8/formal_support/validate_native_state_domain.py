#!/usr/bin/env python3
"""Require the native no-reset route to use the checked state domain.

The native reset-X mapping must not treat an initializer added or removed by a
submission as a don't-care refinement. Such domains need an explicit review;
both routes retain complete named-state correspondence for unknown bits.
"""

import argparse
import hashlib
import json
from pathlib import Path
import re

import run_state_correspondence_sec as state


def validate(folder, golden, revised, top, clock):
    modules = [json.loads((folder / side / 'design.json').read_text())['modules'][top]
               for side in ('golden', 'revised')]
    for module in modules:
        state.validate_clock(module, clock)
    if state.interface(modules[0]) != state.interface(modules[1]):
        raise ValueError('Native state-domain interface differs')
    exposed = [state.exposed_state(module) for module in modules]
    prefix = ''
    helper = '__qualification_reference_' + hashlib.sha256(golden.read_bytes()).hexdigest()[:16]
    if re.search(r'\bmodule\s+' + re.escape(helper) + r'\b', revised.read_text()):
        prefix = 'original.'
    pairs = state.mapping(exposed[0][0], exposed[1][0], exposed[0][1], exposed[1][1], prefix)
    initial = [state.initialization(module) for module in modules]
    for left, right in pairs:
        left_known = exposed[0][1][left] in initial[0]
        right_known = exposed[1][1][right] in initial[1]
        if left_known != right_known:
            raise ValueError('Added or removed RTL initialization needs an explicit shared-domain review')
    return {'named_state_bits': len(pairs), 'initialization_masks_match': True}


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--initial-state', type=Path, required=True)
    parser.add_argument('--golden', type=Path, required=True)
    parser.add_argument('--revised', type=Path, required=True)
    parser.add_argument('--top', required=True)
    parser.add_argument('--clock', required=True)
    args = parser.parse_args()
    print(json.dumps(validate(args.initial_state, args.golden, args.revised, args.top, args.clock)))


if __name__ == '__main__':
    main()
