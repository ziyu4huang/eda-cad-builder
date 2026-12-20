"""Require the explicit reviewed contract for this private compiler variant."""

CONTRACT = {
    'schema': 'rtl_benchls.known_event_history_aliases.v1',
    'target': 'compiled_global_event_registers',
    'merge_rule': 'identical_complete_D_vectors_and_identical_fully_defined_initial_values',
    'unknown_startup_storage': 'unchanged',
    'source_rtl_and_payload': 'unchanged',
    'required_raw_proofs': ['initial_domain_nonempty', 'startup_alias_and_state_defined',
                            'unbounded_alias_and_state_defined_induction'],
    'complete_source_theorem': 'unchanged',
    'reset_assumptions': [],
    'clock_constraints': [],
}


def validate(package):
    if (package.get('known_history_alias_contract') != CONTRACT
            or package.get('proof_mode') != 'complete_event_transition_sec'
            or package.get('task_id') not in ('1.1', '1.3', '2.1')
            or package.get('event_contract', {}).get('profile') != 'complete_event_transition_sec_v1'
            or package['event_contract'].get('reset_assumptions') != []
            or package['event_contract'].get('clock_constraints') != []
            or any(name in package for name in (
                'source_context', 'project_repair_contract', 'project_completion_contract',
                'ansi_port_frontend_contract', 'declaration_frontend_contract',
                'constant_initialization_contract', 'declared_local_state_contract',
                'state_admission_profile'))):
        raise ValueError('Known-history normalization requires its exact standalone complete-event contract')
