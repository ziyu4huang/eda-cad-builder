#!/usr/bin/env bash
# hlscpp-run verifier shim — HLS-Eval C/C++ kernel 題:編譯 + 官方 self-checking TB 執行 rc==0
# (上游 comparison kind = exit_code 的語義;不需 Vitis)。實作與 env 契約見
# tools/agentbench/hls-eval_verify_hlscpp.sh 表頭。verifier 的 cwd 是 rundir。
set -e
exec bash "$(cd "$(dirname "$0")" && pwd)/../hls-eval_verify_hlscpp.sh"
