"""Preserve plain-latch behavior while defining only unobservable inactive D."""
from copy import deepcopy
import hashlib
import json
from pathlib import Path
import re

import run_reset_sec as support

SCHEMA = 'rtl_benchls.plain_latch_inactive_D_normalization.v1'


def read(path):
    return json.loads(Path(path).read_text())


def sha(path):
    return hashlib.sha256(Path(path).read_bytes()).hexdigest()


def require(value, message):
    if not value:
        raise ValueError(message)


def integer(value):
    return int(value, 2) if isinstance(value, str) else int(value)


def latch_cells(module):
    cells = [(name, cell) for name, cell in module['cells'].items() if cell['type'] == '$dlatch']
    require(cells, 'No plain latch in this separately reviewed normalization')
    require(not any(any(tag in cell['type'].lower() for tag in ['ff', 'latch', 'mem'])
                    and cell['type'] != '$dlatch' for cell in module['cells'].values()),
            'First latch scope excludes mixed, asynchronous or memory storage')
    return cells


def cone_inputs(module, bits):
    drivers = {}
    for cell in module['cells'].values():
        if cell['type'] == '$dlatch':
            continue
        inputs = [bit for name, values in cell['connections'].items()
                  if cell['port_directions'][name] == 'input' for bit in values]
        for name, values in cell['connections'].items():
            if cell['port_directions'][name] == 'output':
                for bit in values:
                    require(bit not in drivers, 'Multiple original combinational drivers require separate review')
                    drivers[bit] = inputs
    visited, pending = set(), list(bits)
    while pending:
        bit = pending.pop()
        if bit in visited:
            continue
        visited.add(bit)
        pending.extend(drivers.get(bit, []))
    return visited


def prove_enables(document, top, folder, yosys, timeout):
    module = document['modules'][top]
    cells = latch_cells(module)
    qbits = [bit for _, cell in cells for bit in cell['connections']['Q']]
    require(len(qbits) == len(set(qbits)), 'Every original latch bit needs unique storage')
    enables = [cell['connections']['EN'][0] for _, cell in cells]
    require(not set(qbits).intersection(cone_inputs(module, enables)),
            'Enable depending on latch-visible state needs a separate unknown-domain review')
    # This first scope rejects all transparent feedback, rather than invent a
    # fixed point. Cross-latch acyclic data paths remain eligible.
    dependencies = {}
    for name, cell in cells:
        dependencies[name] = {other for other, source in cells
                              if set(source['connections']['Q']).intersection(
                                  cone_inputs(module, cell['connections']['D']))}
    def visit(name, active, done):
        require(name not in active, 'Transparent latch feedback/cycle needs separate settling semantics')
        if name in done:
            return
        for previous in dependencies[name]:
            visit(previous, active | {name}, done)
        done.add(name)
    done = set()
    for name in dependencies:
        visit(name, set(), done)
    guard = deepcopy(module)
    for name, _ in cells:
        del guard['cells'][name]
    require(not {'__latch_state_probe', '__latch_enable_probe'}.intersection(set(guard['ports']) | set(guard['netnames'])),
            'Reserved latch enable-proof identifier collision')
    guard['ports']['__latch_state_probe'] = {'direction': 'input', 'bits': qbits}
    guard['ports']['__latch_enable_probe'] = {'direction': 'output', 'bits': enables}
    folder.mkdir()
    (folder / 'original_enable_cut.json').write_text(json.dumps({'modules': {'enable_source': guard}}, indent=2)+'\n')
    ports, wires, connections = [], [], []
    aliases = {}
    for index, (name, port) in enumerate(guard['ports'].items()):
        # JSON stores an escaped Verilog identifier without its leading slash.
        # Always escape original port names; use fresh scalar/vector aliases in
        # this independent wrapper so punctuation and keywords cannot collide.
        require(isinstance(name, str) and name and all(33 <= ord(char) <= 126 for char in name),
                'Original enable-proof port name must be a printable Verilog identifier')
        alias = '__enable_port_' + str(index)
        aliases[name] = alias
        identifier = chr(92) + name + ' '
        width = len(port['bits'])
        if port['direction'] == 'input':
            ports.append(f'input wire [{width-1}:0] {alias}')
        elif port['direction'] == 'output':
            wires.append(f'wire [{width-1}:0] {alias};')
        else:
            raise ValueError('Bidirectional latch interfaces need separate semantics')
        connections.append(f'.{identifier}({alias})')
    text = 'module enable_guard('+', '.join(ports+['output wire enable_defined'])+');\n'
    text += '\n'.join(wires)+'\nenable_source dut('+', '.join(connections)+');\n'
    text += "assign enable_defined = !((^" + aliases['__latch_enable_probe'] + ") === 1'bx);\nendmodule\n"
    (folder / 'enable_guard.sv').write_text(text)
    script = '\n'.join(['read_json original_enable_cut.json', 'read_verilog -formal -sv enable_guard.sv',
        'hierarchy -check -top enable_guard', 'proc -noopt; flatten; opt_expr -keepdc; opt_clean; check -assert',
        'sat -enable_undef -set-def-inputs -prove enable_defined 1 -verify -show-ports -dump_json enable_witness.json', ''])
    (folder / 'enable.ys').write_text(script)
    code, log = support.run_stage(yosys, 'enable.ys', folder, timeout, 'enable')
    require(code == 0 and 'SAT proof finished - no model found: SUCCESS!' in log,
            'Original latch EN is not proven defined for all original defined inputs; no assumption added')
    receipt = {'phase':'complete','all_original_enables_proven_defined':True,'input_or_state_assumptions_added':[],
        'latch_Q_dependency_in_enable_cone':False,'transparent_feedback_cycles':False,
        'original_enable_cut_sha256':sha(folder/'original_enable_cut.json'),
        'script_sha256':sha(folder/'enable.ys'),'log_sha256':sha(folder/'enable.log')}
    (folder / 'result.json').write_text(json.dumps(receipt,indent=2)+'\n')
    return receipt


