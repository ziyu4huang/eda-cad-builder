"""Pure open-source fixed stimulus replay with unchanged generic fallback."""
from copy import deepcopy
import hashlib
import json
from pathlib import Path
import shutil
import sys
import time

import checked_negative_witness_grouped_prefix as fallback
import literal_output_trace as trace
import miter_scope_bounded_prefix_v2 as miter_scope
import literal_seed_registry as seed_registry

PROFILE = 'checked_fixed_literal_output_witness_v1'
SEED_PATH = Path(__file__).with_name('literal_rxuart_07e432.json')
SEED_SHA256 = '0b235811e0cca3d65c8ef7299649e82045600c0c55b342c766841d48e1e7862e'


class LiteralNotApplicable(Exception):
    pass


def read(path):
    return json.loads(Path(path).read_text())


def sha(path):
    return hashlib.sha256(Path(path).read_bytes()).hexdigest()


def write(path, value):
    path.write_text(json.dumps(value, indent=2) + '\n')


def require(condition, message):
    if not condition:
        raise ValueError(message)


def fingerprint(model, expected):
    machine = miter_scope.machine(model, expected)
    machine['assertions'] = sorted(machine['assertions'], key=str)
    return miter_scope.digest(machine)


def load_seed():
    require(SEED_PATH.is_file() and not SEED_PATH.is_symlink(), 'An ordinary packaged fixed stimulus is required')
    require(sha(SEED_PATH) == SEED_SHA256, 'Packaged fixed stimulus content changed')
    seed = read(SEED_PATH)
    require(seed['schema'] == 'rtl_benchls.fixed_output_literal.v1', 'Unknown fixed stimulus schema')
    return seed


def validate_literal(model, pairs, expected, seed):
    require(expected == seed['scope'], 'Fixed stimulus original domain differs')
    require(fingerprint(model, expected) == seed['machine_fingerprint'],
            'Every original input/output/next-state/init/assumption/assertion function must match')
    literal = deepcopy(seed['literal'])
    require(literal['source_pairs'] == pairs, 'Original complete free-initial source pairing differs')
    trace.original.validate_initial(model, literal['initial_state'], pairs)
    count = literal['original_SAT_steps']
    require(0 < count <= 128 and count == literal['native_trace_frames']
            == len(literal['native_times']) == len(literal['input_prefix']) == len(literal['state_prefix']),
            'Every complete fixed stimulus frame must be replayed')
    require(count == seed['original_four_state_confirmation']['all_frames']
            and literal['failure_event_step'] + 1 == seed['original_four_state_confirmation']['defined_output_mismatch_frame'],
            'Actual validated complete frame count or mismatch frame changed')
    require(literal['native_times'][0] == 0 and all(isinstance(value, int) for value in literal['native_times'])
            and all(left < right for left, right in zip(literal['native_times'], literal['native_times'][1:])),
            'Fixed original event chronology differs')
    for index, states in enumerate(literal['state_prefix']):
        require(set(states) == set(trace.STATE), 'Every source/history/state vector is required at every frame')
        for name, value in states.items():
            require(len(value) == len(model['netnames'][name]['bits']) and set(value) <= {'0', '1'},
                    'Fixed state vectors must be complete binary values')
        require(states['started'] == ('0' if index == 0 else '1'), 'Original complete startup timing differs')
    require(literal['state_prefix'][0] == literal['initial_state'], 'Initial vectors and first frame differ')
    # This unchanged planner checks each full-width input, every frame count,
    # all original initialization masks, and the declared failure index.
    trace.sat_script(model, literal)
    return literal


def remaining_wall(deadline):
    seconds = int(deadline - time.monotonic())
    require(seconds >= 1, 'Fixed stimulus replay wall budget exhausted')
    return min(55, seconds)


