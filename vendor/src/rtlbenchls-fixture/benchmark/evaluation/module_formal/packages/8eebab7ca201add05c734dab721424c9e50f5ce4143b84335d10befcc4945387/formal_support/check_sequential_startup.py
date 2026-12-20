#!/usr/bin/env python3
"""Check observation steps preceding the retained temporal-induction proof.

Yosys -tempinduct proves the property after the steps given by -seq. A separate
finite proof checks those startup observations. No-reset review distinguishes an
undefined reference from a functional counterexample and does not require an
auxiliary state invariant to hold before its induction window.
"""

import hashlib
import json
from pathlib import Path
import re
import shutil

import run_reset_sec as support


def verify(proof_folder, mode, output, yosys, timeout=30):
    proof_folder, output = Path(proof_folder), Path(output)
    output.mkdir(parents=True, exist_ok=True)
    if (output / 'result.json').exists():
        raise ValueError('Use a new directory for changed startup evidence')
    result = {'startup_checked': False, 'equivalent': None, 'counterexample': False,
              'runner_sha256': hashlib.sha256(Path(__file__).read_bytes()).hexdigest(),
              'mode': mode}
    try:
        script = (proof_folder / 'proof.ys').read_text()
        lines = script.splitlines()
        commands = [line for line in lines if line.startswith('sat ')]
        if len(commands) != 1:
            raise ValueError('Expected one retained SAT command')
        retained = commands[0]
        if '-tempinduct' not in retained:
            raise ValueError('Retained proof is not the expected temporal-induction flow')
        finite = re.sub(r'\s+-tempinduct\b', '', retained)
        finite = re.sub(r'\s+-maxsteps\s+\d+', '', finite)
        finite = re.sub(r'\s+-dump_json\s+\S+', '', finite)
        for path in proof_folder.iterdir():
            if path.is_file() and path.suffix in ('.v', '.sv', '.json'):
                shutil.copy2(path, output / path.name)
        checks = [('outputs', None)]
        if mode == 'state_correspondence_sec':
            finite = finite.replace(' -prove-asserts', '')
            checks = [('reference', 'reference_defined'), ('outputs', 'outputs_equal')]
        for name, signal in checks:
            command = finite
            if signal:
                command += ' -prove ' + signal + ' 1'
            command += f' -dump_vcd {name}_witness.vcd'
            prepared = '\n'.join(command if line == retained else line for line in lines) + '\n'
            (output / (name + '.ys')).write_text(prepared)
            code, log = support.run_stage(yosys, name + '.ys', output, timeout, name)
            passed = code == 0 and 'SAT proof finished - no model found: SUCCESS!' in log
            counterexample = ('SAT proof finished - model found: FAIL!' in log
                              and (output / (name + '_witness.vcd')).exists())
            if name == 'reference':
                result['reference_domain_defined'] = passed
                if not passed:
                    raise ValueError('Reference output domain is undefined or unproven during startup')
            else:
                result.update(startup_checked=passed or counterexample,
                              equivalent=True if passed else False if counterexample else None,
                              counterexample=counterexample)
                if not passed and not counterexample:
                    raise ValueError('Startup observation proof is inconclusive')
    except Exception as error:
        result['hold'] = str(error)
    result['artifact_sha256'] = {
        path.name: hashlib.sha256(path.read_bytes()).hexdigest()
        for path in output.iterdir() if path.is_file() and path.name != 'result.json'
    }
    (output / 'result.json').write_text(json.dumps(result, indent=2) + '\n')
    return result
