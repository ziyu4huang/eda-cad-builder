"""Map a complete bounded event prefix and confirm it in the original SAT miter."""

import json
from pathlib import Path

import output_witness_trace as original_trace
from miter_scope import require

MAXIMUM_STEPS = 32
DEPTH_SCHEDULE = (3, 8, 16, 32)
STATE_SIGNALS = ('gold_state', 'gate_state', 'gold_all_state', 'gate_all_state', 'started')
validate_initial = original_trace.validate_initial


def vcd_frames(path):
    scope = []
    variables = {}
    root_names = set()
    frames = []
    current = None
    header = True
    for raw in Path(path).read_text().splitlines():
        line = raw.strip()
        if header:
            fields = line.split()
            if line.startswith('$scope '):
                require(len(fields) >= 4, 'Malformed VCD scope')
                scope.append(fields[2].lstrip('\\'))
            elif line.startswith('$upscope '):
                require(scope, 'Unbalanced VCD scope')
                scope.pop()
            elif line.startswith('$var '):
                require(len(fields) >= 6 and fields[3] not in variables,
                        'Every actual VCD variable identifier must be unique')
                width = int(fields[2])
                require(width > 0, 'VCD width must be positive')
                name = tuple(scope + [fields[4].lstrip('\\')])
                variables[fields[3]] = (name, width)
                if len(name) == 2 and name[0] == 'event_contract':
                    require(name[1] not in root_names, 'Duplicate root VCD signal declaration')
                    root_names.add(name[1])
            elif line == '$enddefinitions $end':
                require(not scope and 't' in variables
                        and variables['t'][0] == ('smt_step',),
                        'Original root SMT step declaration and balanced scopes required')
                header = False
            continue
        if not line.startswith('b'):
            continue
        fields = line[1:].split()
        require(len(fields) == 2, 'Malformed actual VCD vector assignment')
        value, identity = fields
        require(identity in variables, 'Undeclared VCD signal identifier')
        if identity == 't':
            require(value and set(value) <= {'0', '1'}, 'Undefined SMT frame index')
            if current is not None:
                require(current['signals'], 'Missing full signals for a preceding SMT frame')
                frames.append(current)
            step = int(value, 2)
            require(step == len(frames), 'SMT event frames must start at zero and be contiguous')
            current = {'smt_step': step, 'signals': {}}
            continue
        if current is None:
            continue
        name, width = variables[identity]
        if len(name) == 2 and name[0] == 'event_contract':
            require(len(value) == width and set(value) <= {'0', '1'},
                    'Full defined actual root trace values required')
            require(name[1] not in current['signals'], 'Duplicate root signal value in one event frame')
            current['signals'][name[1]] = value
    require(not header, 'Complete VCD header required')
    if current is not None and current['signals']:
        frames.append(current)
    require(frames, 'Complete initialized SMT trace required')
    return frames


def validate_pairs(model, source_pairs):
    gold = model['netnames']['gold_state']['bits']
    gate = model['netnames']['gate_state']['bits']
    require(len(source_pairs) == len(gold) == len(gate),
            'Every original source state bit needs its original paired initialization')
    require(all(isinstance(pair, (list, tuple)) and len(pair) == 2
                and all(type(index) is int for index in pair) for pair in source_pairs),
            'Malformed original source state pairing')
    require(sorted(pair[0] for pair in source_pairs) == list(range(len(gold)))
            and sorted(pair[1] for pair in source_pairs) == list(range(len(gate))),
            'Original source state pairing must be complete and bijective')


def validate_candidate(model, candidate):
    required = {'source_pairs', 'initial_state', 'input_prefix', 'failure_smt_step',
                'failure_original_SAT_step', 'original_SAT_steps', 'requested_smt_steps',
                'independent_original_SAT_replay_required'}
    require(set(candidate) == required, 'Unexpected bounded witness contract fields')
    validate_pairs(model, candidate['source_pairs'])
    require(set(candidate['initial_state']) == set(STATE_SIGNALS),
            'Every original source/history/startup value must be bound')
    validate_initial(model, candidate['initial_state'], candidate['source_pairs'])
    frames = candidate['input_prefix']
    bound = candidate['requested_smt_steps']
    require(type(bound) is int and bound in DEPTH_SCHEDULE and bound <= MAXIMUM_STEPS,
            'Only the bounded generic event-depth schedule is supported')
    require(isinstance(frames, list) and 0 < len(frames) <= bound,
            'Complete original initialized input prefix required')
    require(type(candidate['original_SAT_steps']) is int
            and candidate['original_SAT_steps'] == len(frames),
            'Independent original SAT must replay the entire actual prefix')
    failure = candidate['failure_smt_step']
    require(type(failure) is int and 0 <= failure < len(frames)
            and type(candidate['failure_original_SAT_step']) is int
            and candidate['failure_original_SAT_step'] == failure + 1,
            'Exact SMT-zero-based to original-SAT-one-based frame binding required')
    require(candidate['independent_original_SAT_replay_required'] is True,
            'Independent original initialized SAT replay cannot be omitted')
    primary = {name: len(port['bits']) for name, port in model['ports'].items()
               if port['direction'] == 'input'}
    for frame in frames:
        require(isinstance(frame, dict) and set(frame) == set(primary),
                'Every original primary input must appear at every event frame')
        require(all(isinstance(frame[name], str) and len(frame[name]) == width
                    and set(frame[name]) <= {'0', '1'} for name, width in primary.items()),
                'Each original input prefix value must be complete and concrete')
    return primary


