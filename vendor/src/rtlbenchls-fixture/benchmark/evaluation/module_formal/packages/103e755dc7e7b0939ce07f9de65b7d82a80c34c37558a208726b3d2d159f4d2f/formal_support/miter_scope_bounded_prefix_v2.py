"""Pure structural state/init/transition/property checks, with no solver execution."""
from collections import Counter, deque
import hashlib
import json


def require(value, message):
    if not value:
        raise ValueError(message)


def digest(value):
    return hashlib.sha256(json.dumps(value, sort_keys=True, separators=(',', ':')).encode()).hexdigest()


def initial_values(model):
    values = {}
    for net in model['netnames'].values():
        if 'init' not in net.get('attributes', {}):
            continue
        word = net['attributes']['init']
        require(len(word) == len(net['bits']), 'Exact width initialization mask required')
        for bit, value in zip(net['bits'], reversed(word)):
            if value in '01':
                require(bit not in values or values[bit] == value, 'Conflicting source/history initialization aliases')
                values[bit] = value
    return values


def machine(model, expected):
    initial = initial_values(model)
    basis, aliases = {}, {}
    for side in ('gold', 'gate'):
        for role, count in (('state', expected['source_state_bits']), ('all_state', expected['event_state_bits'])):
            name = side + '_' + role
            bits = model['netnames'][name]['bits']
            require(len(bits) == count and len(set(bits)) == count and all(isinstance(b, int) for b in bits), 'Complete original state alias required: ' + name)
            aliases[name] = tuple(initial.get(bit) for bit in bits)
            if role == 'all_state':
                basis.update({bit: ('state', side, i) for i, bit in enumerate(bits)})
        require(sum(v is not None for v in aliases[side + '_state']) == expected['source_known_initial_bits'], 'Correct original source known/unknown initialization required')
        require(sum(v is not None for v in aliases[side + '_all_state']) == expected['event_known_initial_bits'], 'Exact generated-history known initialization required')
    started = model['netnames']['started']['bits']
    require(len(started) == 1 and initial.get(started[0]) == '0' and started[0] not in basis, 'Only the existing startup marker is initialized to zero')
    basis[started[0]] = ('started',)
    states, kinds = {}, {}
    for cell in model['cells'].values():
        if cell['type'] not in ('$ff', '$anyinit'):
            require(not any(w in cell['type'].lower() for w in ('ff', 'latch', 'mem')), 'Only the retained implicit global-event state is allowed')
            continue
        q, d = cell['connections']['Q'], cell['connections']['D']
        require(len(q) == len(d), 'Malformed retained global-event register')
        for bit, following in zip(q, d):
            require(bit not in states, 'Original event state must be unique')
            states[bit] = following
            kinds[bit] = cell['type']
    require(set(states) == set(basis) and len(states) == 2 * expected['event_state_bits'] + 1,
            'Every original source/history bit and startup marker must remain in the miter')
    require(states[started[0]] == '1', 'Existing startup marker transition must remain constant one')
    primary = {name: (p['direction'], len(p['bits']), p.get('offset', 0), p.get('upto', 0)) for name, p in model['ports'].items()}
    inputs = {bit: ('input', name, i) for name, p in model['ports'].items() if p['direction'] == 'input' for i, bit in enumerate(p['bits'])}
    require(not set(inputs) & set(states), 'Primary inputs cannot become internal state')
    drivers = {}
    for name, cell in model['cells'].items():
        if cell['type'] in ('$ff', '$anyinit'):
            continue
        for port, bits in cell['connections'].items():
            if cell['port_directions'][port] == 'output':
                for i, bit in enumerate(bits):
                    if isinstance(bit, int):
                        require(bit not in drivers, 'Multiply driven combinational miter net')
                        drivers[bit] = (name, port, i)
    values = {bit: digest(value) for bit, value in {**basis, **inputs}.items()}
    def bit_function(bit):
        if isinstance(bit, str):
            return digest(('constant', bit))
        require(bit in values, 'Unreviewed combinational cycle or undriven net')
        return values[bit]
    dependencies, users = {}, {}
    combinational = {name: c for name, c in model['cells'].items() if c['type'] not in ('$ff', '$anyinit')}
    for name, cell in combinational.items():
        required = set()
        for port, bits in cell['connections'].items():
            if cell['port_directions'][port] != 'input':
                continue
            for bit in bits:
                if isinstance(bit, int) and bit not in values:
                    require(bit in drivers, 'Unreviewed undriven combinational miter net')
                    required.add(drivers[bit][0])
        dependencies[name] = required
        for parent in required:
            users.setdefault(parent, set()).add(name)
    pending = deque(sorted(name for name, required in dependencies.items() if not required))
    complete = set()
    while pending:
        name = pending.popleft()
        cell = combinational[name]
        args = {p: tuple(bit_function(b) for b in bits) for p, bits in sorted(cell['connections'].items()) if cell['port_directions'][p] == 'input'}
        function = digest((cell['type'], cell['parameters'], args))
        for port, bits in cell['connections'].items():
            if cell['port_directions'][port] == 'output':
                for index, bit in enumerate(bits):
                    if isinstance(bit, int):
                        require(bit not in basis and bit not in inputs, 'Combinational driver overlaps original state or primary input')
                        values[bit] = digest((function, port, index))
        complete.add(name)
        for child in sorted(users.get(name, ())):
            dependencies[child].remove(name)
            if not dependencies[child]:
                pending.append(child)
    require(complete == set(combinational), 'Unreviewed combinational cycle in the complete original miter')
    outputs = {name: tuple(bit_function(b) for b in p['bits']) for name, p in model['ports'].items() if p['direction'] == 'output'}
    following = {str(basis[bit]): bit_function(value) for bit, value in states.items()}
    assumptions = []
    assertions = []
    for cell in model['cells'].values():
        if cell['type'] in ('$assume', '$assert'):
            item = {p: tuple(bit_function(b) for b in bits) for p, bits in sorted(cell['connections'].items())}
            (assumptions if cell['type'] == '$assume' else assertions).append(item)
    require(len(assumptions) == 1, 'Only original initial-source correspondence assumption may remain')
    return {'ports': primary, 'aliases_initial_values': aliases, 'next_state': following,
            'output_functions': outputs, 'assumptions': sorted(assumptions, key=str),
            'assertions': assertions, 'state_bits': len(states),
            'unknown_initial_bits': sum(bit not in initial for bit in states),
            'known_initial_bits': len(initial),
            'unknown_state_kinds': Counter(kinds[b] for b in states if b not in initial),
            'known_state_kinds': Counter(kinds[b] for b in states if b in initial)}


