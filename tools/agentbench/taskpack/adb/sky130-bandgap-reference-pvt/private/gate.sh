#!/bin/bash
set -uo pipefail
export OMP_NUM_THREADS=1
printf '%s\n' 'set num_threads=1' > "$ADB_HOME"/.spiceinit
trap 'if [ ! -f '"$ADB_OUT"'/reward.json ]; then mkdir -p '"$ADB_OUT"'; printf "%s\n" "{\"reward\":0,\"tests_total\":12,\"tests_passed\":0,\"partial\":0.0}" > '"$ADB_OUT"'/reward.json; fi' EXIT

if [ ! -s "$ADB_SOLUTION" ]; then
    mkdir -p "$ADB_OUT"
    printf '%s\n' '{"reward":0,"tests_total":12,"tests_passed":0,"partial":0.0}' > "$ADB_OUT"/reward.json
    exit 0
fi
mkdir -p "$ADB_OUT"/reports/analog-signoff

"$ADB_CHECKER" "$ADB_SOLUTION" --allow-ideal R C || exit 0
python3 "$ADB_CHECKS"