def map_candidate(model, source_pairs, vcd, requested_steps):
    require(type(requested_steps) is int and requested_steps in DEPTH_SCHEDULE,
            'Exact generic requested SMT bound required')
    frames = vcd_frames(vcd)
    require(0 < len(frames) <= requested_steps <= MAXIMUM_STEPS,
            'Actual trace cannot exceed its queried bounded prefix')
    primary = {name: len(port['bits']) for name, port in model['ports'].items()
               if port['direction'] == 'input'}
    required = set(primary) | set(STATE_SIGNALS) | {'outputs_equal', 'initial_relation'}
    for frame in frames:
        require(required <= set(frame['signals']),
                'Actual solver trace omits complete source/init/input/output data')
        for name in STATE_SIGNALS:
            require(len(frame['signals'][name]) == len(model['netnames'][name]['bits']),
                    'Actual state/history vector width differs from original model')
        require(frame['signals']['outputs_equal'] in ('0', '1')
                and frame['signals']['initial_relation'] in ('0', '1'),
                'Original miter properties must be concrete scalar values')
    initial = {name: frames[0]['signals'][name] for name in STATE_SIGNALS}
    require(frames[0]['signals']['initial_relation'] == '1'
            and all(frame['signals']['started'] == '1' for frame in frames[1:]),
            'Original startup/source correspondence differs')
    failure = next((frame['smt_step'] for frame in frames
                    if frame['signals']['outputs_equal'] == '0'), None)
    require(failure is not None, 'A state-only mismatch cannot establish an output counterexample')
    candidate = {'source_pairs': source_pairs, 'initial_state': initial,
                 'input_prefix': [{name: frame['signals'][name] for name in sorted(primary)}
                                  for frame in frames],
                 'failure_smt_step': failure, 'failure_original_SAT_step': failure + 1,
                 'original_SAT_steps': len(frames), 'requested_smt_steps': requested_steps,
                 'independent_original_SAT_replay_required': True}
    validate_candidate(model, candidate)
    return candidate


def sat_script(model, candidate):
    validate_candidate(model, candidate)
    text = (f"sat -seq {candidate['original_SAT_steps']} -set-assumes -set-def-inputs "
            '-set-init-def -prove outputs_equal 1 -verify -show-ports '
            '-dump_json original_output_witness.json')
    for side in ('gold', 'gate'):
        value = candidate['initial_state'][side + '_all_state']
        text += f" -set-at 1 dut_{side}.event_all_state {len(value)}'b{value}"
    for index, frame in enumerate(candidate['input_prefix'], 1):
        for name, value in sorted(frame.items()):
            text += f" -set-at {index} {name} {len(value)}'b{value}"
    text += f" -set-at {candidate['failure_original_SAT_step']} outputs_equal 0"
    for name in STATE_SIGNALS:
        text += ' -show ' + name
    return original_trace.SAT_SETUP + text + '\n'


def confirm_sat(model, candidate, work, code):
    primary = validate_candidate(model, candidate)
    work = Path(work)
    require(code == 1 and 'SAT proof finished - model found: FAIL!' in (work / 'sat.log').read_text(),
            'Independent initialized original four-state SAT must confirm an actual output counterexample')
    require((work / 'replay.ys').read_text() == sat_script(model, candidate),
            'Independent original SAT must use the entire exact mapped prefix')
    witness = original_trace.waves(json.loads((work / 'original_output_witness.json').read_text()))
    required = set(primary) | set(STATE_SIGNALS) | {'outputs_equal', 'reference_defined', 'initial_relation'}
    require(required <= set(witness), 'Independent original SAT witness omits required original signals')
    require(all(len(witness[name]) == candidate['original_SAT_steps'] + 1 for name in required),
            'Independent original SAT witness must cover the entire aligned original prefix')
    index = candidate['failure_original_SAT_step']
    require(witness['outputs_equal'][index] == '0' and witness['reference_defined'][index] == '1'
            and witness['initial_relation'][1] == '1',
            'Defined original output mismatch and original initialized domain required')
    for name, value in candidate['initial_state'].items():
        require(witness[name][1] == value, 'Original SAT initial-state/frame alignment differs')
    for index, frame in enumerate(candidate['input_prefix'], 1):
        for name, value in frame.items():
            require(witness[name][index] == value, 'Original SAT input/frame binding differs')
    return {'original_initialized_output_counterexample_confirmed': True,
            'independent_original_four_state_SAT': True,
            'original_SAT_step': candidate['failure_original_SAT_step'],
            'entire_original_SAT_prefix_steps': candidate['original_SAT_steps'],
            'requested_smt_steps': candidate['requested_smt_steps'],
            'witness_sha256': original_trace.sha(work / 'original_output_witness.json'),
            'solver_log_sha256': original_trace.sha(work / 'sat.log')}