def validate_transform(original, normalized, top, changes):
    require(set(original) == set(normalized), 'Original complete source document membership changed')
    before, after = original['modules'][top], normalized['modules'][top]
    for name, module in original['modules'].items():
        if name != top:
            require(normalized['modules'][name] == module, 'An unrelated original module changed')
    require({key: value for key, value in before.items() if key not in ['cells','netnames']}
            == {key: value for key, value in after.items() if key not in ['cells','netnames']},
            'Original ports, attributes, parameters or other source scope changed')
    expected = deepcopy(before)
    names = {name for name, _ in latch_cells(before)}
    require(len(changes) == len(names) and {item['cell'] for item in changes} == names,
            'Exactly every original plain latch must be represented once')
    original_bits = {bit for cell in before['cells'].values() for values in cell['connections'].values()
                     for bit in values if isinstance(bit, int)}
    original_bits.update(bit for net in before['netnames'].values() for bit in net['bits'] if isinstance(bit, int))
    added_bits = [bit for item in changes for bit in item['new_D']]
    require(len(added_bits) == len(set(added_bits)) and all(type(bit) is int for bit in added_bits)
            and not original_bits.intersection(added_bits), 'New inactive-D wires must be distinct and fresh')
    for item in changes:
        require(len(item['new_D']) == item['width'], 'Inactive-D width changed')
        original_cell = before['cells'][item['cell']]
        require(original_cell['connections']['Q'] == item['original_Q']
                and original_cell['connections']['EN'] == item['original_EN']
                and original_cell['connections']['D'] == item['original_D']
                and integer(original_cell['parameters']['WIDTH']) == item['width']
                and integer(original_cell['parameters']['EN_POLARITY']) == item['EN_POLARITY'],
                'Original latch bit, width, polarity or port identity changed')
        width, polarity = item['width'], item['EN_POLARITY']
        require(item['mux'] not in expected['cells'] and item['mux'] not in expected['netnames'],
                'New inactive-data name collides with original source')
        expected['cells'][item['cell']]['connections']['D'] = item['new_D']
        expected['cells'][item['mux']] = {'hide_name':1,'type':'$mux','parameters':{'WIDTH':format(width,'032b')},
            'attributes':{},'port_directions':{'A':'input','B':'input','S':'input','Y':'output'},
            'connections':{'A':['0']*width if polarity else item['original_D'],
                           'B':item['original_D'] if polarity else ['0']*width,
                           'S':item['original_EN'],'Y':item['new_D']}}
        expected['netnames'][item['mux']] = {'hide_name':1,'bits':item['new_D'],'attributes':{}}
    require(after == expected, 'Normalization changed more than exact inactive-D mux additions/edges')
    require(set(original['modules']) == set(normalized['modules']), 'Source module graph membership changed')
    return True


