from assertion_query_projection_guard import require


def decode(signal, depth):
    wave = signal['wave']
    require(wave.startswith('4') and len(wave) == depth + 1, 'Wrong complete trace length')
    data = signal.get('data', [])
    require(not data or data[0] == '', 'Malformed initial waveform placeholder')
    next_data, values, previous = 1, [], None
    for symbol in wave[1:]:
        if symbol in '01':
            previous = symbol
        elif symbol == '=':
            require(next_data < len(data), 'Missing bus value')
            previous = data[next_data]
            next_data += 1
            require(previous and set(previous) <= {'0', '1'}, 'Nonbinary bus value')
        else:
            require(symbol == '.' and previous is not None, 'Undefined or malformed trace value')
        values.append(previous)
    require(not data or next_data == len(data), 'Unconsumed bus values')
    return values


def validate_trace(witness, depth):
    entries = [row for row in witness['signal'] if isinstance(row, dict) and row.get('name')]
    signals = {row['name']: row for row in entries}
    require(len(signals) == len(entries), 'Duplicate waveform signals')
    needed = {'initial_relation', 'reference_defined', 'outputs_equal', 'clk', 'rst',
              's_axis_tdata', 's_axis_tvalid', 'prescale'}
    require(needed <= set(signals), 'A required original signal is missing')
    values = {name: decode(signals[name], depth) for name in needed}
    require(values['initial_relation'][0] == '1', 'Original initial relation does not hold')
    require(values['reference_defined'] == ['1'] * depth, 'Reference outputs are not defined')
    failed = [index + 1 for index, value in enumerate(values['outputs_equal']) if value == '0']
    require(failed and failed[0] == depth, 'Wrong directed output mismatch')
    expected = {'rst': '0', 's_axis_tdata': '10100101', 's_axis_tvalid': '1',
                'prescale': '0000000000000001'}
    for name, value in expected.items():
        require(values[name] == [value] * depth, 'The concrete transaction input changed: ' + name)
    require(values['clk'] == [str(index % 2) for index in range(depth)],
            'Original event clock history changed')
    return {'first_mismatching_frame': failed[0], 'frames': depth,
            'initial_relation_checked': True, 'reference_defined_at_every_frame': True,
            'all_original_transaction_inputs_checked': True}
