#!/usr/bin/env bash
# tools/test-linux-docker.sh — 在 ubuntu 容器中驗證「離線機前置清單」足夠
# 階段一(有網路):安裝 docs/offline-rebuild.md 宣稱的前置 → commit 成映像
# 階段二(--network none):純離線跑 tools/build.sh(任何網路存取都會失敗)
set -e
cd "$(dirname "$0")/.."
IMAGE="${IMAGE:-ubuntu:24.04}"
STAGED="oss-eda-ubuntu-prereq:latest"
CID="oss-eda-prereq-tmp"

if ! docker image inspect "$STAGED" >/dev/null 2>&1; then
    echo "== 階段一:準備前置映像($IMAGE → $STAGED)=="
    docker rm -f "$CID" >/dev/null 2>&1 || true
    docker run -d --name "$CID" "$IMAGE" sleep infinity >/dev/null
    docker exec "$CID" bash -c '
        export DEBIAN_FRONTEND=noninteractive
        apt-get update -qq
        apt-get install -y -qq --no-install-recommends \
            build-essential cmake python3 perl xz-utils ca-certificates >/dev/null
        echo "前置工具:"; for t in cc c++ make cmake python3 perl tar xz; do command -v "$t"; done
    '
    docker commit "$CID" "$STAGED" >/dev/null
    docker rm -f "$CID" >/dev/null
fi

echo "== 階段二:斷網離線建置 =="
docker run --rm \
    -v "$(pwd)":/work -w /work \
    --network none \
    "$STAGED" bash -c '
set -e
echo "== 前置檢查(離線)=="
for t in cc c++ make cmake python3 perl bash tar xz; do
    command -v "$t" >/dev/null || { echo "MISSING: $t"; exit 3; }
done
tools/build.sh
tools/verify.sh
'
