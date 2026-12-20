"""Find real output mismatches between independently initialized machines.

This negative-only checker does not require a state bijection. Every source and
event register must have a known original INIT. A bounded prefix without an
output mismatch returns hold, never equivalence. Positive proofs use the
unchanged complete-transition verifier through the selector module.
"""
from copy import deepcopy
from pathlib import Path

import checked_negative_witness_fixed64_grouped_prefix as execution
import run_event_transition_sec as transition
import run_state_correspondence_sec as state
import run_unconstrained_event_sec as event
from initialized_output_contracts import wrapper
from initialized_output_trace_decoder import decode, require

PROFILE = 'fully_initialized_intact_output_counterexample_v1'
DEPTHS = (3, 9, 17, 33)
RESERVED = {'event_source_state', 'event_all_state', 'cut_current', 'cut_next'}


def source_domain(model):
    bits = event.source_state(model)
    known = state.initialization(model)
    require(0 < len(bits) <= 128, 'Independent initialized state domain exceeds the reviewed bound')
    require(set(bits) == set(known), 'Every original source register requires its known INIT')
    require(all(value in ('0', '1') for value in known.values()), 'Binary source INIT required')
    return bits, known


def eligible(sources):
    """Route only fully initialized, unequal-state compatible source designs."""
    try:
        require(state.interface(sources[0]) == state.interface(sources[1]), 'Source interfaces differ')
        domains = [source_domain(source) for source in sources]
        return len(domains[0][0]) != len(domains[1][0])
    except (ValueError, KeyError, TypeError):
        return False


def run_query(output, yosys, label, script, timeout):
    (output / (label + '.ys')).write_text(script)
    command = [str(execution.executable(yosys)), '-s', label + '.ys']
    code = execution.bounded(command, output, label, wall_seconds=min(55, max(1, int(timeout))))
    return code, (output / (label + '.log')).read_text(errors='replace')


def validate_flattened_initialization(model, event_bits, initial):
    known = state.initialization(model)
    for side, bits, values in zip(('gold', 'gate'), event_bits, initial):
        port = model['ports'][side + '_event_all_state']['bits']
        require(len(port) == len(bits), 'Flattened complete event-state width differs')
        require([known.get(bit) for bit in port] == [values[bit] for bit in bits],
                'Every original event INIT must survive the actual SAT model')


def validate_trace(model, document, depth, physical_outputs, event_bits, initial):
    values = decode(document, depth, model['ports'])
    require(values['reference_defined'] == values['initial_relation'] == ['1'] * depth,
            'Every reference output and unique initial domain must be defined')
    equal = [all(values['gold_' + name][frame] == values['gate_' + name][frame]
                 for name in physical_outputs) for frame in range(depth)]
    require(values['outputs_equal'] == ['1' if value else '0' for value in equal]
            and not all(equal), 'The actual property must match every physical output bit')
    for side, bits, known in zip(('gold', 'gate'), event_bits, initial):
        expected = ''.join(known[bit] for bit in reversed(bits))
        require(values[side + '_event_all_state'][0] == expected,
                'The complete witness must start at every original source/history INIT')
    return {'depth': depth, 'first_mismatching_frame': equal.index(False) + 1,
            'physical_output_names': physical_outputs, 'values': values,
            'all_declared_physical_input_output_endpoints_checked': True}


