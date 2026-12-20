"""Check graph identity after pruning assertion monitors ignored by SAT.

Yosys JSON writers can renumber wire identifiers. Derive a bijection from the
unchanged port positions and named cell outputs, then compare every surviving
cell and all FF initialization. No consumed driver, FF or assumption may vanish.
"""
from copy import deepcopy


def require(condition, message):
    if not condition:
        raise ValueError(message)


def compare(before, after):
    require(set(before['ports']) == set(after['ports']), 'A declared port changed')
    require(set(after['cells']) <= set(before['cells']), 'A new cell appeared')
    forward, inverse = {}, {}

    def bind(left, right):
        if isinstance(left, int) and isinstance(right, int):
            require(forward.get(left, right) == right, 'A wire identity split')
            require(inverse.get(right, left) == left, 'Distinct wire identities merged')
            forward[left] = right
            inverse[right] = left
        else:
            require(type(left) is type(right) and left == right, 'A literal value changed')

    for name, original in before['ports'].items():
        current = after['ports'][name]
        require({k: v for k, v in original.items() if k != 'bits'}
                == {k: v for k, v in current.items() if k != 'bits'}, 'Port metadata changed')
        require(len(original['bits']) == len(current['bits']), 'Port width changed')
        for left, right in zip(original['bits'], current['bits']):
            bind(left, right)
    for name, current in after['cells'].items():
        original = before['cells'][name]
        require({k: v for k, v in original.items() if k != 'connections'}
                == {k: v for k, v in current.items() if k != 'connections'},
                'A surviving cell definition changed')
        require(set(original['connections']) == set(current['connections']), 'Cell ports changed')
        for port, direction in original.get('port_directions', {}).items():
            require(len(original['connections'][port]) == len(current['connections'][port]),
                    'Cell connection width changed')
            if direction == 'output':
                for left, right in zip(original['connections'][port], current['connections'][port]):
                    bind(left, right)
    require(all(cell['type'] != '$assert' for cell in after['cells'].values()),
            'Assertion monitors remain in this projection')
    protected = {name for name, cell in before['cells'].items()
                 if cell['type'] in {'$ff', '$assume'}}
    require(protected <= set(after['cells']), 'A state cell or assumption was removed')
    for name, current in after['cells'].items():
        original = before['cells'][name]
        translated = deepcopy(original)
        for port, bits in original['connections'].items():
            for bit in bits:
                require(not isinstance(bit, int) or bit in forward,
                        'A surviving connection lacks a complete wire correspondence')
            translated['connections'][port] = [forward[bit] if isinstance(bit, int) else bit
                                               for bit in bits]
        require(translated == current, 'A surviving cell connection changed')
    original_consumed = {bit for name in after['cells']
        for port, direction in before['cells'][name].get('port_directions', {}).items()
        if direction == 'input' for bit in before['cells'][name]['connections'][port]
        if isinstance(bit, int)}
    original_consumed.update(bit for port in before['ports'].values() for bit in port['bits']
                             if isinstance(bit, int))
    removed_drivers = {bit for name, cell in before['cells'].items() if name not in after['cells']
        for port, direction in cell.get('port_directions', {}).items() if direction == 'output'
        for bit in cell['connections'][port] if isinstance(bit, int)}
    require(not removed_drivers.intersection(original_consumed), 'A consumed driver was removed')

    def initialization(model):
        known = {}
        for net in model['netnames'].values():
            initial = net.get('attributes', {}).get('init')
            if initial is None:
                continue
            require(isinstance(initial, str) and len(initial) == len(net['bits']),
                    'An initialization width is malformed')
            for bit, value in zip(net['bits'], reversed(initial)):
                require(value in '01xz', 'An initialization value is malformed')
                if value not in '01':
                    continue
                require(isinstance(bit, int), 'Initialization assigned to a literal')
                require(known.get(bit, value) == value, 'Conflicting initialization aliases')
                known[bit] = value
        return known

    old_initial, new_initial = initialization(before), initialization(after)
    require(set(old_initial) <= set(forward), 'An initialized wire lost its correspondence')
    require({forward[bit]: value for bit, value in old_initial.items()} == new_initial,
            'A complete initialization mask or value changed')
    return {'phase': 'complete', 'before_cells': len(before['cells']),
            'after_cells': len(after['cells']), 'wire_bijection_bits': len(forward),
            'all_FFs_and_assumptions_retained': len(protected),
            'known_initial_bits_preserved': len(old_initial),
            'remaining_graph_identical_under_wire_renumbering': True,
            'no_consumed_driver_removed': True}
