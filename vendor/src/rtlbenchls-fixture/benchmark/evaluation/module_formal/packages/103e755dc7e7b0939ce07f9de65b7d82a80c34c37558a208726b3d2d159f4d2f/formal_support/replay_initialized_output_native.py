"""Replay an intact, fully initialized physical-output counterexample natively.

Each machine has its own complete initial valuation and state dimension. This
profile establishes no state correspondence: its sole failing property compares
all physical outputs of the two intact machines. The original native emitter,
INIT readback checks, Tcl and classifier remain in use.
"""

from copy import deepcopy
from pathlib import Path

from initialized_output_contracts import wrapper
from initialized_output_trace_decoder import decode
import replay_event_transition_native as bridge
import replay_unconstrained_event_native as native
import run_event_transition_sec as transition
import run_state_correspondence_sec as named_state
import run_unconstrained_event_sec as event


PROFILE = 'fully_initialized_intact_output_counterexample_v1'
PROPERTY = native.PROPERTY
script = native.script
classify = native.classify
DEPTHS = (3, 9, 17, 33)


def require(condition, message):
    if not condition:
        raise ValueError(message)


def single_model(path):
    models = event.read(path)['modules']
    require(len(models) == 1, 'One complete original source/event model is required')
    return next(iter(models.values()))


def known_domain(model, bits, label):
    initial = named_state.initialization(model)
    require(set(initial) == set(bits), label + ' must retain a known INIT value for every FF bit')
    return initial


def check_witness(local, receipt, models, event_bits, event_initial, sources):
    attempts = receipt.get('attempts', [])
    require(0 < len(attempts) <= len(DEPTHS), 'A completed intact output search is required')
    require([trial['depth'] for trial in attempts] == list(DEPTHS[:len(attempts)]),
            'Initialized output search depths are missing or reordered')
    require(all(not trial.get('counterexample') and trial.get('returncode') == 0
                for trial in attempts[:-1]), 'Earlier initialized search prefixes did not complete')
    require(attempts[-1].get('counterexample') is True and attempts[-1].get('returncode') == 1,
            'A normal failing output proof is required for native counterexample replay')
    checked = []
    for trial in attempts:
        depth = trial['depth']
        label = 'outputs_' + str(depth)
        stimulus = ''.join('-set-at 1 ' + name + ' 0 ' for name in ('clk', 'rst')
                           if name in sources[0]['ports']
                           and sources[0]['ports'][name]['direction'] == 'input')
        query = (
            'read_json exposed.json\nread_verilog -formal -sv contract.sv\n'
            'hierarchy -check -top event_contract\n'
            'proc -noopt; flatten; opt_expr -keepdc; opt_clean; chformal -lower; check -assert\n'
            f'write_json {label}_model.json\n'
            f'sat -seq {depth} -set-assumes -set-def-inputs -set-init-def '
            + stimulus +
            f'-prove outputs_equal 1 -verify -show-ports -dump_json {label}_witness.json\n'
        )
        require((local / (label + '.ys')).read_text() == query,
                'The intact initialized physical-output query changed')
        text = (local / (label + '.log')).read_text(errors='replace')
        actual = event.read(local / (label + '_model.json'))['modules']['event_contract']
        actual_bits = transition.state_bits(actual)
        initial = known_domain(actual, actual_bits, 'Actual flattened SAT model')
        require(len(actual_bits) == sum(len(bits) for bits in event_bits) + 1,
                'The intact output SAT model omitted or duplicated an initialized FF')
        for side, bits, values in zip(('gold', 'gate'), event_bits, event_initial):
            port = actual['ports'][side + '_event_all_state']['bits']
            require(len(port) == len(bits)
                    and [initial[bit] for bit in port] == [values[bit] for bit in bits],
                    'The actual output SAT model changed an original event INIT value')
        if trial.get('counterexample'):
            require('SAT proof finished - model found: FAIL!' in text
                    and 'ERROR: Called with -verify and proof did fail!' in text,
                    'The intact output counterexample did not terminate normally')
            values = decode(event.read(local / (label + '_witness.json')), depth, actual['ports'])
            require(values['reference_defined'] == values['initial_relation'] == ['1'] * depth,
                    'The actual witness must retain the defined initialized reference domain')
            physical = [name for name, port in sources[0]['ports'].items()
                        if port['direction'] == 'output']
            equality = [all(values['gold_' + name][index] == values['gate_' + name][index]
                            for name in physical) for index in range(depth)]
            require(not all(equality)
                    and values['outputs_equal'] == ['1' if equal else '0' for equal in equality],
                    'The actual property must compare every physical output bit')
            require(receipt.get('first_mismatching_frame') == equality.index(False) + 1,
                    'The checked physical-output counterexample frame changed')
            for side, bits, initial_values in zip(('gold', 'gate'), event_bits, event_initial):
                require(values[side + '_event_all_state'][0]
                        == ''.join(initial_values[bit] for bit in reversed(bits)),
                        'The output counterexample changed an original FF INIT value')
            checked.append(local / (label + '_witness.json'))
        else:
            require('SAT proof finished - no model found: SUCCESS!' in text,
                    'An earlier initialized output prefix is inconclusive')
        checked.extend(local / (label + suffix) for suffix in ('.ys', '.log', '_model.json'))
    return checked


