"""Discover a concrete UART transaction, then confirm it with original SAT.

Only a finite counterexample can be returned. The complete positive theorem,
source state domain, INIT, outputs and native proof are outside this helper and
remain unchanged. Discovery constraints are never positive proof assumptions.
"""
from pathlib import Path
import json
import os
import resource
import shutil
import signal
import subprocess
import time

from assertion_query_projection_guard import compare, require
from directed_uart_trace import validate_trace

INPUTS = {'clk': 1, 'rst': 1, 's_axis_tdata': 8, 's_axis_tvalid': 1, 'prescale': 16}
OBSERVATIONS = ['outputs_equal', 'reference_defined', 'states_equal', 'initial_relation']
DEPTH_LIMIT = 200


def read(path):
    return json.loads(Path(path).read_text())


def write(path, value):
    Path(path).write_text(json.dumps(value, indent=2) + '\n')


def eligible(output):
    models = read(output / 'exposed.json')['modules']
    for model in models.values():
        inputs = {name: len(port['bits']) for name, port in model['ports'].items()
                  if port['direction'] == 'input'}
        if inputs != INPUTS:
            return False
    initial = read(output / 'initial_correspondence.json')
    return (initial['unknown_source_bits_per_side'] == 0
            and len(initial['source_mapping']) == 35
            and initial['all_initial_valuations_covered'] is True)


def limit_memory():
    resource.setrlimit(resource.RLIMIT_AS, (4 * 1024**3, 4 * 1024**3))


def run(work, label, command, timeout, tool_directory):
    write(work / (label + '.command.json'), command)
    start = time.monotonic()
    code, timed_out = None, False
    with (work / (label + '.log')).open('x') as log:
        child = subprocess.Popen(command, cwd=work, stdin=subprocess.DEVNULL,
            stdout=log, stderr=subprocess.STDOUT,
            env={**os.environ, 'PATH': str(tool_directory) + os.pathsep + os.environ['PATH']},
            preexec_fn=limit_memory, start_new_session=True)
        try:
            code = child.wait(timeout=timeout)
        except subprocess.TimeoutExpired:
            timed_out = True
            # The direct child is unreaped, so its process-group ID cannot be
            # reused. Kill the complete owned solver group before reaping it.
            os.killpg(child.pid, signal.SIGKILL)
            code = child.wait()
    execution = {'returncode': code, 'timed_out': timed_out,
                 'elapsed_seconds': time.monotonic() - start,
                 'address_space_bound_bytes': 4 * 1024**3}
    write(work / (label + '.execution.json'), execution)
    return execution, (work / (label + '.log')).read_text()


