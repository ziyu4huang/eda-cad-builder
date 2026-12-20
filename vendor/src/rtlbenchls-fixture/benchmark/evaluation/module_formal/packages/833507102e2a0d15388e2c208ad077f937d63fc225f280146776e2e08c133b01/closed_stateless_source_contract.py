"""Score a complete stateless source, with exact retained JasperGold bindings."""

from dataclasses import replace
from hashlib import sha256
import json
import os
import re
import shutil


def rename_top(text, top, replacement, require):
    changed, count = re.subn(rf'\bmodule\s+{re.escape(top)}\b', 'module ' + replacement, text)
    require(count == 1, 'The extracted HDL must contain one original named module')
    return changed


def binary_miter(reference, candidate, package, libraries, require):
    declarations, wires, connections, outputs = [], [], {'original': [], 'revised': []}, []
    for name, port in package['ports'].items():
        width = len(port['bits'])
        require(re.fullmatch(r'[A-Za-z_][\w$]*', name) and width, 'Keep each exact public pin')
        if port['direction'] == 'input':
            declarations.append(f'input wire [{width - 1}:0] {name}')
            for side in connections:
                connections[side].append(f'.{name}({name})')
        else:
            require(port['direction'] == 'output', 'This comparison requires a directional interface')
            outputs.append(name)
            for side in connections:
                alias = f'{side}_{name}'
                wires.append(f'wire [{width - 1}:0] {alias};')
                connections[side].append(f'.{name}({alias})')
    declarations += ['output wire reference_defined', 'output wire agrees']
    modules = [rename_top(rtl, package['top'], f'{side}_model', require)
               for side, rtl in (('original', reference), ('revised', candidate))]
    timescale = package['source_event'].get('compilation_timescale')
    if timescale:
        modules = [f"`timescale {timescale}\n" + module for module in modules]
    observed = {side: '{' + ', '.join(f'{side}_{name}' for name in outputs) + '}' for side in connections}
    instances = [f'{side}_model {side}_instance({", ".join(arguments)});' for side, arguments in connections.items()]
    return '\n'.join([*modules, *libraries, 'module stateless_proof(' + ', '.join(declarations) + ');', *wires, *instances,
                      f"assign reference_defined = ((^{observed['original']}) !== 1'bx);",
                      f"assign agrees = ({observed['original']} === {observed['revised']});", 'endmodule'])


def remove_unused_declarations(text, declarations, require):
    for declaration, names in declarations.items():
        if declaration not in text:
            continue
        tokens = re.sub(r'//[^\n]*|/\*.*?\*/', '', text, flags=re.S)
        require(text.count(declaration) == 1
                and all(len(re.findall(rf'\b{re.escape(name)}\b', tokens)) == 1 for name in names),
                'Only unused source declarations may be omitted from the four-state equations')
        text = text.replace(declaration, '', 1)
    return text


def resolved_miter(reference, candidate, package, parser, require):
    from resolved_comb_projection import source_projection

    scope = package['source_event']['closed_stateless']
    declarations = scope['unused_declarations']
    models = [source_projection(remove_unused_declarations(text, declarations, require), parser, package['top'],
                                allow_processes=scope.get('combinational_processes', False))
              for text in (reference, candidate)]
    interface = {name: (port['direction'], len(port['bits'])) for name, port in package['ports'].items()}
    require(all(model.interface == interface for model in models), 'Use the entire original resolved interface')
    models = [replace(model, interface=interface) for model in models]
    width = 2 * sum(len(port['bits']) for port in package['ports'].values() if port['direction'] == 'output')
    input_width = 2 * sum(len(port['bits']) for port in package['ports'].values() if port['direction'] == 'input')
    observed = ('original_pins[2*i +: 2] != 2\'d2' if scope.get('observe_high_impedance')
                else 'original_pins[2*i +: 2] < 2')
    return models[0].emit('original_model') + models[1].emit('revised_model') + f"""
module stateless_proof(input wire [{input_width - 1}:0] drives,
    output wire [{width - 1}:0] original_pins, revised_pins, output wire agrees, defined_difference);
    original_model original_instance(drives, original_pins);
    revised_model revised_instance(drives, revised_pins);
    wire [{width // 2 - 1}:0] differences;
    for (genvar i = 0; i < {width // 2}; i = i + 1) begin
        assign differences[i] = {observed} &&
                                original_pins[2*i +: 2] != revised_pins[2*i +: 2];
    end
    assign agrees = original_pins == revised_pins;
    assign defined_difference = |differences;
endmodule
"""


