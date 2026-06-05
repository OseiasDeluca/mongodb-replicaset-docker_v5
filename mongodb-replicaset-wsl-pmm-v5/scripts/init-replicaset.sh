#!/usr/bin/env bash
set -eu
set -o pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
# shellcheck source=lib/common.sh
. "$SCRIPT_DIR/lib/common.sh"
require_ubuntu_like
resolve_docker_cli

echo "Aguardando mongo-rs-1..."
wait_healthy mongo-rs-1 60 || true

"$DOCKER_BIN" cp "$SCRIPT_DIR/init-replicaset.js" mongo-rs-1:/tmp/init-replicaset.js
"$DOCKER_BIN" exec mongo-rs-1 mongosh --quiet --file /tmp/init-replicaset.js

echo ""
"$DOCKER_BIN" exec mongo-rs-1 mongosh --quiet --eval \
  "rs.status().members.forEach(m => print(m.name + ' -> ' + m.stateStr))"
