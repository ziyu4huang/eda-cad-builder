#!/usr/bin/env sh
set -u

export OMP_NUM_THREADS=1
printf '%s\n' 'set num_threads=1' > "$ADB_HOME"/.spiceinit
mkdir -p "$ADB_OUT"
rm -f "$ADB_OUT"/reward.json "$ADB_OUT"/new-ctrf.json
trap 'if [ ! -f '"$ADB_OUT"'/reward.json ]; then printf "%s\n" "{\"reward\":0,\"tests_total\":5,\"tests_passed\":0,\"partial\":0.0}" > '"$ADB_OUT"'/reward.json; fi' EXIT

test -s "$ADB_SOLUTION" || exit 0
"$ADB_CHECKER" "$ADB_SOLUTION" --require-subcircuit input_mux_8to1 AVDD AVSS 'S\<2\>' 'S\<1\>' 'S\<0\>' 'VIN\<7\>' 'VIN\<6\>' 'VIN\<5\>' 'VIN\<4\>' 'VIN\<3\>' 'VIN\<2\>' 'VIN\<1\>' 'VIN\<0\>' VO --enforce-sky130-geometry || exit 0
python3 "$ADB_CHECKS"