def exhaustive_source_rows(work, rtl, libraries, compiler, simulator, observer, scope, timeout, run, require):
    work.mkdir()
    original = work / 'source.sv'
    original.write_text(rtl)
    units = []
    for index, text in enumerate(libraries):
        unit = work / f'library_{index}.sv'
        unit.write_text(text)
        units.append(unit)
    image = work / 'replay.vvp'
    run(work, 'compile', [compiler, '-g2012', '-s', 'observe', '-o', image, original, *units, observer], timeout)
    log = run(work, 'replay', [simulator, '-n', image], timeout)
    rows = re.findall(rf"(?m)^SUPPLY (\d+) ([01xz]{{{scope['observed_bits']}}})$", log)
    require([int(index) for index, _ in rows] == list(range(scope['observations'])),
            'Retain the exhaustive four-state drives and every settled pin')
    return [bits for _, bits in rows]


def exhaustive_supply(root, work, reference, candidate, libraries, parser, scope, compiler, simulator,
                      package, args, source_hash, run, digest, require):
    allowed = {'PortDeclaration', 'NetDeclaration', 'ContinuousAssign', 'HierarchyInstantiation',
               'PrimitiveInstantiation', 'EmptyMember'}
    for rtl in (reference, candidate):
        tree = parser.syntax.SyntaxTree.fromText(rtl)
        require(str(tree.root.kind) == 'SyntaxKind.ModuleDeclaration'
                and all(str(item.kind).rsplit('.', 1)[-1] in allowed for item in tree.root.members),
                'Only a stateless structural source can use the exhaustive pin table')
    observer = root / scope['observer_file']
    yosys = args.yosys or shutil.which('yosys')
    plugin = args.slang_plugin or os.environ.get('RTL_BENCHLS_SLANG_PLUGIN')
    require(yosys and plugin, 'Check the settled pin-table source has no state or feedback')
    graph = work / 'combined.sv'
    graph.write_text('\n'.join([candidate, *libraries]))
    top = package['top']
    script = work / 'acyclic.ys'
    script.write_text(f'read_slang --top {top} --no-synthesis-define combined.sv\n'
                      f'hierarchy -check -top {top}\nselect -assert-none A:blackbox\n'
                      'proc -noopt; flatten; opt_clean; check -assert; write_json graph.json\n')
    run(work, 'acyclic', [yosys, '-Q', '-m', plugin, '-s', script.name], args.timeout)
    cells = json.loads((work / 'graph.json').read_text())['modules'][top]['cells'].values()
    require(not any(any(prefix in cell['type'].lower() for prefix in ('ff', 'latch', 'mem')) for cell in cells),
            'The original resolved pin scope is purely combinational')
    rows = [exhaustive_source_rows(work / label, text, libraries, compiler, simulator, observer,
                                   scope, args.timeout, run, require)
            for label, text in (('reference', reference), ('candidate', candidate))]
    calibrated = scope['calibrated_tables'].get(source_hash)
    if calibrated:
        require(sha256(''.join(rows[1]).encode()).hexdigest() == calibrated,
                'The exact licensed source control must retain its calibrated full pin table')
    first = next(({'sample': index, 'reference': left, 'candidate': right,
                   'defined_reference_difference': True}
                  for index, (left, right) in enumerate(zip(*rows, strict=True))
                  if any(a in '01' and a != b for a, b in zip(left, right, strict=True))), None)
    require(first is not None or rows[0] == rows[1],
            'The four-state comparison differs only at undefined reference values')
    return first is None, first, digest(work / 'candidate/replay.log')