def validate_local(local):
    local = Path(local)
    receipt = event.read(local / 'result.json')
    required = (
        'counterexample', 'initial_domain_nonempty',
        'unique_initial_valuation_per_original_machine_verified',
        'independent_complete_defined_output_and_next_state_domains_proven',
        'all_original_FF_INIT_preserved',
    )
    require(receipt.get('profile') == PROFILE and receipt.get('status') == 'non_equivalent'
            and all(receipt.get(name) is True for name in required),
            'A completed fully initialized physical-output counterexample is required')
    require(receipt.get('source_state_bijection_assumed') is False
            and receipt.get('equivalent') is False
            and not receipt.get('equivalence_proven')
            and not receipt.get('initial_correspondence_proven'),
            'Initialized output replay must not claim a source-state correspondence')
    sources = [single_model(local / side / 'source.json') for side in ('golden', 'revised')]
    for side in ('golden', 'revised'):
        require(receipt.get(side + '_model_sha256') == event.digest(local / side / 'source.json'),
                'The local source model differs from its original proof binding')
    source_bits = [event.source_state(source) for source in sources]
    require(all(0 < len(bits) <= 128 for bits in source_bits)
            and len(source_bits[0]) != len(source_bits[1]),
            'This initialized-output profile requires two reviewed unequal source-state dimensions')
    require(named_state.interface(sources[0]) == named_state.interface(sources[1]),
            'The original physical source interfaces differ')
    for source, bits in zip(sources, source_bits):
        known_domain(source, bits, 'Original source')
    require(receipt.get('source_state_bits_per_side') == [len(bits) for bits in source_bits],
            'The declared independent source-state dimensions differ')
    require(receipt.get('known_source_initial_bits_per_side') == [len(bits) for bits in source_bits]
            and receipt.get('source_state_bits') == len(source_bits[0])
            and receipt.get('source_known_initial_bits') == len(source_bits[0]),
            'The local source INIT count differs from the complete known domain')
    models = [single_model(local / side / 'event.json') for side in ('golden', 'revised')]
    event_bits = [transition.state_bits(model) for model in models]
    initial = [known_domain(model, bits, 'Complete event model')
               for model, bits in zip(models, event_bits)]
    require(receipt.get('event_state_bits_per_side') == [len(bits) for bits in event_bits],
            'The declared independent event-state dimensions differ')
    require(receipt.get('known_event_initial_bits_per_side') == [len(bits) for bits in event_bits],
            'The local event INIT count differs from the complete known domain')
    for source, model, original, complete in zip(sources, models, source_bits, event_bits):
        stored, _ = event.event_storage(source, model, original)
        original_initial = named_state.initialization(source)
        event_initial = named_state.initialization(model)
        require([event_initial[bit] for bit in stored] == [original_initial[bit] for bit in original],
                'Original source INIT values changed in the actual event storage')
        model['attributes'] = {}
        require(not {'event_source_state', 'event_all_state'} & set(model['ports']),
                'An original event model collides with the reserved state interface')
        model['ports']['event_source_state'] = {'direction': 'output', 'bits': stored}
        model['ports']['event_all_state'] = {'direction': 'output', 'bits': complete}
    exposed = {'modules': dict(zip(('gold', 'gate'), models))}
    require(event.read(local / 'exposed.json') == exposed
            and (local / 'contract.sv').read_text() == wrapper(models),
            'The intact original machines or complete physical-output wrapper changed')
    cuts = [transition.cut_models([model, deepcopy(model)], [(i, i) for i in range(len(bits))])[0]
            for model, bits in zip(models, event_bits)]
    require(event.read(local / 'cut.json') == {'modules': dict(zip(('gold', 'gate'), cuts))}
            and (local / 'transition_contract.sv').read_text() == wrapper(cuts, cut=True),
            'The full independent cut-state/next-state/output domains changed')
    definedness_query = (
        'read_json cut.json\nread_verilog -formal -sv transition_contract.sv\n'
        'hierarchy -check -top independent_transition_contract\n'
        'proc -noopt; flatten; opt_expr -keepdc; opt_clean; check -assert\n'
        'sat -set-def-inputs -prove domain_defined 1 -verify -show-ports -dump_json undefined.json\n'
    )
    require((local / 'definedness.ys').read_text() == definedness_query,
            'The complete independent definedness query changed')
    definedness = (local / 'definedness.log').read_text(errors='replace')
    require('SAT proof finished - no model found: SUCCESS!' in definedness
            and '\nERROR:' not in definedness,
            'Complete independent next-state/output definedness is not proved')
    files = [local / name for name in ('result.json', 'exposed.json', 'contract.sv',
                                     'cut.json', 'transition_contract.sv',
                                     'definedness.ys', 'definedness.log')]
    files.extend(local / side / name for side in ('golden', 'revised')
                 for name in ('source.json', 'event.json'))
    files.extend(check_witness(local, receipt, models, event_bits, initial, sources))
    return receipt, exposed, files


