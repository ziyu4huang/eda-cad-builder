#!/usr/bin/env sh
trap 'if [ ! -f '"$ADB_OUT"'/reward.json ]; then mkdir -p '"$ADB_OUT"'; printf "%s\n" "{\"reward\":0,\"tests_total\":6,\"tests_passed\":0,\"partial\":0.0}" > '"$ADB_OUT"'/reward.json; fi' EXIT
test -s "$ADB_SOLUTION" || exit 0
"$ADB_CHECKER" "$ADB_SOLUTION" --allow-ideal C \
    --require-subcircuit pll_charge_pump vss iref up dn vdd vout || exit 0
python3 "$ADB_CHECKS"