def evaluate(root, package, candidate, libraries, output, args, parser, compiler, simulator,
             source_hash, run, digest, require):
    event = package['source_event']
    scope = event['closed_stateless']
    reference = (root / scope['reference_file']).read_text()
    work = output / 'stateless'
    work.mkdir()
    if scope.get('observer_file'):
        timescale = event['compilation_timescale']
        prefix = f"`timescale {timescale}\n"
        equivalent, witness, artifact = exhaustive_supply(
            root, work, prefix + reference, prefix + candidate, libraries,
            parser, scope, compiler, simulator, package, args, source_hash, run, digest, require)
    else:
        equivalent, witness, artifact = symbolic_comparison(
            work, package, reference, candidate, libraries, args, parser, scope, run, digest, require)
    verdict = 'equivalent' if equivalent else 'non_equivalent'
    result = {'source_binding': {'input_sha256': source_hash, 'stateless_proof_sha256': artifact},
              'public_counterexample': witness}
    if args.backend == 'open_source':
        return {**result, 'behavior_preservation': verdict, 'benchmark_score': int(equivalent)}
    binding = event['equivalent_control_source_sha256'] if source_hash == package['source_binding']['source_sha256'] else source_hash
    retained = event['commercial_controls'].get(binding)
    if not retained:
        return {**result, 'reason': 'No closed JasperGold receipt binds this exact submitted source.'}
    require(retained['strict_closure'] and retained['verdict'] == verdict,
            'The commercial proof must match the complete stateless source comparison')
    return {**result, 'behavior_preservation': verdict, 'benchmark_score': int(equivalent),
            'retained_commercial_proof': {**retained, 'licensed_starts': 0}}


def symbolic_comparison(work, package, reference, candidate, libraries, args, parser, scope, run, digest, require):
    yosys = args.yosys or shutil.which('yosys')
    plugin = args.slang_plugin or os.environ.get('RTL_BENCHLS_SLANG_PLUGIN')
    require(yosys and plugin, 'This complete stateless proof requires Yosys and Slang')
    if scope.get('four_state'):
        require(not libraries, 'Resolved source comparison requires its reviewed standalone interface')
        circuit = resolved_miter(reference, candidate, package, parser, require)
        first = 'sat -set-def-inputs -prove agrees 1'
        second = 'sat -set-def-inputs -prove defined_difference 0 -show-ports -dump_json witness.json'
    else:
        circuit = binary_miter(reference, candidate, package, libraries, require)
        first = 'sat -enable_undef -set-def-inputs -prove reference_defined 1'
        second = 'sat -enable_undef -set-def-inputs -prove agrees 1 -show-ports -dump_json witness.json'
    (work / 'comparison.sv').write_text(circuit + '\n')
    script = work / 'proof.ys'
    script.write_text('read_slang --top stateless_proof --no-synthesis-define comparison.sv\n'
                      'hierarchy -check -top stateless_proof\nselect -assert-none A:blackbox\n'
                      'proc -noopt; flatten; opt -fast -keepdc; check -assert\n' + first + '\n' + second + '\n')
    run(work, 'proof', [yosys, '-Q', '-m', plugin, '-s', script.name], args.timeout)
    text = (work / 'proof.log').read_text()
    verdicts = re.findall(r'SAT proof finished - (?:no model found: SUCCESS!|model found: FAIL!)', text)
    require(len(verdicts) == 2, 'The complete source comparison did not finish both checks')
    passed_first, passed_second = (row.endswith('SUCCESS!') for row in verdicts)
    if scope.get('four_state'):
        require(passed_first or not passed_second, 'The difference has no defined original output witness')
        equivalent = passed_first
    else:
        require(passed_first, 'The reference is undefined under some original binary inputs')
        equivalent = passed_second
    witness = None if equivalent else {'defined_reference_difference': True,
                                      'witness_sha256': digest(work / 'witness.json')}
    return equivalent, witness, digest(work / 'proof.log')
