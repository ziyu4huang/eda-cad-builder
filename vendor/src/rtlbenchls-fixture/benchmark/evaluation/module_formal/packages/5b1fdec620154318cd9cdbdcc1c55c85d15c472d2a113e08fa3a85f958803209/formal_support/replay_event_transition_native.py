#!/usr/bin/env python3
"""Native event replay with an explicit, bitwise four-state mux bridge.

The local complete-transition proof remains mandatory. Native replay additionally
checks the intact initialized event machines with JasperGold. Both routes share
the source/event frontend; this is not independent parsing of the source RTL.
"""

from copy import deepcopy
from pathlib import Path

import replay_unconstrained_event_native as native
import run_event_transition_sec as transition
import run_unconstrained_event_sec as event


PROPERTY = native.PROPERTY
script = native.script
classify = native.classify


def bitwise_mux_bridge(design):
    design = deepcopy(design)
    translated = {}
    for side, module in design['modules'].items():
        count = 0
        for name, cell in list(module['cells'].items()):
            if cell['type'] != '$bwmux':
                continue
            connections = cell['connections']
            if set(connections) != {'A', 'B', 'S', 'Y'}:
                raise ValueError('Unexpected bitwise mux interface')
            width = len(connections['Y'])
            if width < 1 or any(len(bits) != width for bits in connections.values()):
                raise ValueError('Bitwise mux dimensions differ')
            for index in range(width):
                identity = f'__native_bitwise_mux_{count}_{index}'
                if identity in module['cells']:
                    raise ValueError('Native bitwise mux identifier collision')
                module['cells'][identity] = {
                    'hide_name': 1, 'type': '$mux',
                    'parameters': {'WIDTH': format(1, '032b')},
                    'attributes': deepcopy(cell.get('attributes', {})),
                    'port_directions': {'A': 'input', 'B': 'input', 'S': 'input', 'Y': 'output'},
                    'connections': {port: [bits[index]] for port, bits in connections.items()},
                }
            del module['cells'][name]
            count += 1
        translated[side] = count
    return design, translated


def prepare(local, output, yosys, timeout):
    local, output = Path(local), Path(output)
    receipt = event.read(local / 'result.json')
    if receipt.get('profile') != transition.PROFILE or not receipt.get('initial_correspondence_proven'):
        raise ValueError('A complete initialized event correspondence is required')
    if receipt.get('status') not in ('equivalent', 'non_equivalent'):
        raise ValueError('Local complete-transition/reachable-counterexample checks are incomplete')
    output.mkdir(parents=True, exist_ok=False)
    bridge = output / 'bridge_input'
    bridge.mkdir()
    design, translated = bitwise_mux_bridge(event.read(local / 'exposed.json'))
    event.write(bridge / 'exposed.json', design)
    (bridge / 'result.json').write_bytes((local / 'result.json').read_bytes())
    (bridge / 'contract.sv').write_bytes((local / 'contract.sv').read_bytes())
    result = native.prepare(bridge, output / 'model', yosys, timeout)
    result.update(
        profile=transition.PROFILE, local_result_sha256=event.digest(local / 'result.json'),
        bridge_runner_sha256=event.digest(__file__),
        original_event_model_sha256=event.digest(local / 'exposed.json'),
        bridged_event_model_sha256=event.digest(bridge / 'exposed.json'),
        bitwise_mux_cells_translated=translated,
    )
    # Keep the usual model paths for the portable commercial adapter.
    for name in ('combined.v', 'initial_values.txt'):
        (output / name).write_bytes((output / 'model' / name).read_bytes())
    event.write(output / 'preparation.json', result)
    return result
