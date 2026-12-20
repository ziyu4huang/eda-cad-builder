"""Choose a documented native engine without changing the event theorem."""
import hashlib
import json
from pathlib import Path

PROPERTY = 'event_contract.observations_match'
NEGATIVE_QUERY = ('prove -property {event_contract.observations_match} -engine_mode Ht '
                  '-max_jobs 1 -per_engine_max_jobs 1 -time_limit 45')


def sha_bytes(value):
    return hashlib.sha256(value).hexdigest()


def choose(original_script, local, preparation, timeout, property_name):
    """Local status chooses scheduling only; native classification stays independent."""
    local = Path(local)
    path = local / 'result.json'
    result = json.loads(path.read_text())
    digest = sha_bytes(path.read_bytes())
    if preparation['local_result_sha256'] != digest:
        raise ValueError('Native preparation and actual complete local result differ')
    if (property_name != PROPERTY or original_script.splitlines().count('prove -all') != 1
            or not original_script.endswith('\nprove -all\n')):
        raise ValueError('Exactly the original native assertion and prove-all anchor are required')
    if result['status'] == 'equivalent':
        selected = original_script
        strategy = 'unchanged_original_positive_prove_all'
    elif result['status'] == 'non_equivalent':
        if (result['profile'] != 'complete_event_transition_sec_v1'
                or result['counterexample'] is not True
                or result['initial_correspondence_proven'] is not True
                or result['initial_domain_nonempty'] is not True
                or result['transition_checks']['domain_defined'] is not True
                or result['reset_assumptions'] != [] or result['clock_constraints'] != []):
            raise ValueError('Only an actual complete original-domain local output witness may choose this engine')
        if timeout < 60:
            raise ValueError('The fixed45-second native query needs at least the reviewed60-second native budget')
        selected = original_script.replace('\nprove -all\n', '\n' + NEGATIVE_QUERY + '\n', 1)
        strategy = 'actual_local_negative_selects_single_Ht_without_native_credit'
    else:
        raise ValueError('Unqualified local results cannot select a native query')
    receipt = {
        'schema':'rtl_benchls.native_query_scheduling.v1','strategy':strategy,
        'local_result_path':str(path),'local_result_sha256':digest,'local_status':result['status'],
        'original_script_sha256':sha_bytes(original_script.encode()),
        'selected_script_sha256':sha_bytes(selected.encode()),'property':PROPERTY,
        'hardware_initialization_and_assumptions_changed':False,
        'local_result_is_not_native_equivalence_or_counterexample_credit':True,
        'automatic_retry':False,'selector_sha256':sha_bytes(Path(__file__).read_bytes()),
    }
    return selected, receipt
