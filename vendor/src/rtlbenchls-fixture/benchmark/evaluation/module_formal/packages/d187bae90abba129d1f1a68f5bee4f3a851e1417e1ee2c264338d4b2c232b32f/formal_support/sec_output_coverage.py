"""Check native SEC proof labels against resolved packed output coordinates."""

from itertools import product
import re


def ranges(text):
    matches = list(re.finditer(r'\[(-?\d+)(?::(-?\d+))?\]', text))
    if ''.join(match.group(0) for match in matches) != text:
        raise ValueError('Malformed packed output coordinates')
    result = []
    for match in matches:
        first = int(match.group(1))
        last = int(match.group(2)) if match.group(2) is not None else first
        result.append(set(range(min(first, last), max(first, last) + 1)))
    return result


def complete_output_coverage(raw, log, ports, dimensions):
    if raw.get('mode') != 'sec' or not raw.get('proof_completed'):
        raise ValueError('Completed SEC proof required for output coverage')
    outputs = {name: port for name, port in ports.items() if port['direction'] == 'output'}
    domains = {}
    expected = {}
    for name, port in outputs.items():
        if name not in dimensions:
            raise ValueError('Resolved output dimensions are required')
        axes = ranges(dimensions[name])
        coordinates = set(product(*axes)) if axes else {()}
        if len(coordinates) != len(port['bits']):
            raise ValueError('Packed output dimensions differ from elaborated width')
        domains[name] = axes
        expected[name] = coordinates
    covered = {name: set() for name in outputs}
    labels = re.findall(r'The property "<embedded>::([^"\n]+)" was proven', log)
    for label in labels:
        name = label.split('[', 1)[0]
        if name not in outputs:
            continue
        selection = ranges(label[len(name):])
        axes = domains[name]
        if len(selection) > len(axes):
            raise ValueError('Native proof label has extra packed dimensions')
        for selected, allowed in zip(selection, axes):
            if not selected.issubset(allowed):
                raise ValueError('Native proof label exceeds declared output bounds')
        selection += axes[len(selection):]
        covered[name].update(product(*selection) if selection else [()])
    missing = {name: len(expected[name] - covered[name]) for name in outputs
               if expected[name] != covered[name]}
    if missing:
        raise ValueError('SEC output coverage incomplete: ' + str(missing))
    return {'all_outputs_proven': True, 'output_ports': len(outputs),
            'output_bits': sum(len(coordinates) for coordinates in expected.values()),
            'coverage_revision': 'resolved_packed_coordinates_v1'}
