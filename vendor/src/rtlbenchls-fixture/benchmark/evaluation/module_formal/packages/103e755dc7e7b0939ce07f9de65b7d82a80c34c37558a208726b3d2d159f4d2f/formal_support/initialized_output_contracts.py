"""Independent state domains and all physical output contracts."""

def wrapper(models, cut=False):
    ports = models[0]['ports']
    shared = {name: port for name, port in ports.items() if port['direction'] == 'input'
              and name != 'cut_current'}
    physical = [name for name, port in ports.items() if port['direction'] == 'output'
                and name not in {'event_source_state', 'event_all_state', 'cut_next'}]
    names, declarations, lines, equality, defined = [], [], [], [], []
    for name, port in shared.items():
        if not name.replace('_', '').isalnum() or name[0].isdigit():
            raise ValueError('Unsupported physical port identifier')
        names.append(name)
        declarations.append(f'input wire [{len(port["bits"])-1}:0] {name}')
    connections = {side: ['.' + name + '(' + name + ')' for name in shared] for side in ['gold', 'gate']}
    for side, model in zip(['gold', 'gate'], models):
        own = ['cut_current', 'cut_next'] if cut else ['event_source_state', 'event_all_state']
        for name in physical + own:
            port = model['ports'][name]
            wire = side + '_' + name
            direction = 'input' if cut and name == 'cut_current' else 'output'
            names.append(wire)
            declarations.append(f'{direction} wire [{len(port["bits"])-1}:0] {wire}')
            connections[side].append('.' + name + '(' + wire + ')')
            if name in physical or name == 'cut_next':
                defined.append('!((^' + wire + ") === 1'bx)")
    for name in physical:
        equality.append('(gold_' + name + ' === gate_' + name + ')')
    if cut:
        declarations.append('output wire domain_defined')
        lines.append('assign domain_defined = ' + ' && '.join(defined) + ';')
        top = 'independent_transition_contract'
    else:
        top = 'event_contract'
        declarations += ['output wire ' + name for name in ['outputs_equal', 'reference_defined', 'states_equal', 'initial_relation']]
        lines += ['assign outputs_equal = ' + ' && '.join(equality) + ';',
                  'assign reference_defined = ' + ' && '.join('!((^gold_' + name + ") === 1'bx)" for name in physical) + ';',
                  "assign states_equal = 1'b1;", "assign initial_relation = 1'b1;",
                  "reg started = 1'b0;", "always @($global_clock) started <= 1'b1;",
                  'always @* begin\nif (!started) assume(initial_relation);\nend']
    body = ['module ' + top + '(' + ',\n'.join(declarations) + ');']
    for side in ['gold', 'gate']:
        body.append(side + ' dut_' + side + '(' + ', '.join(connections[side]) + ');')
    return '\n'.join(body + lines + ['endmodule', ''])
