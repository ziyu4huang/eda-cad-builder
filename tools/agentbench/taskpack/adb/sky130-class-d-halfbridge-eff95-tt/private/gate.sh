#!/usr/bin/env bash
set -uo pipefail
export OMP_NUM_THREADS=1
printf '%s\n' 'set num_threads=1' > "$ADB_HOME"/.spiceinit
trap 'if [ ! -f '"$ADB_OUT"'/reward.json ]; then mkdir -p '"$ADB_OUT"'; printf "%s\n" "{\"reward\":0,\"tests_total\":5,\"tests_passed\":0,\"partial\":0.0}" > '"$ADB_OUT"'/reward.json; fi' EXIT
test -s "$ADB_SOLUTION" || exit 0
mkdir -p "$ADB_OUT"/reports/analog-signoff
# Power/efficiency sanity (P_in>0, finite, eta<=100%) is enforced inside verify.py.
"$ADB_CHECKER" "$ADB_SOLUTION" || exit 0
python3 "$ADB_CHECKS"
