#!/usr/bin/env bash
# tools/ci-contract.sh — 離線契約的 CI 版(.github/workflows/offline-contract.yml 呼叫;iteration2-plan E)
#
#   tools/ci-contract.sh          # 全部檢查;任一失敗 → rc 1(逐一跑完,不只報第一個)
#
# 與 tools/audit-offline.sh 的差別:這是「不 build、不 init submodule」的最小契約集 —
#   license-lint(selftest + lint)、submodule-lint(selftest + lint;比 index gitlink,不需 init)、
#   verify-gates static / platform-rows、skill-lint、audit-offline.sh(external mirror 缺 → SKIP 帶理由)。
# 2026-12-27 的兩個 Linux-only 假紅(coverage-gen awk 走訪順序、lint 假設容器有 git)只要 push 就會被
# 這裡的 ubuntu job 抓到一半(awk 順序);另一半(容器無 git)靠 tools/baseline.sh linux-audit。
# 純 bash;macOS / ubuntu runner 皆可;不觸網(鐵 1)。本檔不得改變任何判定 — 只是把既有閘排成一列。
set -uo pipefail
cd "$(dirname "$0")/.." || exit 2
rc=0
step() { # step <name> <cmd...>
    local name="$1"; shift
    echo "== ci-contract: $name"
    if "$@"; then echo "   ok: $name"; else echo "   FAIL: $name"; rc=1; fi
}
step "license-lint --selftest" tools/license-lint.sh --selftest
step "license-lint"           tools/license-lint.sh
step "submodule-lint --selftest" tools/submodule-lint.sh --selftest
step "submodule-lint"         tools/submodule-lint.sh
step "verify-gates static"    tools/verify-gates.sh static
step "verify-gates platform-rows" tools/verify-gates.sh platform-rows
step "skill-lint"             tools/skill-lint.sh
step "audit-offline"          tools/audit-offline.sh
if [ "$rc" -eq 0 ]; then echo "ci-contract: GREEN (8 checks)"; else echo "ci-contract: RED (>= 1 check failed)"; fi
exit $rc
