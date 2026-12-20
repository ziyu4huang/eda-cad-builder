"""Lower only original scalar tri-buffers already proved enabled by constants.

No enable/input/reset constraint is added. The exact installed simulation-cell
definition is techmapped, then its complete graph must match removal of each
constant-enabled buffer and substitution of its existing input wire/value.
"""

from copy import deepcopy
import hashlib
import json
from pathlib import Path
import re
import shutil
import subprocess

PROFILE = 'constant_enabled_tribuf_reference_defined_v1'
SIMCELLS = Path(__file__).resolve().with_name('constant_enabled_tribuf_simcells.v')
SIMCELLS_SHA256 = '63918d5fd356ffcda0780eccfa4304a9888603a5266bbc1c812bf5a9bdd65b3c'


def require(value, message):
    if not value:
        raise ValueError(message)


def sha(path):
    return hashlib.sha256(Path(path).read_bytes()).hexdigest()


def review_sources(sources, top, ports):
    """Reject explicit Z and multiple physical source drivers before lowering.

    The current frontend can represent source Z as JSON X. That conversion
    cannot establish this narrow method's no-Z precondition, so original
    numeric tokens and source driver scopes are checked independently first.
    """
    import pyslang as sv
    require(isinstance(ports, dict), 'A complete frozen original interface is required')
    outputs = {name for name, port in ports.items() if port['direction'] == 'output'}
    for path in sources.values():
        data = Path(path).read_bytes()
        tree = sv.syntax.SyntaxTree.fromText(data.decode('utf-8'))
        require(not any(item.isError() for item in tree.diagnostics), 'Complete submitted source must parse')
        drivers = {name: set() for name in outputs}

        def text(node):
            span = node.sourceRange
            return data[span.start.offset:span.end.offset].decode('utf-8').strip()

        def inspect(node):
            kind = str(node.kind).rsplit('.', 1)[-1]
            if str(node.kind).startswith('TokenKind.'):
                if kind in ('IntegerLiteral', 'UnbasedUnsizedLiteral'):
                    require(not any(value in node.rawText.lower() for value in ('z', '?')),
                            'Explicit source Z or numeric wildcard literals are held')
                return
            if kind not in ('PrimitiveInstantiation', 'AssignmentExpression', 'NonblockingAssignmentExpression'):
                return
            ancestor = node.parent
            process = None
            while ancestor is not None:
                parent_kind = str(ancestor.kind).rsplit('.', 1)[-1]
                if parent_kind in ('AlwaysBlock', 'ContinuousAssign', 'InitialBlock'):
                    process = (parent_kind, ancestor.sourceRange.start.offset)
                if parent_kind == 'ModuleDeclaration':
                    if ancestor.header.name.valueText != top:
                        return
                    break
                ancestor = ancestor.parent
            if ancestor is None:
                return
            if kind == 'PrimitiveInstantiation':
                for instance in [item for item in node.instances if hasattr(item, 'connections')]:
                    connections = [item.expr for item in instance.connections if hasattr(item, 'expr')]
                    require(connections and connections[0] is not None, 'Primitive output scope must be explicit')
                    target = text(connections[0])
                    if target in outputs:
                        drivers[target].add(('primitive', instance.sourceRange.start.offset))
            elif process is not None:
                target = text(node.left)
                match = re.fullmatch(r'([A-Za-z_$][\w$]*)(?:\s*\[[^\]]+\])*', target)
                if match and match.group(1) in outputs:
                    drivers[match.group(1)].add(process)

        tree.root.visit(inspect)
        require(all(len(values) <= 1 for values in drivers.values()),
                'Multiple original physical output drivers are held before compiler optimization')


