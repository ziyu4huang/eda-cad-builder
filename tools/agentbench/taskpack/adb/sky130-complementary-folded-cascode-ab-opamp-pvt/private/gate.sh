#!/usr/bin/env sh
export OMP_NUM_THREADS=1
printf '%s\n' 'set num_threads=1' > "$ADB_HOME"/.spiceinit
mkdir -p "$ADB_OUT"
rm -f "$ADB_OUT"/reward.json "$ADB_OUT"/new-ctrf.json
trap 'if [ ! -f '"$ADB_OUT"'/reward.json ]; then printf "%s\n" "{\"reward\":0,\"tests_total\":14,\"tests_passed\":0,\"partial\":0.0}" > '"$ADB_OUT"'/reward.json; fi' EXIT
test -s "$ADB_SOLUTION" || exit 0
grep -Eiq '^[[:space:]]*[.]subckt[[:space:]]+complementary_folded_cascode_ab_opamp[[:space:]]+vss[[:space:]]+iref[[:space:]]+vdd[[:space:]]+vinn[[:space:]]+vinp[[:space:]]+vout[[:space:]]*([$;].*)?$' "$ADB_SOLUTION" \
    || { printf '%s\n' "$ADB_SOLUTION"': required top-level interface not found'; exit 0; }
"$ADB_CHECKER" "$ADB_SOLUTION" --allow-ideal R C || exit 0
python3 "$ADB_CHECKS"
