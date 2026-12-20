"""Pure original-Yosys replay planning; this module never launches tools."""
from pathlib import Path

import output_witness_trace as original

STATE = ('gold_state', 'gate_state', 'gold_all_state', 'gate_all_state', 'started')
MAXIMUM_NATIVE_FRAMES = 128


def require(value, message):
    if not value:
        raise ValueError(message)


def candidate(model, source_pairs, frames):
    primary = {name: len(port['bits']) for name, port in model['ports'].items() if port['direction'] == 'input'}
    required = set(primary) | set(STATE) | {'outputs_equal', 'initial_relation', 'reference_defined'}
    require(0 < len(frames) <= MAXIMUM_NATIVE_FRAMES, 'Native trace exceeds reviewed complete-frame bound')
    for frame in frames:
        require(required <= set(frame['signals']), 'Full original input/state/property trace missing')
        for name in required:
            width = primary.get(name, len(model['netnames'][name]['bits']))
            value = frame['signals'][name]
            require(len(value) == width and set(value) <= {'0', '1'}, 'Native value differs in width or is unknown')
    initial = {name: frames[0]['signals'][name] for name in STATE}
    original.validate_initial(model, initial, source_pairs)
    require(frames[0]['signals']['initial_relation'] == '1', 'Original paired free-initial domain differs')
    require(all(frame['signals']['started'] == '1' for frame in frames[1:]), 'Original startup timing differs')
    failure = next((index for index, frame in enumerate(frames) if frame['signals']['outputs_equal'] == '0'), None)
    require(failure is not None, 'A state-only difference is not a primary-output counterexample')
    require(frames[failure]['signals']['reference_defined'] == '1', 'Undefined reference output is not a witness')
    return {'source_pairs': source_pairs, 'initial_state': initial,
            'input_prefix': [{name: frame['signals'][name] for name in sorted(primary)} for frame in frames],
            'state_prefix': [{name: frame['signals'][name] for name in STATE} for frame in frames],
            'native_times': [frame['native_time'] for frame in frames],
            'native_trace_frames': len(frames),
            'failure_event_step': failure, 'original_SAT_steps': len(frames),
            'negative_only': True, 'native_verdict_is_not_verification_credit': True}


def sat_script(model, value):
    original.validate_initial(model, value['initial_state'], value['source_pairs'])
    count = value['original_SAT_steps']
    require(0 < count <= MAXIMUM_NATIVE_FRAMES
            and count == value['native_trace_frames'] == len(value['native_times'])
            == len(value['input_prefix']) == len(value['state_prefix']),
            'Every actual exported native frame must be replayed')
    primary = {name: len(port['bits']) for name, port in model['ports'].items() if port['direction'] == 'input'}
    text = (f'sat -seq {count} -set-assumes -set-def-inputs -set-init-def '
            '-prove outputs_equal 1 -verify -show-ports -dump_json original_output_witness.json')
    for side in ('gold', 'gate'):
        bits = value['initial_state'][side + '_all_state']
        text += f" -set-at 1 dut_{side}.event_all_state {len(bits)}'b{bits}"
    for index, frame in enumerate(value['input_prefix'], 1):
        require(set(frame) == set(primary), 'A late original input or clock was omitted')
        for name, bits in sorted(frame.items()):
            require(len(bits) == primary[name] and set(bits) <= {'0', '1'}, 'Original literal input is not complete')
            text += f" -set-at {index} {name} {len(bits)}'b{bits}"
    require(0 <= value['failure_event_step'] < count, 'Native failure frame moved outside the complete trace')
    text += f" -set-at {value['failure_event_step'] + 1} outputs_equal 0"
    for name in STATE:
        text += ' -show ' + name
    return original.SAT_SETUP + text + '\n'


def confirm(model, value, work, code):
    import json
    work = Path(work)
    require(code == 1 and 'SAT proof finished - model found: FAIL!' in (work / 'sat.log').read_text(),
            'Native verdict alone is insufficient; original four-state SAT must produce a model')
    require((work / 'replay.ys').read_text() == sat_script(model, value), 'Replay did not bind the entire exact native prefix')
    waves = original.waves(json.loads((work / 'original_output_witness.json').read_text()))
    count = value['original_SAT_steps']
    failure = value['failure_event_step'] + 1
    require(waves['outputs_equal'][failure] == '0' and waves['reference_defined'][failure] == '1',
            'Actual defined primary-output mismatch is required')
    for index, (inputs, states) in enumerate(zip(value['input_prefix'], value['state_prefix']), 1):
        for name, expected in {**inputs, **states}.items():
            require(len(waves[name]) == count + 1 and waves[name][index] == expected,
                    'Original full state/input/event-clock alignment differs from native trace')
    return {'original_four_state_SAT_confirmed': True, 'entire_native_frames_replayed': count,
            'first_failure_event_step': value['failure_event_step'], 'negative_only': True,
            'equivalence_credit': False}
