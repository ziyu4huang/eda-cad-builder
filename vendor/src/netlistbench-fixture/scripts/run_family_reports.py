#!/usr/bin/env python3

import argparse
import json
import subprocess
from datetime import datetime, timezone
from pathlib import Path


def now_iso() -> str:
    return datetime.now(timezone.utc).replace(microsecond=0).isoformat().replace('+00:00', 'Z')


def run_cmd(cmd: list[str]) -> None:
    subprocess.run(cmd, check=True)


def is_equivalence_family(name: str) -> bool:
    return 'equivalence_judgment' in name


def main() -> int:
    parser = argparse.ArgumentParser(
        description='Build per-family reports and one overall report for a run root.'
    )
    parser.add_argument('run_root', help='Root run directory containing per-family subdirectories')
    parser.add_argument('--cases-root', required=True, help='Root cases directory containing per-family case-set directories')
    parser.add_argument('--output-format', choices=['spice', 'pyspice', 'ir'], default='spice', help='Output format for non-equivalence families')
    parser.add_argument('--pretty', action='store_true', help='Pretty-print generated report JSON files')
    args = parser.parse_args()

    run_root = Path(args.run_root)
    cases_root = Path(args.cases_root)

    if not run_root.is_dir():
        raise SystemExit(f'run_root does not exist or is not a directory: {run_root}')
    if not cases_root.is_dir():
        raise SystemExit(f'cases_root does not exist or is not a directory: {cases_root}')

    family_dirs = sorted([p for p in run_root.iterdir() if p.is_dir()])
    if not family_dirs:
        raise SystemExit(f'No family directories found under {run_root}')

    family_results: list[dict] = []

    for family_dir in family_dirs:
        family = family_dir.name
        case_root = cases_root / family / 'cases'
        if not case_root.is_dir():
            raise SystemExit(f'Case root not found for family {family}: {case_root}')

        if is_equivalence_family(family):
            cmd = [
                'python3', 'scripts/run_equivalence_benchmark.py',
                str(family_dir), '--case-root', str(case_root),
            ]
            evaluator = 'equivalence'
        else:
            cmd = [
                'python3', 'scripts/run_ir_benchmark.py',
                str(family_dir), '--case-root', str(case_root), '--output-format', args.output_format,
            ]
            evaluator = 'ir'

        if args.pretty:
            cmd.append('--pretty')

        run_cmd(cmd)

        report_path = family_dir / 'report.json'
        report = json.loads(report_path.read_text(encoding='utf-8'))
        summary = report['summary']
        family_results.append(
            {
                'family': family,
                'evaluator': evaluator,
                'total_cases': summary['total_cases'],
                'passed_cases': summary['passed_cases'],
                'failed_cases': summary['failed_cases'],
                'pass_rate': summary['pass_rate'],
                'bucket_summary': summary.get('bucket_summary', {}),
                'report_path': str(report_path),
            }
        )

    total_cases = sum(x['total_cases'] for x in family_results)
    passed_cases = sum(x['passed_cases'] for x in family_results)
    failed_cases = sum(x['failed_cases'] for x in family_results)

    # Aggregate bucket_summary across all families
    overall_buckets: dict[str, dict] = {}
    for fr in family_results:
        bsum = (fr.get('bucket_summary') or {})
        for b, counts in bsum.items():
            if b not in overall_buckets:
                overall_buckets[b] = {'total': 0, 'passed': 0, 'failed': 0}
            overall_buckets[b]['total'] += counts.get('total', 0)
            overall_buckets[b]['passed'] += counts.get('passed', 0)
            overall_buckets[b]['failed'] += counts.get('failed', 0)
    for b in overall_buckets:
        t = overall_buckets[b]['total']
        overall_buckets[b]['pass_rate'] = round(overall_buckets[b]['passed'] / t, 4) if t else 0.0

    overall = {
        'run_root': str(run_root),
        'cases_root': str(cases_root),
        'generated_at': now_iso(),
        'summary': {
            'total_cases': total_cases,
            'passed_cases': passed_cases,
            'failed_cases': failed_cases,
            'pass_rate': (passed_cases / total_cases) if total_cases else 0.0,
            'bucket_summary': overall_buckets,
        },
        'family_results': family_results,
    }

    overall_path = run_root / 'overall_report.json'
    indent = 2 if args.pretty else None
    overall_path.write_text(json.dumps(overall, indent=indent) + '\n', encoding='utf-8')

    print(json.dumps({'overall_report': str(overall_path), 'summary': overall['summary']}, indent=2 if args.pretty else None))
    return 0


if __name__ == '__main__':
    raise SystemExit(main())