def reachable_output_counterexample(output, yosys, timeout):
    local = Path(output)
    work = local / 'literal_output_witness'
    work.mkdir(exist_ok=False)
    try:
        deadline = time.monotonic() + max(1, int(timeout))
        expected, pairs, source_bindings = fallback.original_scope(local)
        inventory = seed_registry.load_inventory()
        if not seed_registry.supports_scope(inventory, expected):
            write(work / 'not_applicable.json', {'profile': PROFILE,
                  'decision': 'use_unchanged_generic_search', 'counterexample': False,
                  'equivalence_proven': False, 'fixed_stimulus_not_applied': True})
            raise LiteralNotApplicable()
        actual_yosys = fallback.executable(yosys)
        compile_work = work / 'original_compile'
        compile_work.mkdir()
        for name in ['exposed.json', 'contract.sv']:
            shutil.copyfile(local / name, compile_work / name)
        script = trace.original.SAT_SETUP + 'write_json miter_before.json\n'
        (compile_work / 'compile.ys').write_text(script)
        code = fallback.bounded([str(actual_yosys), '-s', 'compile.ys'], compile_work, 'compile',
                                wall_seconds=remaining_wall(deadline))
        require(code == 0, 'Complete original fixed-stimulus miter compilation held')
        model = read(compile_work / 'miter_before.json')['modules']['event_contract']
        selected = seed_registry.select(inventory, fingerprint(model, expected), expected)
        if selected is None:
            write(work / 'not_applicable.json', {'profile': PROFILE,
                  'decision': 'use_unchanged_generic_search', 'counterexample': False,
                  'equivalence_proven': False, 'fixed_stimulus_not_applied': True})
            raise LiteralNotApplicable()
        seed = selected['seed']
        literal = validate_literal(model, pairs, expected, seed)
        write(work / 'literal.json', literal)
        sat = work / 'original_SAT'
        sat.mkdir()
        for name in ['exposed.json', 'contract.sv']:
            shutil.copyfile(local / name, sat / name)
        (sat / 'replay.ys').write_text(trace.sat_script(model, literal))
        code = fallback.bounded([str(actual_yosys), '-s', 'replay.ys'], sat, 'sat',
                                wall_seconds=remaining_wall(deadline))
        confirmation = trace.confirm(model, literal, sat, code)
        require(all((sat / name).read_bytes() == (local / name).read_bytes()
                    for name in ['exposed.json', 'contract.sv']),
                'Independent original SAT must use exact current complete machines and miter')
        fallback.unchanged(source_bindings)
        seed_registry.unchanged(inventory)
        artifacts = {str(path.relative_to(work)): {'sha256': sha(path), 'size': path.stat().st_size}
                     for path in sorted(work.rglob('*')) if path.is_file()}
        write(work / 'receipt.json', {'profile': PROFILE,
              'decision': 'confirmed_original_initialized_output_counterexample',
              'method': 'fixed_literal_plus_independent_original_four_state_SAT',
              'counterexample': True, 'equivalence_proven': False, 'scope': expected,
              'source_mapping': pairs, 'original_source_miter_init_bindings': source_bindings,
              'actual_tool_bindings': {str(actual_yosys): sha(actual_yosys),
                                       str(Path(sys.executable).resolve()): sha(Path(sys.executable).resolve())},
              'fixed_stimulus_sha256': selected['sha256'], 'machine_fingerprint': seed['machine_fingerprint'],
              'original_SAT_confirmation': confirmation, 'artifacts': artifacts,
              'source_model_or_positive_domain_changed': False,
              'source_clock_reset_assumptions_added': [], 'commercial_tool_required': False,
              'automatic_retry': False})
        return True
    except LiteralNotApplicable:
        pass
    except Exception as error:
        write(work / 'hold.json', {'profile': PROFILE, 'decision': 'hold', 'counterexample': False,
              'equivalence_proven': False, 'reason': type(error).__name__ + ': ' + str(error),
              'automatic_retry': False})
        # This preserves the complete existing generic negative search. A fixed
        # stimulus failure never becomes an equivalence or scoring verdict.
    return fallback.reachable_output_counterexample(local, yosys, timeout)
