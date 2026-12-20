#!/usr/bin/env python3
"""Score an arbitrary submitted RTL module against a frozen untimed formal oracle."""

from __future__ import annotations

import argparse
import importlib
import json
from pathlib import Path
import shutil
import subprocess
import sys

import artifacts
import issue_preservation as runtime


SCHEMA = 'rtl_benchls.module_formal_package.v1'


class InvalidSubmission(ValueError):
    """A submitted design violates the declared source/interface contract."""


def load_package(path, expected_sha256=None):
    path = Path(path).resolve(strict=True)
    if expected_sha256 and artifacts.digest(path) != expected_sha256:
        raise ValueError('Module package hash differs')
    package = runtime.read_json(path)
    if package['schema'] != SCHEMA or (not package['control_evidence']['both_tools_control_pairs_verified']
            and package.get('isolated_local_rehearsal') is not True):
        raise ValueError('Module package needs both verified control pairs')
    if package.get('proof_mode') == 'state_correspondence_sec':
        if not package['control_evidence'].get('state_domain_reviewed'):
            raise ValueError('Sequential module package needs a reviewed state domain')
        if package['sequential_contract']['reset'] != 'none':
            raise ValueError('This sequential profile has no reset assumption')
    if package.get('proof_mode') == 'defined_output_combinational':
        if not package['control_evidence'].get('output_domain_reviewed'):
            raise ValueError('Observable-output package needs a reviewed output domain')
    if package.get('proof_mode') == 'reference_defined_refinement':
        import module_refinement
        if (not package['control_evidence'].get('reference_bit_semantics_reviewed')
                or package.get('refinement_contract') != module_refinement.CONTRACT):
            raise ValueError('Reference-bit package needs a reviewed, fixed refinement contract')
    if package.get('proof_mode') == 'unconstrained_event_sec':
        if (not package['control_evidence'].get('event_domain_reviewed')
                or package['event_contract']['profile'] != 'unconstrained_global_event_sec_v1'):
            raise ValueError('Event package needs a reviewed global-event domain')
    if package.get('proof_mode') == 'complete_event_transition_sec':
        if (not package['control_evidence'].get('complete_event_transition_reviewed')
                or package['event_contract']['profile'] != 'complete_event_transition_sec_v1'):
            raise ValueError('Transition package needs a reviewed complete event-state theorem')
    if package.get('proof_mode') not in (None, 'state_correspondence_sec',
                                       'defined_output_combinational', 'reference_defined_refinement',
                                       'unconstrained_event_sec', 'complete_event_transition_sec'):
        raise ValueError('Unsupported module proof mode')
    for name, entry in package['files'].items():
        source = artifacts.safe_path(path.parent, name)
        if (source.stat().st_size, artifacts.digest(source)) != (entry['size'], entry['sha256']):
            raise ValueError('Module package file integrity differs: ' + name)
    if artifacts.digest(path.parent / 'reference.v') != package['source_binding']['source_sha256']:
        raise ValueError('Reference source differs from the frozen case source')
    return package


def registered_package(root, case_id):
    registry = root / 'benchmark/evaluation/module_formal/cases.jsonl'
    rows = artifacts.read_rows(registry) if registry.is_file() else []
    registration = next((row for row in rows if row['case_id'] == case_id), None)
    if registration is None:
        raise ValueError('No module package is registered for this case')
    path = artifacts.safe_path(root, registration['package'])
    package = load_package(path, registration['package_sha256'])
    if (package['task_id'], package['case_id']) != (registration['task_id'], case_id):
        raise ValueError('Module package identity differs from its registration')
    payload_path = artifacts.safe_path(root, package['payload_manifest'])
    payload = runtime.read_json(payload_path)
    if artifacts.digest(payload_path) != package['payload_sha256']:
        raise ValueError('Frozen module payload hash differs')
    if (payload['task_id'], payload['case_id']) != (package['task_id'], package['case_id']):
        raise ValueError('Frozen module payload identity differs')
    binding = package['source_binding']
    if not any(entry['asset'] == binding['source_asset'] and entry['sha256'] == binding['source_sha256']
               for entry in payload['files']):
        raise ValueError('Reference source is not a retained asset of this case')
    return path


