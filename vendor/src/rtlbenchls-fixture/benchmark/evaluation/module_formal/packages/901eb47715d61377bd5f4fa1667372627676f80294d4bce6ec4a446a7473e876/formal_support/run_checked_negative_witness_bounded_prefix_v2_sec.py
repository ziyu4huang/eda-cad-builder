"""Original full positive theorem; versioned negative output-witness confirmation."""
from run_event_transition_sec import *
from checked_negative_witness_bounded_prefix_v2 import reachable_output_counterexample

def verify(golden_json, revised_json, top, output, yosys, timeout=60):
    output = Path(output)
    output.mkdir(parents=True, exist_ok=False)
    result = {
        'profile': PROFILE, 'status': 'hold', 'equivalent': None, 'counterexample': False,
        'runner_sha256': event.digest(__file__), 'reset_assumptions': [], 'clock_constraints': [],
        'golden_model_sha256': event.digest(golden_json), 'revised_model_sha256': event.digest(revised_json),
    }
    try:
        sources = [event.read(path)['modules'][top] for path in (golden_json, revised_json)]
        if named_state.interface(sources[0]) != named_state.interface(sources[1]):
            raise ValueError('Source interfaces differ')
        if any(RESERVED & (set(model['ports']) | set(model['netnames'])) for model in sources):
            raise ValueError('Reserved event-contract identifier collision')
        source_bits = [event.source_state(model) for model in sources]
        source_pairs = named_state.mapping(sources[0], sources[1], *source_bits, '')
        source_initial = [named_state.initialization(model) for model in sources]
        for left, right in source_pairs:
            if source_initial[0].get(source_bits[0][left]) != source_initial[1].get(source_bits[1][right]):
                raise ValueError('Source initialization masks or values differ')
        models = [event.prepare_event(path, top, output / side, yosys, timeout)
                  for path, side in ((golden_json, 'golden'), (revised_json, 'revised'))]
        storage = [event.event_storage(source, model, bits)[0]
                   for source, model, bits in zip(sources, models, source_bits)]
        pairs, all_bits, initial = history_mapping(models, storage, source_pairs)
        known_source = {index: source_initial[0][bit] for index, bit in enumerate(source_bits[0])
                        if bit in source_initial[0]}
        # The total initialization-preserving bijection proves the initial
        # relation for every source valuation, and an all-zero valuation of the
        # free paired source bits is a concrete nonempty-domain witness.
        witness = [initial[0].get(bit, '0') for bit in all_bits[0]]
        event.write(output / 'initial_correspondence.json', {
            'state_mapping': pairs, 'source_mapping': source_pairs,
            'golden_values_lsb_first': ''.join(witness),
            'revised_values_in_mapping_order_lsb_first': ''.join(witness),
            'known_initial_bits_per_side': len(initial[0]),
            'unknown_source_bits_per_side': len(source_bits[0])-len(known_source),
            'all_initial_valuations_covered': True,
        })
        for model, stored, bits in zip(models, storage, all_bits):
            model['attributes'] = {}
            model['ports']['event_source_state'] = {'direction': 'output', 'bits': stored}
            model['ports']['event_all_state'] = {'direction': 'output', 'bits': bits}
        event.write(output / 'exposed.json', {'modules': dict(zip(('gold', 'gate'), models))})
        (output / 'contract.sv').write_text(event.contract_source(models[0], source_pairs, known_source))
        cut = cut_models(models, pairs)
        event.write(output / 'cut.json', {'modules': dict(zip(('gold', 'gate'), cut))})
        (output / 'transition_contract.sv').write_text(transition_contract(cut[0]))
        result.update(
            source_state_bits=len(source_bits[0]), source_known_initial_bits=len(known_source),
            event_state_bits=len(all_bits[0]), event_known_initial_bits=len(initial[0]),
            initial_domain_nonempty=True, initial_correspondence_proven=True,
            state_mapping=source_pairs, event_state_mapping=pairs,
        )
        setup = '\n'.join([
            'read_json cut.json', 'read_verilog -formal -sv transition_contract.sv',
            'hierarchy -check -top transition_contract',
            # There are no registers in this graph; merging combinational
            # cells cannot conflate independent unknown initial registers.
            'proc -noopt; flatten; opt_expr -keepdc; opt_clean; opt_merge; check -assert', '',
        ])
        checks = {}
        for name in ('domain_defined', 'outputs_equal', 'next_equal'):
            script = output / (name + '.ys')
            script.write_text(setup + f'sat -set-def-inputs -prove {name} 1 -verify '
                              f'-show-ports -dump_json {name}_witness.json\n')
            code, log = support.run_stage(yosys, script.name, output, timeout, name)
            checks[name] = code == 0 and 'SAT proof finished - no model found: SUCCESS!' in log
            if name == 'domain_defined' and not checks[name]:
                break
        result['transition_checks'] = checks
        if len(checks) == 3 and all(checks.values()):
            result.update(status='equivalent', equivalent=True, reference_domain_defined=True,
                          complete_transition_induction_proven=True)
        elif checks.get('domain_defined') and reachable_output_counterexample(output, yosys, timeout):
            result.update(status='non_equivalent', equivalent=False, counterexample=True)
        else:
            result['hold'] = 'Complete transition theorem or reachable output counterexample remains unproven'
    except Exception as error:
        result['hold'] = f'{type(error).__name__}: {error}'
    event.write(output / 'result.json', result)
    return result
