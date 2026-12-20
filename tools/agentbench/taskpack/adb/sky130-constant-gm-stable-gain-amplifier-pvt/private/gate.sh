#!/bin/bash
set -uo pipefail
mkdir -p "$ADB_OUT"
rm -f "$ADB_OUT"/reward.json "$ADB_OUT"/new-ctrf.json
trap 'if [ ! -f '"$ADB_OUT"'/reward.json ]; then mkdir -p '"$ADB_OUT"'; printf "%s\n" "{\"reward\":0,\"tests_total\":9,\"tests_passed\":0,\"partial\":0.0}" > '"$ADB_OUT"'/reward.json; fi' EXIT

if [ ! -s "$ADB_SOLUTION" ]; then
    mkdir -p "$ADB_OUT"
    printf '%s\n' '{"reward":0,"tests_total":9,"tests_passed":0,"partial":0.0}' > "$ADB_OUT"/reward.json
    exit 0
fi

"$ADB_CHECKER" "$ADB_SOLUTION" --allow-ideal R C || exit 0
python3 "$ADB_CHECKS"