def prepare(local, output, yosys, timeout):
    local, output = Path(local), Path(output)
    receipt, exposed, checked = validate_local(local)
    hashes = {str(path): event.digest(path) for path in checked}
    output.mkdir(parents=True, exist_ok=False)
    bridge_input = output / 'bridge_input'
    bridge_input.mkdir()
    converted, counts = bridge.bitwise_mux_bridge(exposed)
    event.write(bridge_input / 'exposed.json', converted)
    for name in ('contract.sv', 'result.json'):
        (bridge_input / name).write_bytes((local / name).read_bytes())
    # The original emitter independently preserves each side's complete INIT
    # vector; the correspondence-only adapter is deliberately not selected.
    result = native.prepare(bridge_input, output / 'model', yosys, timeout)
    require(result['known_initial_bits'] == sum(receipt['event_state_bits_per_side']) + 1,
            'Native emission omitted or duplicated an original initialized FF bit')
    require(result['reset_assumptions'] == result['source_clock_constraints'] == [],
            'Native replay added a source reset or clock assumption')
    for name in ('combined.v', 'initial_values.txt'):
        (output / name).write_bytes((output / 'model' / name).read_bytes())
    require(all(event.digest(Path(path)) == digest for path, digest in hashes.items()),
            'A checked local proof artifact changed during native emission')
    result.update(
        profile=PROFILE,
        local_result_sha256=event.digest(local / 'result.json'),
        checked_local_artifacts_sha256=hashes,
        bridge_runner_sha256=event.digest(__file__),
        original_event_model_sha256=event.digest(local / 'exposed.json'),
        bridged_event_model_sha256=event.digest(bridge_input / 'exposed.json'),
        bitwise_mux_cells_translated=counts,
        source_state_bijection_assumed=False,
        source_state_bits_per_side=receipt['source_state_bits_per_side'],
        event_state_bits_per_side=receipt['event_state_bits_per_side'],
        full_physical_output_property=True,
    )
    event.write(output / 'preparation.json', result)
    return result