def normalize(source_json, top, folder, yosys, timeout):
    document = read(source_json)
    module = document['modules'][top]
    cells = latch_cells(module)
    folder.mkdir()
    original = folder / 'original_source.json'
    original.write_bytes(Path(source_json).read_bytes())
    enable = prove_enables(document, top, folder/'enable_definedness', yosys, timeout)
    result = deepcopy(document)
    target = result['modules'][top]
    integers = [bit for net in target['netnames'].values() for bit in net['bits'] if isinstance(bit,int)]
    integers += [bit for cell in target['cells'].values() for values in cell['connections'].values()
                 for bit in values if isinstance(bit,int)]
    next_bit = max(integers, default=1)+1
    changes = []
    for index, (name, cell) in enumerate(cells):
        width = integer(cell['parameters']['WIDTH'])
        polarity = integer(cell['parameters']['EN_POLARITY'])
        require(polarity in [0,1] and len(cell['connections']['D']) == len(cell['connections']['Q']) == width
                and len(cell['connections']['EN']) == 1, 'Malformed original plain latch width or polarity')
        new_bits = list(range(next_bit,next_bit+width))
        next_bit += width
        mux_name = '__latch_inactive_D_' + str(index)
        require(mux_name not in target['cells'] and mux_name not in target['netnames'], 'Normalization name collision')
        original_d = cell['connections']['D']
        target['cells'][mux_name] = {'hide_name':1,'type':'$mux','parameters':{'WIDTH':format(width,'032b')},
            'attributes':{},'port_directions':{'A':'input','B':'input','S':'input','Y':'output'},
            'connections':{'A':['0']*width if polarity else original_d,
                           'B':original_d if polarity else ['0']*width,
                           'S':cell['connections']['EN'],'Y':new_bits}}
        target['netnames'][mux_name] = {'hide_name':1,'bits':new_bits,'attributes':{}}
        target['cells'][name]['connections']['D'] = new_bits
        changes.append({'cell':name,'type':'$dlatch','width':width,'EN_POLARITY':polarity,
                        'original_D':original_d,'original_EN':cell['connections']['EN'],
                        'original_Q':cell['connections']['Q'],'new_D':new_bits,'mux':mux_name})
    validate_transform(document, result, top, changes)
    path = folder / 'normalized_source.json'
    path.write_text(json.dumps(result,indent=2)+'\n')
    receipt = {'schema':SCHEMA,'phase':'complete','original_source_path':str(source_json),
        'original_source_sha256':sha(source_json),'normalized_source_sha256':sha(path),
        'only_plain_latch_D_edges_and_new_mux_nets_changed':True,'exact_structural_snapshot_check_passed':True,'original_Q_init_ports_and_all_other_cells_unchanged':True,
        'inactive_D_value':'0 only when original proved-defined EN is inactive','active_original_D_retained_exact':True,
        'enable_definedness':enable,'changes':changes,'normalizer_source_sha256':sha(__file__),
        'source_RTL_edited':False,'new_input_or_state_assumptions':[]}
    (folder / 'normalization.json').write_text(json.dumps(receipt,indent=2)+'\n')
    return path