def validate(before, after, expected):
    def ports(model):
        return {n: (p['direction'], len(p['bits']), p.get('offset', 0), p.get('upto', 0)) for n, p in model['ports'].items()}
    require(ports(before) == ports(after), 'Scout changed original full primary interface')
    old_initial, new_initial = initial_values(before), initial_values(after)
    for name in ('gold_state', 'gate_state', 'gold_all_state', 'gate_all_state', 'started'):
        require(tuple(old_initial.get(b) for b in before['netnames'][name]['bits'])
                == tuple(new_initial.get(b) for b in after['netnames'][name]['bits']),
                'Scout changed original known reset value or arbitrary source/history initial mask: ' + name)
    assertions = [c for c in after['cells'].values() if c['type'] == '$assert']
    require(len(assertions) == 1 and assertions[0]['connections']['A'] == after['ports']['outputs_equal']['bits']
            and assertions[0]['connections']['EN'] == ['1'], 'Scout must use only the original unconditional output-equality property')
    old, new = machine(before, expected), machine(after, expected)
    for key in ('ports', 'aliases_initial_values', 'next_state', 'output_functions', 'assumptions',
                'state_bits', 'unknown_initial_bits', 'known_initial_bits'):
        require(old[key] == new[key], 'Scout must preserve exact entire original miter semantics: ' + key)
    require(dict(new['unknown_state_kinds']) == ({'$anyinit': 2 * (expected['source_state_bits'] - expected['source_known_initial_bits'])} if expected['source_state_bits'] != expected['source_known_initial_bits'] else {}),
            'Every original arbitrary source initialization must remain tracked, never zeroed')
    require(new['known_state_kinds'] == {'$ff': 2 * expected['event_known_initial_bits'] + 1},
            'All original known source/history reset values and startup initialization must remain exact')
    require(len(new['assertions']) == 1, 'Scout must test observable outputs only, not arbitrary cut or internal state mismatches')
    sole = next(c for c in after['cells'].values() if c['type'] == '$assert')
    require(sole['connections']['A'] == after['ports']['outputs_equal']['bits']
            and sole['connections']['EN'] == ['1'], 'Only the original unconditional outputs_equal goal is permitted')
    return {'complete_initial_masks_preserved': True, 'all_arbitrary_source_initial_values_retained': True,
            'all_inputs_outputs_and_next_state_functions_unchanged': True,
            'original_initial_correspondence_assumption_unchanged': True,
            'single_observable_output_assertion': True,
            'total_state_bits': new['state_bits'], 'known_initial_bits': new['known_initial_bits'],
            'unknown_initial_bits': new['unknown_initial_bits'], 'proof_credit': 0}
