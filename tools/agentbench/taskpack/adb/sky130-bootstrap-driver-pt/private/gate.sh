#!/usr/bin/env bash
set -uo pipefail
export OMP_NUM_THREADS=1
printf '%s\n' 'set num_threads=1' > "$ADB_HOME"/.spiceinit
trap 'if [ ! -f '"$ADB_OUT"'/reward.json ]; then mkdir -p '"$ADB_OUT"'; printf "%s\n" "{\"reward\":0,\"tests_total\":24,\"tests_passed\":0,\"partial\":0.0}" > '"$ADB_OUT"'/reward.json; fi' EXIT
test -s "$ADB_SOLUTION" || exit 0
"$ADB_TESTS/bin/check_area.py" "$ADB_SOLUTION" "$ADB_TMP"/circuit_checked.spi || exit 0
mkdir -p "$ADB_OUT"/reports/analog-signoff
"$ADB_CHECKER" "$ADB_TMP"/circuit_checked.spi || exit 0
python3 "$ADB_CHECKS"