def review(model):
    require(not model.get('processes'), 'Processes require the original complete lowering first')
    require(not any(model.get('attributes', {}).get(key) in (1, '1') for key in ('blackbox', 'whitebox')),
            'No black-box source behavior may be replaced')
    drivers = {}

    def bits(values):
        require(all(type(bit) is int or bit in ('0', '1', 'x') for bit in values),
                'Z or unsupported signal values are outside this explicit method')

    def drive(values):
        for bit in values:
            if type(bit) is int:
                drivers[bit] = drivers.get(bit, 0) + 1

    for port in model['ports'].values():
        require(port['direction'] in ('input', 'output'), 'Bidirectional boundaries are held')
        bits(port['bits'])
        if port['direction'] == 'input':
            drive(port['bits'])
    for net in model.get('netnames', {}).values():
        bits(net['bits'])
        require('init' not in net.get('attributes', {}), 'No original initialized state may be removed')
    aliases = {}
    removed = []
    for name, cell in model['cells'].items():
        kind = cell['type']
        require(not any(word in kind.lower() for word in ('ff', 'latch', 'mem')),
                'Only original stateless models are covered')
        require(kind.startswith('$'), 'Unlowered custom cells are held')
        require(kind == '$_TBUF_' or 'tribuf' not in kind.lower(),
                'Other tri-state primitives require a separate method')
        for port, values in cell['connections'].items():
            bits(values)
            require(cell['port_directions'].get(port) in ('input', 'output'),
                    'Unknown or bidirectional cell port direction is held')
            if cell['port_directions'][port] == 'output':
                drive(values)
        if kind == '$_TBUF_':
            require(cell['parameters'] == {} and cell['port_directions'] == {'A': 'input', 'E': 'input', 'Y': 'output'},
                    'Only the original scalar positive-enable primitive is covered')
            require(set(cell['connections']) == {'A', 'E', 'Y'}
                    and all(len(values) == 1 for values in cell['connections'].values()),
                    'Malformed or vector tri-buffer is held')
            require(cell['connections']['E'] == ['1'],
                    'Only already-constant enabled drivers may become ordinary buffers')
            target, source = cell['connections']['Y'][0], cell['connections']['A'][0]
            require(type(target) is int, 'A primitive must drive an ordinary original wire')
            aliases[target] = source
            removed.append(name)
    require(all(count == 1 for count in drivers.values()), 'Multiple source drivers are held')

    def resolve(bit):
        seen = set()
        while bit in aliases:
            require(bit not in seen, 'Cyclic buffer aliases are held')
            seen.add(bit)
            bit = aliases[bit]
        return bit

    for bit in aliases:
        resolve(bit)
    expected = deepcopy(model)
    expected['cells'] = {name: cell for name, cell in expected['cells'].items() if name not in removed}
    for port in expected['ports'].values():
        port['bits'] = [resolve(bit) for bit in port['bits']]
    for net in expected.get('netnames', {}).values():
        net['bits'] = [resolve(bit) for bit in net['bits']]
    for cell in expected['cells'].values():
        cell['connections'] = {name: [resolve(bit) for bit in values]
                               for name, values in cell['connections'].items()}
    return expected, {'removed_cell_names': removed,
                      'wire_aliases': {str(key): resolve(key) for key in aliases},
                      'all_removed_enables_original_literal1': True,
                      'input_or_reset_assumptions_added': []}


def canonical(model):
    """Compare complete graphs modulo JSON's arbitrary integer wire numbering."""
    result = deepcopy(model)
    mapping = {}

    def bit(value):
        if type(value) is not int:
            return value
        if value not in mapping:
            mapping[value] = len(mapping)
        return mapping[value]

    for name in result['ports']:
        result['ports'][name]['bits'] = [bit(value) for value in result['ports'][name]['bits']]
    for name in sorted(result.get('netnames', {})):
        result['netnames'][name]['bits'] = [bit(value) for value in result['netnames'][name]['bits']]
    for name in sorted(result['cells']):
        cell = result['cells'][name]
        for port in sorted(cell['connections']):
            cell['connections'][port] = [bit(value) for value in cell['connections'][port]]
    return result


def lower(model, output, yosys, timeout):
    expected, receipt = review(model)
    require(sha(SIMCELLS) == SIMCELLS_SHA256, 'Pinned current primitive truth definition changed')
    executable = shutil.which(str(yosys))
    require(executable is not None and Path(executable).is_file(), 'A real compiler executable is required')
    output = Path(output)
    output.mkdir(parents=True, exist_ok=False)
    original = {'modules': {'source': model}}
    (output / 'original.json').write_text(json.dumps(original, indent=2) + '\n')
    script = ('read_json original.json\n'
              f'techmap -map {json.dumps(str(SIMCELLS))} t:$_TBUF_\n'
              'opt_expr -keepdc; opt_clean; check -assert\n'
              'write_json normalized.json\n')
    (output / 'lower.ys').write_text(script)
    command = [str(Path(executable).resolve()), '-s', 'lower.ys']
    (output / 'lower.command.json').write_text(json.dumps(command, indent=2) + '\n')
    result = subprocess.run(command, cwd=output, stdout=subprocess.PIPE, stderr=subprocess.STDOUT, timeout=timeout)
    (output / 'lower.log').write_bytes(result.stdout)
    require(result.returncode == 0, 'Exact primitive expansion did not complete')
    modules = json.loads((output / 'normalized.json').read_text())['modules']
    require(set(modules) == {'source'}, 'Normalized hierarchy changed')
    normalized = modules['source']
    require(canonical(normalized) == canonical(expected),
            'Full readback differs from only constant-enabled buffer wire substitution')
    receipt.update(profile=PROFILE, simcells_sha256=SIMCELLS_SHA256,
                   yosys_executable=str(Path(executable).resolve()), yosys_sha256=sha(executable),
                   original_model_sha256=sha(output / 'original.json'),
                   normalized_model_sha256=sha(output / 'normalized.json'),
                   full_graph_and_all_output_readback_validated=True)
    (output / 'receipt.json').write_text(json.dumps(receipt, indent=2) + '\n')
    return normalized
