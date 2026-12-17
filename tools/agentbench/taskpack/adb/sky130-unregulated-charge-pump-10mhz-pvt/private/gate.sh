#!/usr/bin/env sh
set -u

export OMP_NUM_THREADS=1
printf '%s\n' 'set num_threads=1' > "$ADB_HOME"/.spiceinit
mkdir -p "$ADB_OUT"
rm -f "$ADB_OUT"/reward.json "$ADB_OUT"/new-ctrf.json
trap 'if [ ! -f '"$ADB_OUT"'/reward.json ]; then printf "%s\n" "{\"reward\":0,\"tests_total\":4,\"tests_passed\":0,\"partial\":0.0}" > '"$ADB_OUT"'/reward.json; fi' EXIT

test -s "$ADB_SOLUTION" || exit 0
"$ADB_CHECKER" "$ADB_SOLUTION" --require-subcircuit charge_pump_unregulate AVDD AVSS CLK EN VOUT --enforce-sky130-geometry || exit 0
python3 "$ADB_CHECKS"
