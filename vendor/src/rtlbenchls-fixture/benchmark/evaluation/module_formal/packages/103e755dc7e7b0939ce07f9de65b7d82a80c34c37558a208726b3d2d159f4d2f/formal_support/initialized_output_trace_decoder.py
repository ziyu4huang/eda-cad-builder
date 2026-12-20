"""Decode every declared input/output endpoint of a complete SAT witness.

Yosys also lists internal initialization-only rows. Those are not time-series
ports; complete FF INIT is checked independently against model bit vectors.
"""


def require(value, message):
    if not value:
        raise ValueError(message)


def decode(document, frames, ports):
    rows = [row for row in document['signal'] if isinstance(row, dict) and row.get('name')]
    require(len(rows) == len({row['name'] for row in rows}), 'Duplicate SAT signal names')
    selected = {row['name']: row for row in rows if row['name'] in ports}
    require(set(selected) == set(ports), 'Every declared input/output endpoint is required')
    values = {}
    for name, row in selected.items():
        wave = row['wave']
        require(len(wave) == frames + 1 and wave[0] == '4', 'Wrong complete port waveform length or prefix')
        data = row.get('data', [])
        require(not data or data[0] == '', 'Malformed port waveform initialization placeholder')
        value, cursor, result = None, 1, []
        for token in wave[1:]:
            if token == '=':
                require(cursor < len(data), 'Missing bus waveform value')
                value = data[cursor]
                cursor += 1
            elif token in '01':
                value = token
            else:
                require(token == '.' and value is not None, 'Undefined port waveform value')
            require(isinstance(value, str) and len(value) == len(ports[name]['bits'])
                    and set(value) <= {'0', '1'}, 'A full binary value for every port bit is required')
            result.append(value)
        require(not data or cursor == len(data), 'Unconsumed port waveform data')
        values[name] = result
    return values
