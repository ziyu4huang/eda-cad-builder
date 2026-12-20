#!/usr/bin/env python3
"""Score a single-unit project repair under its complete retained protocol.

Easy mode collects the declared target file. Hard mode first validates a
prediction against a read-only project snapshot, then binds repair scoring to
that accepted localization result. Non-target edits are excluded by the frozen
context policy; the declared formal unit is self-contained and covers every
target output. Both modes use the packaged, unchanged module formal evaluator.
"""

import argparse
import hashlib
import json
from pathlib import Path, PurePosixPath
import re
import sys


SCHEMA = 'rtl_benchls.single_unit_project_repair.v1'
LOCALIZATION_SCHEMA = 'rtl_benchls.project_localization_result.v1'


class InvalidWorkspace(ValueError):
    """The submitted workspace violates the retained project protocol."""


def digest(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def canonical_digest(value):
    data = json.dumps(value, sort_keys=True, separators=(',', ':')).encode()
    return hashlib.sha256(data).hexdigest()


def read(path):
    return json.loads(path.read_text())


def relative_path(value):
    if not isinstance(value, str):
        raise ValueError('Project paths must be strings')
    path = PurePosixPath(value)
    if not value or not path.parts or path.is_absolute() or '..' in path.parts or str(path) != value or '\\' in value:
        raise ValueError('Unsafe project path')
    return value


def submitted_file(root, name):
    """Reject symlinks at every submitted path component before reading it."""
    try:
        relative_path(name)
    except ValueError as error:
        raise InvalidWorkspace(str(error)) from error
    if root.is_symlink() or not root.is_dir():
        raise InvalidWorkspace('Submission root is absent or symlinked')
    path = root
    for component in PurePosixPath(name).parts:
        path = path / component
        if path.is_symlink():
            raise InvalidWorkspace('Submitted path contains a symlink: ' + name)
    if not path.is_file() or not path.resolve().is_relative_to(root.resolve()):
        raise InvalidWorkspace('Missing submitted file: ' + name)
    return path


def checked_contract(package):
    contract = package['project_repair_contract']
    if (contract['schema'] != SCHEMA or package['task_id'] not in ('3.2c', '3.4')
            or contract['modes'] != ['easy', 'hard'] or contract['fixed_context_restored'] is not True
            or contract['hard_localization_read_only'] is not True):
        raise ValueError('Unreviewed project repair protocol')
    target = relative_path(contract['target_path'])
    unit = contract['formal_unit']
    if (unit['source_files'] != [target] or unit['top'] != package['top']
            or unit['compare'] != 'all declared output ports'
            or unit['defines'] != package['defines'] or unit['defines']
            or unit['includes'] or unit['input_assumptions']
            or unit['parameter_override_required']):
        raise ValueError('Project formal unit differs from the complete default-configuration target')
    if unit['parameters']:
        review = contract.get('parameter_defaults_review', {})
        if (contract.get('admission_profile') != 'single_unit_project_named_defaults_v1'
                or review.get('schema') != 'rtl_benchls.retained_default_parameters.v1'
                or review.get('top') != package['top']
                or review.get('source_sha256') != package['source_binding']['source_sha256']
                or review.get('retained_parameters') != unit['parameters']
                or set(review.get('resolved_parameters', {})) != set(unit['parameters'])
                or review.get('compiler_version') != package['preprocessor_version']
                or review.get('overrides_applied') is not False or review.get('source_bytes_changed') is not False):
            raise ValueError('Named project parameters require an exact reviewed default binding')
    elif 'parameter_defaults_review' in contract:
        raise ValueError('Named-default evidence requires its retained parameter configuration')
    files = contract['project_input_files']
    names = [relative_path(entry['path']) for entry in files]
    if len(names) != len(set(names)) or target not in names:
        raise ValueError('Project input context has duplicate paths or omits the target')
    for entry in files:
        value = entry['sha256']
        if not isinstance(value, str) or len(value) != 64 or any(char not in '0123456789abcdef' for char in value):
            raise ValueError('Project input content hash is invalid')
    target_hash = next(entry['sha256'] for entry in files if entry['path'] == target)
    if (target_hash != contract['buggy_sha256']
            or target_hash != package['source_binding']['buggy_sha256']
            or contract['agent_inputs_sha256'] != package['source_binding']['project_repair_protocol']['agent_inputs_sha256']):
        raise ValueError('Project workspace is not bound to its frozen actual bug/input manifest')
    return contract


def validate_reference_parameters(package_path, package, pyslang_path=None):
    """Recheck named defaults on the actual packaged reference before scoring."""
    contract = checked_contract(package)
    if not contract['formal_unit']['parameters']:
        return
    if pyslang_path:
        sys.path.insert(0, str(Path(pyslang_path).resolve(strict=True)))
    from project_parameter_defaults import default_bindings
    source = (Path(package_path).parent / 'reference.v').read_text()
    actual = default_bindings(source, package['top'], contract['formal_unit']['parameters'])
    expected = contract['parameter_defaults_review']
    # Compiler printing changes source formatting. Compare the exact elaborated
    # defaults; admission separately binds both raw and preprocessed file hashes.
    for key in ('schema', 'top', 'retained_parameters', 'resolved_parameters',
                'compiler_version', 'overrides_applied', 'source_bytes_changed'):
        if actual[key] != expected[key]:
            raise ValueError('Packaged reference no longer has its reviewed default parameters')


def interface_signature(source, package, pyslang_path=None, *, submitted=False):
    """Preserve ranges, signedness and overridable default parameter values."""
    if pyslang_path:
        sys.path.insert(0, str(Path(pyslang_path).resolve(strict=True)))
    import pyslang as sv
    import module_event

    if sv.__version__ != package['preprocessor_version']:
        raise ValueError('Use the recorded pyslang version: ' + package['preprocessor_version'])
    error_class = InvalidWorkspace if submitted else ValueError
    masked = re.sub(r'/\*.*?\*/|//[^\n]*|"(?:\\.|[^"\\])*"', '', source.replace('\\\n', ''), flags=re.S)
    if re.search(r'`\s*include\b', masked):
        raise error_class('The self-contained target contract does not permit external includes')
    preprocessor = sv.parsing.PreprocessorOptions()
    preprocessor.predefines = package['defines']
    tree = sv.syntax.SyntaxTree.fromText(source, sv.SourceManager(), options=sv.Bag([preprocessor]))
    options = sv.ast.CompilationOptions()
    options.topModules = {package['top']}
    compilation = sv.ast.Compilation(sv.Bag([options]))
    compilation.addSyntaxTree(tree)
    roots = compilation.getRoot().topInstances
    if len(roots) != 1 or any(item.isError() for item in [*tree.diagnostics, *compilation.getAllDiagnostics()]):
        raise error_class('Project target does not elaborate as its declared module')
    ports = {port.name: {'direction': str(port.direction), 'shape': module_event.port_shape(port.type)}
             for port in roots[0].body.portList}
    parameters = {}
    for symbol in roots[0].body:
        if str(symbol.kind).rsplit('.', 1)[-1] == 'Parameter' and not symbol.isLocalParam:
            if symbol.isType:
                raise error_class('Type parameters require a different project interface profile')
            parameters[symbol.name] = {'type': str(symbol.type), 'value': str(symbol.value)}
    return {'ports': ports, 'parameters': parameters}


def guard_submission(package_path, package, submission, pyslang_path=None):
    checked_contract(package)
    try:
        candidate = submission.read_text(encoding='utf-8')
    except UnicodeError as error:
        raise InvalidWorkspace('Submitted project target must be UTF-8 RTL') from error
    expected = interface_signature((package_path.parent / 'reference.v').read_text(), package, pyslang_path)
    actual = interface_signature(candidate, package, pyslang_path, submitted=True)
    if actual != expected:
        raise InvalidWorkspace('Project target ports, ranges, signedness or default parameters changed')


def prediction(workspace, target):
    path = submitted_file(workspace, 'prediction.json')
    try:
        value = read(path)
    except (UnicodeError, ValueError) as error:
        raise InvalidWorkspace('Localization prediction is not valid UTF-8 JSON') from error
    if not isinstance(value, dict) or set(value) != {'target_paths'} or value['target_paths'] != [target]:
        raise InvalidWorkspace('Localization must identify the single retained target before repair')
    return digest(path)


def readonly_snapshot(workspace, contract):
    project = workspace / 'project'
    if project.is_symlink() or not project.is_dir():
        raise InvalidWorkspace('Read-only project directory is absent or symlinked')
    expected_names = {entry['path'] for entry in contract['project_input_files']}
    actual_names = set()
    for path in project.rglob('*'):
        if path.is_symlink():
            raise InvalidWorkspace('Read-only project contains a symlink')
        if path.is_file():
            actual_names.add(path.relative_to(project).as_posix())
    if actual_names != expected_names:
        raise InvalidWorkspace('Read-only project file set changed before localization')
    snapshot = []
    for entry in contract['project_input_files']:
        path = submitted_file(workspace, 'project/' + entry['path'])
        actual = digest(path)
        if actual != entry['sha256']:
            raise InvalidWorkspace('Localization requires the unchanged read-only project: ' + entry['path'])
        snapshot.append({'path': entry['path'], 'sha256': actual})
    return snapshot


def localize(package_path, package, workspace, output):
    contract = checked_contract(package)
    result = {'schema': LOCALIZATION_SCHEMA, 'task_id': package['task_id'], 'case_id': package['case_id'],
              'package_sha256': digest(package_path), 'phase': 'localize', 'accepted': False,
              'benchmark_score': None, 'localization_score': 0}
    try:
        predicted = prediction(workspace, contract['target_path'])
        snapshot = readonly_snapshot(workspace, contract)
        result.update(accepted=True, status='localization_accepted', localization_score=1,
                      prediction_sha256=predicted, target_paths=[contract['target_path']],
                      readonly_snapshot=snapshot, snapshot_sha256=canonical_digest(snapshot))
    except InvalidWorkspace as error:
        result.update(status='invalid_submission', benchmark_score=0, error=str(error))
    (output / 'result.json').write_text(json.dumps(result, indent=2) + '\n')
    return result


def accepted_localization(package_path, package, workspace, receipt):
    contract = checked_contract(package)
    if receipt is None or receipt.is_symlink() or not receipt.is_file():
        raise InvalidWorkspace('Hard-mode repair requires its earlier accepted localization result')
    try:
        result = read(receipt)
    except (UnicodeError, ValueError) as error:
        raise InvalidWorkspace('Localization result is unreadable') from error
    snapshot = contract['project_input_files']
    if (not isinstance(result, dict) or result.get('schema') != LOCALIZATION_SCHEMA
            or result.get('phase') != 'localize' or result.get('accepted') is not True
            or result.get('status') != 'localization_accepted' or result.get('localization_score') != 1
            or result.get('task_id') != package['task_id'] or result.get('case_id') != package['case_id']
            or result.get('package_sha256') != digest(package_path)
            or result.get('target_paths') != [contract['target_path']]
            or result.get('prediction_sha256') != prediction(workspace, contract['target_path'])
            or result.get('readonly_snapshot') != snapshot
            or result.get('snapshot_sha256') != canonical_digest(snapshot)):
        raise InvalidWorkspace('Localization result does not bind this case, prediction and read-only project')
    return digest(receipt)


def repair(package_path, package, workspace, mode, output, localization_result, backend, **tools):
    import module_formal

    contract = checked_contract(package)
    result = {'schema': 'rtl_benchls.project_repair_result.v1', 'task_id': package['task_id'],
              'case_id': package['case_id'], 'package_sha256': digest(package_path),
              'phase': 'repair', 'mode': mode, 'backend': backend, 'benchmark_score': None,
              'fixed_context_restored': True, 'formal_units': 1}
    try:
        if mode == 'hard':
            result['localization_result_sha256'] = accepted_localization(
                package_path, package, workspace, localization_result)
        candidate = submitted_file(workspace, 'project/' + contract['target_path'])
        formal = module_formal.evaluate_package(package_path, candidate, backend, output / 'formal', **tools)
        result.update(status=formal['status'], benchmark_score=formal['benchmark_score'],
                      behavior_preservation=formal['behavior_preservation'],
                      submitted_target_sha256=digest(candidate), formal_result='formal/result.json',
                      formal_result_sha256=digest(output / 'formal/result.json'))
        if formal.get('error'):
            result['error'] = formal['error']
    except InvalidWorkspace as error:
        result.update(status='invalid_submission', benchmark_score=0, error=str(error))
    (output / 'result.json').write_text(json.dumps(result, indent=2) + '\n')
    return result


def main():
    import module_formal
    import issue_preservation as runtime

    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--package', type=Path, default=Path(__file__).parent / 'package.json')
    parser.add_argument('--workspace', type=Path, required=True)
    parser.add_argument('--mode', choices=['easy', 'hard'], required=True)
    parser.add_argument('--phase', choices=['localize', 'repair'], required=True)
    parser.add_argument('--localization-result', type=Path)
    parser.add_argument('--output', type=Path, required=True)
    runtime.add_tool_arguments(parser, required=False)
    args = parser.parse_args()
    package_path = args.package.resolve(strict=True)
    package = module_formal.load_package(package_path)
    checked_contract(package)
    output = args.output.resolve()
    if output.exists() or output.is_relative_to(package_path.parent) or output.is_relative_to(args.workspace.resolve()):
        parser.error('Use a fresh output outside the package and submitted workspace')
    if args.phase == 'localize' and args.mode != 'hard':
        parser.error('Localization is a separate hard-mode phase')
    if args.phase == 'repair' and args.backend is None:
        parser.error('Repair scoring requires an explicit formal backend')
    output.mkdir(parents=True)
    if args.phase == 'localize':
        result = localize(package_path, package, args.workspace, output)
        code = 0 if result['accepted'] else 1
    else:
        options = runtime.tool_options(args)
        result = repair(package_path, package, args.workspace, args.mode, output,
                        args.localization_result, args.backend, **options)
        code = 2 if result['benchmark_score'] is None else 0 if result['benchmark_score'] else 1
    print(json.dumps(result, indent=2))
    return code


if __name__ == '__main__':
    try:
        raise SystemExit(main())
    except (OSError, ValueError, KeyError) as error:
        sys.stderr.write('Project repair evaluation held: ' + str(error) + '\n')
        raise SystemExit(2)
