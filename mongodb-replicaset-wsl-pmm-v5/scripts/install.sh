#!/usr/bin/env bash
# Instalação completa do zero (rode após clean-all.sh)
set -eu
set -o pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
cd "$(cd "$SCRIPT_DIR/.." && pwd)"

# shellcheck source=lib/common.sh
. "$SCRIPT_DIR/lib/common.sh"
require_ubuntu_like

run() { echo ""; echo ">>> $*"; "$@"; }

echo "=============================================="
echo " INSTALAÇÃO — mongodb-replicaset-wsl-pmm-v5"
echo "=============================================="

[[ -f "$SCRIPT_DIR/fix-line-endings.sh" ]] && run bash "$SCRIPT_DIR/fix-line-endings.sh"
run bash "$SCRIPT_DIR/check-env.sh"

echo ""
echo "Subindo MongoDB + PMM Server + PMM Client..."
docker_compose up -d mongo1 mongo2 mongo3 pmm-server
echo "Aguardando pmm-server (até ~2 min)..."
i=0
while [[ "$i" -lt 50 ]]; do
  if docker_compose ps pmm-server 2>/dev/null | grep -q healthy; then break; fi
  sleep 3
  i=$((i + 1))
done
docker_compose up -d pmm-client

echo "Aguardando MongoDB (45s)..."
sleep 45

run bash "$SCRIPT_DIR/init-replicaset.sh"
run bash "$SCRIPT_DIR/pmm-setup.sh"

echo ""
docker_compose ps
echo ""
echo "=============================================="
echo " PMM:     http://localhost:8080"
echo " MongoDB: mongodb://localhost:27017,localhost:27018,localhost:27019/?replicaSet=rs0"
echo "=============================================="