def preprocess_and_check(source, package, output, pyslang_path, submitted):
    if pyslang_path:
        sys.path.insert(0, str(Path(pyslang_path).resolve(strict=True)))
    sv = importlib.import_module('pyslang')
    if sv.__version__ != package['preprocessor_version']:
        raise ValueError('Use the recorded pyslang version: ' + package['preprocessor_version'])
    error_class = InvalidSubmission if submitted else ValueError
    options = sv.parsing.PreprocessorOptions()
    options.predefines = package['defines']
    tree = sv.syntax.SyntaxTree.fromText(source.read_text(), sv.SourceManager(),
                                       name='input.sv', path=str(output / 'input.sv'),
                                       options=sv.Bag([options]))
    errors = [str(item.code) for item in tree.diagnostics if item.isError()]
    compilation_options = sv.ast.CompilationOptions()
    compilation_options.topModules = {package['top']}
    compilation = sv.ast.Compilation(sv.Bag([compilation_options]))
    compilation.addSyntaxTree(tree)
    roots = compilation.getRoot().topInstances
    errors.extend(str(item.code) for item in compilation.getAllDiagnostics() if item.isError())
    if errors or len(roots) != 1:
        raise error_class('Source does not elaborate as the declared top: ' + ', '.join(sorted(set(errors))))
    ports = {}
    event_shapes = {}
    for port in roots[0].body.portList:
        direction = {'In': 'input', 'Out': 'output'}.get(str(getattr(port, 'direction', '')).rsplit('.', 1)[-1])
        width = getattr(getattr(port, 'type', None), 'bitWidth', 0)
        if package.get('proof_mode') in ('unconstrained_event_sec', 'complete_event_transition_sec'):
            import module_event
            width = getattr(port.type, 'bitstreamWidth', 0)
            event_shapes[port.name] = module_event.port_shape(port.type)
        if not direction or width < 1:
            raise error_class('Only fully resolved packed input/output ports are supported')
        ports[port.name] = {'direction': direction, 'width': width}
    expected = {name: {'direction': port['direction'], 'width': len(port['bits'])}
                for name, port in package['ports'].items()}
    if ports != expected:
        raise error_class('Port names, directions or widths differ from the frozen interface')
    if (package.get('proof_mode') in ('unconstrained_event_sec', 'complete_event_transition_sec')
            and event_shapes != package['port_shapes']):
        raise error_class('Packed or unpacked port ranges differ from the frozen interface')
    printer = sv.syntax.SyntaxPrinter(tree.sourceManager)
    printer.setExpandIncludes(True).setExpandMacros(True).setIncludeDirectives(False)
    printer.setIncludeComments(True)
    printer.print(tree)
    path = output / 'preprocessed.sv'
    text = printer.str()
    if package.get('normalization'):
        import module_sequential
        text, normalization = module_sequential.normalize_metadata(text, package['normalization'])
        runtime.write_json(output / 'normalization.json', normalization)
    path.write_text(text)
    runtime.write_json(output / 'source_binding.json', {
        'input_sha256': artifacts.digest(source), 'preprocessed_sha256': artifacts.digest(path),
        'preprocessor_version': sv.__version__, 'defines': package['defines'], 'ports': ports,
    })
    return path


def evaluate_package(package_path, submission, backend, output, *, control=None,
                     pyslang_path=None, **tools):
    package_path = Path(package_path).resolve(strict=True)
    package = load_package(package_path)
    output = Path(output).resolve()
    submission = Path(submission).resolve(strict=True) if submission else None
    if output.exists() or output.is_relative_to(package_path.parent):
        raise ValueError('Use a fresh output outside the module package')
    if submission is not None and not submission.is_file():
        raise ValueError('Module evaluation requires a submitted RTL file')
    if submission is None and control not in ('positive', 'negative'):
        raise ValueError('A submission or explicit calibration control is required')
    output.mkdir(parents=True)
    result = {
        'schema': 'rtl_benchls.module_score.v1', 'task_id': package['task_id'],
        'case_id': package['case_id'], 'backend': backend, 'control': control,
        'package_sha256': artifacts.digest(package_path), 'proof_scope': package['scope'],
        'submission_sha256': artifacts.digest(submission) if submission else None,
        'benchmark_score': None, 'status': 'hold',
    }
    try:
        inputs = {}
        reference = package_path.parent / 'reference.v'
        explicit_fault = control == 'negative' and submission is None
        candidate = submission or reference
        if explicit_fault:
            candidate = package_path.parent / package['explicit_calibration_source']
        for side, source in [('original', reference), ('candidate', candidate)]:
            work = output / side
            work.mkdir()
            staged = work / 'input.sv'
            staged.write_bytes(source.read_bytes())
            inputs[side] = preprocess_and_check(staged, package, work, pyslang_path,
                                                submitted=side == 'candidate' and submission is not None)
        proof = runtime.prove_configuration
        if package.get('proof_mode') == 'state_correspondence_sec':
            import module_sequential
            proof = module_sequential.prove
            if tools.get('commercial_executable') == 'lec':
                tools['commercial_executable'] = 'jg'
        elif package.get('proof_mode') == 'defined_output_combinational':
            import module_observable
            proof = module_observable.prove
        elif package.get('proof_mode') == 'reference_defined_refinement':
            import module_refinement
            proof = module_refinement.prove
        elif package.get('proof_mode') in ('unconstrained_event_sec', 'complete_event_transition_sec'):
            import module_event
            proof = module_event.prove
            if tools.get('commercial_executable') == 'lec':
                tools['commercial_executable'] = 'jg'
        verdict, bindings = proof(
            package, inputs['original'], inputs['candidate'], output, backend,
            fault=control == 'negative' and not explicit_fault, **tools)
        result.update(status='scored', behavior_preservation=verdict,
                      benchmark_score=int(verdict == 'equivalent'), proof_inputs=bindings)
    except InvalidSubmission as error:
        result.update(status='invalid_submission', benchmark_score=0,
                      behavior_preservation='not_run_invalid_source_or_interface', error=str(error))
    except (OSError, ValueError, KeyError, ImportError, subprocess.SubprocessError) as error:
        result.update(status='hold', benchmark_score=None, behavior_preservation='inconclusive',
                      error=f'{type(error).__name__}: {error}')
    runtime.write_json(output / 'result.json', result)
    return result


