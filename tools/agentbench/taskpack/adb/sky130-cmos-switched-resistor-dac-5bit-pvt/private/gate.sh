#!/usr/bin/env sh
export OMP_NUM_THREADS=1
printf '%s\n' 'set num_threads=1' > "$ADB_HOME"/.spiceinit
trap 'if [ ! -f '"$ADB_OUT"'/reward.json ]; then mkdir -p '"$ADB_OUT"'; printf "%s\n" "{\"reward\":0,\"tests_total\":8,\"tests_passed\":0,\"partial\":0.0}" > '"$ADB_OUT"'/reward.json; fi' EXIT
test -s "$ADB_SOLUTION" || exit 0
grep -Eiq '^[[:space:]]*[.]subckt[[:space:]]+switched_resistor_dac_5bit[[:space:]]+vss[[:space:]]+b0[[:space:]]+b1[[:space:]]+b2[[:space:]]+b3[[:space:]]+b4[[:space:]]+vdd[[:space:]]+vout[[:space:]]*([$;].*)?$' "$ADB_SOLUTION" \
    || { printf '%s\n' "$ADB_SOLUTION"': required top-level interface not found'; exit 0; }
"$ADB_CHECKER" "$ADB_SOLUTION" || exit 0
python3 "$ADB_CHECKS"