def verify(golden_json, revised_json, top, output, yosys, timeout=60):
    output = Path(output)
    output.mkdir(parents=True, exist_ok=False)
    result = {'profile': PROFILE, 'status': 'hold', 'equivalent': None,
              'equivalence_proven': False, 'counterexample': False,
              'source_state_bijection_assumed': False,
              'runner_sha256': event.digest(__file__), 'reset_assumptions': [],
              'clock_constraints': [], 'golden_model_sha256': event.digest(golden_json),
              'revised_model_sha256': event.digest(revised_json), 'attempts': []}
    try:
        sources = [event.read(path)['modules'][top] for path in (golden_json, revised_json)]
        require(state.interface(sources[0]) == state.interface(sources[1]), 'Source interfaces differ')
        require(not any(RESERVED & (set(model['ports']) | set(model['netnames'])) for model in sources),
                'Reserved independent event-contract identifier collision')
        domains = [source_domain(source) for source in sources]
        source_bits = [domain[0] for domain in domains]
        source_initial = [domain[1] for domain in domains]
        result.update(source_state_bits=len(source_bits[0]),
                      source_known_initial_bits=len(source_initial[0]),
                      source_state_bits_per_side=[len(bits) for bits in source_bits],
                      known_source_initial_bits_per_side=[len(values) for values in source_initial])
        models = [event.prepare_event(path, top, output / side, yosys, timeout)
                  for path, side in ((golden_json, 'golden'), (revised_json, 'revised'))]
        event_bits = [transition.state_bits(model) for model in models]
        initial = [state.initialization(model) for model in models]
        require(all(set(bits) == set(known) for bits, known in zip(event_bits, initial)),
                'Every complete event register must retain its original known INIT')
        for source, model, bits, all_bits in zip(sources, models, source_bits, event_bits):
            require(not RESERVED & set(model['ports']), 'Reserved exposed event port collision')
            storage, _ = event.event_storage(source, model, bits)
            model['attributes'] = {}
            model['ports']['event_source_state'] = {'direction': 'output', 'bits': storage}
            model['ports']['event_all_state'] = {'direction': 'output', 'bits': all_bits}
        result.update(event_state_bits_per_side=[len(bits) for bits in event_bits],
                      known_event_initial_bits_per_side=[len(values) for values in initial],
                      initial_domain_nonempty=True,
                      unique_initial_valuation_per_original_machine_verified=True,
                      all_original_FF_INIT_preserved=True)
        event.write(output / 'exposed.json', {'modules': dict(zip(('gold', 'gate'), models))})
        (output / 'contract.sv').write_text(wrapper(models))
        cuts = [transition.cut_models([model, deepcopy(model)], [(i, i) for i in range(len(bits))])[0]
                for model, bits in zip(models, event_bits)]
        event.write(output / 'cut.json', {'modules': dict(zip(('gold', 'gate'), cuts))})
        (output / 'transition_contract.sv').write_text(wrapper(cuts, cut=True))
        setup = ('read_json cut.json\nread_verilog -formal -sv transition_contract.sv\n'
                 'hierarchy -check -top independent_transition_contract\n'
                 'proc -noopt; flatten; opt_expr -keepdc; opt_clean; check -assert\n')
        code, log = run_query(output, yosys, 'definedness', setup +
            'sat -set-def-inputs -prove domain_defined 1 -verify -show-ports -dump_json undefined.json\n', timeout)
        require(code == 0 and 'SAT proof finished - no model found: SUCCESS!' in log,
                'Independent complete all-output and all-next-state definedness is unproven')
        result['independent_complete_defined_output_and_next_state_domains_proven'] = True
        setup = ('read_json exposed.json\nread_verilog -formal -sv contract.sv\n'
                 'hierarchy -check -top event_contract\n'
                 'proc -noopt; flatten; opt_expr -keepdc; opt_clean; chformal -lower; check -assert\n')
        physical = [name for name, port in sources[0]['ports'].items() if port['direction'] == 'output']
        require(physical, 'At least one physical output is required')
        for depth in DEPTHS:
            label = 'outputs_' + str(depth)
            # The first stimulus is a negative search choice, never a positive
            # contract restriction. All later source inputs remain arbitrary.
            stimulus = ''.join('-set-at 1 ' + name + ' 0 ' for name in ('clk', 'rst')
                               if name in sources[0]['ports'] and sources[0]['ports'][name]['direction'] == 'input')
            script = setup + (f'write_json {label}_model.json\n'
                f'sat -seq {depth} -set-assumes -set-def-inputs -set-init-def ' + stimulus +
                f'-prove outputs_equal 1 -verify -show-ports -dump_json {label}_witness.json\n')
            code, log = run_query(output, yosys, label, script, timeout)
            model = event.read(output / (label + '_model.json'))['modules']['event_contract']
            validate_flattened_initialization(model, event_bits, initial)
            failure = code == 1 and 'SAT proof finished - model found: FAIL!' in log
            result['attempts'].append({'depth': depth, 'returncode': code, 'counterexample': failure})
            if failure:
                require('ERROR: Called with -verify and proof did fail!' in log, 'Normal completed SAT failure required')
                trace = validate_trace(model, event.read(output / (label + '_witness.json')),
                                       depth, physical, event_bits, initial)
                event.write(output / 'concrete_input_and_output_trace.json', trace)
                result.update(status='non_equivalent', equivalent=False, counterexample=True,
                              first_mismatching_frame=trace['first_mismatching_frame'],
                              witness_depth=depth,
                              all_declared_physical_input_output_endpoints_checked=True)
                break
            require(code == 0 and 'SAT proof finished - no model found: SUCCESS!' in log,
                    'Incomplete initialized output search; hold without retry')
        if not result['counterexample']:
            result['hold'] = 'No output counterexample in bounded prefixes; equivalence is not established'
    except Exception as error:
        result['hold'] = type(error).__name__ + ': ' + str(error)
    event.write(output / 'result.json', result)
    return result