def reachable_output_counterexample(output, yosys, timeout):
    output = Path(output)
    if not eligible(output):
        from checked_negative_witness_minimal_metadata import reachable_output_counterexample as original
        return original(output, yosys, timeout)
    resolved = shutil.which(str(yosys))
    require(resolved is not None, 'The selected Yosys executable is unavailable')
    yosys = str(Path(resolved).resolve(strict=True))
    work = output / 'directed_uart_witness'
    work.mkdir()
    for name in ['exposed.json', 'contract.sv']:
        (work / name).write_bytes((output / name).read_bytes())
    tools = Path(yosys).resolve().parent
    smtbmc = tools / 'yosys-smtbmc'
    require(smtbmc.is_file() and (tools / 'z3').is_file(), 'Directed discovery requires yosys-smtbmc and z3 beside Yosys')
    declarations = ['input wire [' + str(width - 1) + ':0] ' + name
                    for name, width in INPUTS.items()]
    declarations += ['output wire ' + name for name in OBSERVATIONS]
    connections = ['.' + name + '(' + name + ')' for name in [*INPUTS, *OBSERVATIONS]]
    wrapper = ('module discovery_top(\n' + ',\n'.join(declarations) + ');\n'
               'event_contract dut(' + ', '.join(connections) + ');\n'
               'always @* assert(outputs_equal);\nendmodule\n')
    (work / 'discovery_top.sv').write_text(wrapper)
    setup = ('read_json exposed.json\nread_verilog -formal -sv contract.sv\n'
             'hierarchy -check -top event_contract\n'
             'proc -noopt; flatten; opt_expr -keepdc; opt_clean; chformal -lower\n')
    build = setup + '''chformal -assert -remove
read_verilog -formal -sv discovery_top.sv
hierarchy -check -top discovery_top
proc -noopt; flatten; opt_expr -keepdc; opt_clean; chformal -lower; check -assert
write_json discovery_lowered.json
write_smt2 -wires discovery.smt2
'''
    (work / 'build.ys').write_text(build)
    constraints = ['always', 'assume (= [rst] false)', 'assume (= [s_axis_tdata] #xa5)',
                   'assume (= [s_axis_tvalid] true)', 'assume (= [prescale] #x0001)']
    for step in range(DEPTH_LIMIT):
        constraints += ['state ' + str(step), 'assume (= [clk] '
                        + ('true' if step % 2 else 'false') + ')']
    (work / 'directed_inputs.smtc').write_text('\n'.join(constraints) + '\n')
    execution, _ = run(work, 'build', [str(yosys), '-s', 'build.ys'], timeout, tools)
    require(execution['returncode'] == 0 and not execution['timed_out'], 'Directed model construction failed')
    model = read(work / 'discovery_lowered.json')['modules']['discovery_top']
    counts = {kind: sum(cell['type'] == kind for cell in model['cells'].values())
              for kind in ['$assert', '$assume', '$check']}
    require(counts == {'$assert': 1, '$assume': 1, '$check': 0}, 'Directed formal constraints differ')
    smt = (work / 'discovery.smt2').read_text()
    for suffix in ['a', 'u']:
        require('(define-fun |discovery_top_' + suffix + '| ((state |discovery_top_s|)) Bool true)' not in smt,
                'Directed formal constraints became vacuous')
    execution, log = run(work, 'discovery', [str(smtbmc), '-s', 'z3', '-t', str(DEPTH_LIMIT),
        '--smtc', 'directed_inputs.smtc', '--presat', '--dump-yw', 'proposed_trace.yw',
        '--dump-vcd', 'proposed_trace.vcd', 'discovery.smt2'], timeout, tools)
    require(not execution['timed_out'], 'Directed discovery timed out')
    trace = work / 'proposed_trace.yw'
    if execution['returncode'] == 0 and 'Status: PASSED' in log and not trace.exists():
        write(work / 'result.json', {'counterexample': False, 'equivalence_proven': False,
                                    'finite_search_depth': DEPTH_LIMIT})
        return False
    require(execution['returncode'] == 1 and 'Status: FAILED' in log and trace.is_file(),
            'Directed discovery failed without a trace')
    depth = len(read(trace)['steps'])
    require(1 <= depth <= DEPTH_LIMIT, 'Directed trace depth is invalid')
    inputs = ['-set rst 0', '-set s_axis_tdata 165', '-set s_axis_tvalid 1', '-set prescale 1']
    inputs += ['-set-at ' + str(step) + ' clk ' + str((step - 1) % 2)
               for step in range(1, depth + 1)]
    query = setup + ('check -assert\nwrite_json before_query.json\n'
                     'chformal -assert -remove\nopt_clean\ncheck -assert\nwrite_json after_query.json\n')
    query += ('sat -seq ' + str(depth) + ' -set-assumes -set-def-inputs -set-init-def '
              + ' '.join(inputs)
              + ' -prove outputs_equal 1 -verify -show-ports -dump_json output_witness.json\n')
    (work / 'confirm.ys').write_text(query)
    execution, log = run(work, 'confirmation', [str(yosys), '-s', 'confirm.ys'], timeout, tools)
    require(execution['returncode'] == 1 and not execution['timed_out']
            and 'SAT proof finished - model found: FAIL!' in log
            and 'ERROR: Called with -verify and proof did fail!' in log,
            'Original SAT did not confirm the directed output witness')
    graph = compare(read(work / 'before_query.json')['modules']['event_contract'],
                    read(work / 'after_query.json')['modules']['event_contract'])
    checked = validate_trace(read(work / 'output_witness.json'), depth)
    write(work / 'result.json', {'counterexample': True, 'equivalence_proven': False,
        'first_mismatching_frame': depth, 'complete_graph_and_INIT_guard': graph,
        'trace_guard': checked, 'discovery_constraints_used_only_for_counterexample': True})
    return True
