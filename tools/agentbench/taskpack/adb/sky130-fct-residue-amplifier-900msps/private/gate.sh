#!/usr/bin/env sh

write_zero_reward() {
    test -f "$ADB_OUT"/reward.json || {
        mkdir -p "$ADB_OUT"
        printf "%s\n" '{"reward":0,"tests_total":13,"tests_passed":0,"partial":0.0}' > "$ADB_OUT"/reward.json
    }
}

trap write_zero_reward EXIT
trap 'write_zero_reward; exit 143' HUP INT TERM

test -s "$ADB_SOLUTION" || exit 0
"$ADB_CHECKER" "$ADB_SOLUTION" --allow-ideal C || exit 0
python3 "$ADB_CHECKS"
