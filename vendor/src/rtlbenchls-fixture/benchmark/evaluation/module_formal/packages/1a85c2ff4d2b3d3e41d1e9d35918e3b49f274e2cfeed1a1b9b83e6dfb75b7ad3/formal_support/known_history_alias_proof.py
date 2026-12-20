"""Prove startup and unbounded aliases in the intact raw event model."""

from copy import deepcopy
import hashlib
import json


def digest(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def prove_alias_invariant(model, receipt, top, folder, support, *, yosys, timeout):
    folder.mkdir()
    if not receipt['removed']:
        raise ValueError('The pilot must exercise actual known-history aliases')
    exposed = deepcopy(model)
    reserved = {'review_kept', 'review_removed', 'review_all_state'}
    if reserved & (set(exposed['ports']) | set(exposed['netnames'])):
        raise ValueError('Reserved alias-proof port collision')
    kept = [bit for item in receipt['removed'] for bit in item['kept_bits']]
    removed = [bit for item in receipt['removed'] for bit in item['removed_bits']]
    states = [bit for cell in exposed['cells'].values() if cell['type'] == '$ff'
              for bit in cell['connections']['Q']]
    exposed['ports']['review_kept'] = {'direction': 'output', 'bits': kept}
    exposed['ports']['review_removed'] = {'direction': 'output', 'bits': removed}
    exposed['ports']['review_all_state'] = {'direction': 'output', 'bits': states}
    (folder / 'raw_exposed.json').write_text(json.dumps({'modules': {top: exposed}}, indent=2) + '\n')
    declarations = []
    connections = []
    for index, (name, port) in enumerate(model['ports'].items()):
        support.identifier(name)
        if port['direction'] == 'input':
            declarations.append(f'input wire [{len(port["bits"])-1}:0] input_{index}')
            connections.append(f'.{name}(input_{index})')
        elif port['direction'] != 'output':
            raise ValueError('Bidirectional event models need a different proof contract')
    connections.extend(['.review_kept(kept)', '.review_removed(removed)', '.review_all_state(all_state)'])
    lines = [
        'module alias_monitor(' + ', '.join([*declarations, 'output wire alias_property']) + ');',
        f'wire [{len(kept)-1}:0] kept, removed;',
        f'wire [{len(states)-1}:0] all_state;',
        top + ' dut(' + ', '.join(connections) + ');',
        "assign alias_property = (kept === removed) && !((^all_state) === 1'bx);",
        'endmodule', '',
    ]
    (folder / 'alias_monitor.sv').write_text('\n'.join(lines))
    setup = '\n'.join([
        'read_json raw_exposed.json', 'read_verilog -formal -sv alias_monitor.sv',
        'hierarchy -check -top alias_monitor',
        'proc -noopt; flatten; opt_expr -keepdc; opt_clean; chformal -lower; check -assert', '',
    ])
    stages = {
        'initial': 'sat -seq 1 -set-def-inputs -set-init-def -show-ports -dump_json initial_witness.json',
        'startup': 'sat -seq 2 -set-def-inputs -set-init-def -prove alias_property 1 -verify -show-ports -dump_json alias_startup_witness.json',
        'alias_induction': 'sat -seq 2 -tempinduct -maxsteps 2 -set-def-inputs -set-init-def -prove alias_property 1 -verify -show-ports',
    }
    evidence = {}
    for name, command in stages.items():
        (folder / (name + '.ys')).write_text(setup + command + '\n')
        code, log = support.run_stage(yosys, name + '.ys', folder, timeout, name)
        marker = {
            'initial': 'SAT solving finished - model found:',
            'startup': 'SAT proof finished - no model found: SUCCESS!',
            'alias_induction': 'Induction step proven: SUCCESS!',
        }[name]
        passed = code == 0 and marker in log
        if name == 'initial':
            passed = passed and (folder / 'initial_witness.json').is_file()
        evidence[name] = {'passed': passed, 'returncode': code}
        if not passed:
            raise ValueError('The intact raw event-model alias proof failed: ' + name)
    result = {
        'raw_model_sha256': receipt['original_model_sha256'],
        'normalization_receipt_sha256': digest(folder.parent / 'normalization.json'),
        'alias_invariant_proven': True, 'all_raw_state_defined_proven': True,
        'startup_alias_and_state_defined_proven': True,
        'initial_domain_nonempty': True, 'reset_assumptions': [], 'clock_constraints': [],
        'stages': evidence,
    }
    (folder / 'result.json').write_text(json.dumps(result, indent=2) + '\n')
    return result