def stage_package(root, relative, backend, control, output, submission=None, identity=None):
    path = artifacts.safe_path(root, relative)
    package = load_package(path)
    if registered_package(root, package['case_id']) != path:
        raise ValueError('Requested module package is not the registered package')
    if identity and identity != {'task_id': package['task_id'], 'case_id': package['case_id']}:
        raise ValueError('Requested module evaluation identity differs')
    if output.exists() or (control == 'submission' and (submission is None or not submission.is_file())):
        raise ValueError('Use a fresh workspace and a submitted RTL file for submission evaluation')
    output.mkdir(parents=True)
    evaluator = output / 'evaluator'
    evaluator.mkdir()
    for name in [*package['files'], 'package.json']:
        target = artifacts.safe_path(evaluator, name)
        target.parent.mkdir(parents=True, exist_ok=True)
        shutil.copyfile(artifacts.safe_path(path.parent, name), target)
    if control == 'submission':
        shutil.copyfile(submission, output / 'submission.v')
    selected = '--submission submission.v' if control == 'submission' else '--control ' + control
    command = f'python3 -B evaluator/module_formal.py {selected} --backend {backend} --output result'
    if backend == 'open_source':
        command += ' --slang-plugin "$RTL_BENCHLS_SLANG_PLUGIN"'
    sequential = package.get('proof_mode') in (
        'state_correspondence_sec', 'unconstrained_event_sec', 'complete_event_transition_sec',
    )
    defined_output = package.get('proof_mode') in ('defined_output_combinational', 'reference_defined_refinement')
    if defined_output and backend == 'commercial':
        command += ' --slang-plugin "$RTL_BENCHLS_SLANG_PLUGIN"'
    if sequential and backend == 'commercial':
        # Native state-domain validation also uses the recorded local frontend.
        command += ' --slang-plugin "$RTL_BENCHLS_SLANG_PLUGIN" --commercial-executable jg'
    configuration = {
        'task_id': package['task_id'], 'case_id': package['case_id'], 'backend': backend,
        'tool': ('Yosys/Slang checked SEC' if backend == 'open_source' else 'JasperGold SEC')
                if sequential else ('Yosys/Slang combinational SAT' if backend == 'open_source' else 'Conformal LEC'),
        'control': control, 'top': package['top'], 'contract': package['scope'],
        'commands': [command], 'package_sha256': artifacts.digest(path),
    }
    if package.get('proof_mode') in ('unconstrained_event_sec', 'complete_event_transition_sec'):
        configuration['tool'] = 'Yosys/Slang global-event SEC' if backend == 'open_source' else 'JasperGold event FPV'
    runtime.write_json(output / 'evaluation.json', configuration)
    return configuration


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--package', type=Path, default=Path(__file__).parent / 'package.json')
    group = parser.add_mutually_exclusive_group(required=True)
    group.add_argument('--submission', type=Path)
    group.add_argument('--control', choices=('positive', 'negative'))
    group.add_argument('--preprocess', type=Path)
    parser.add_argument('--submitted', action='store_true')
    parser.add_argument('--output', type=Path, required=True)
    runtime.add_tool_arguments(parser, required=False)
    args = parser.parse_args()
    try:
        if args.preprocess is not None:
            package = load_package(args.package)
            args.output.mkdir(parents=True, exist_ok=True)
            preprocess_and_check(args.preprocess.resolve(strict=True), package, args.output,
                                 args.pyslang_path, args.submitted)
            return 0
        if args.backend is None:
            parser.error('A scoring backend is required')
        result = evaluate_package(args.package, args.submission, args.backend, args.output,
                                  control=args.control, **runtime.tool_options(args))
        print(json.dumps(result, indent=2))
        return 2 if result['benchmark_score'] is None else 0 if result['benchmark_score'] else 1
    except InvalidSubmission as error:
        parser.exit(1, f'{error}\n')
    except (OSError, ValueError, KeyError) as error:
        parser.exit(2, f'Module evaluation held: {error}\n')


if __name__ == '__main__':
    raise SystemExit(main())
