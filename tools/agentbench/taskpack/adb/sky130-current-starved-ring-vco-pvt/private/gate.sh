#!/usr/bin/env sh

mkdir -p "$ADB_OUT"
rm -f "$ADB_OUT"/reward.json "$ADB_OUT"/new-ctrf.json
test -e "$ADB_SOLUTION" || true
python3 "$ADB_CHECKS"
