#!/usr/bin/env bash
# Aguarda pmm-agent (setup automático) e registra os 3 nós MongoDB
set -eu
set -o pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
cd "$(cd "$SCRIPT_DIR/.." && pwd)"

# shellcheck source=lib/common.sh
. "$SCRIPT_DIR/lib/common.sh"
require_ubuntu_like
resolve_docker_cli
load_env

echo "=== PMM Setup ==="

if ! "$DOCKER_BIN" ps --format '{{.Names}}' | grep -qx pmm-server; then
  echo "ERRO: pmm-server não está rodando."
  exit 1
fi

if ! "$DOCKER_BIN" ps --format '{{.Names}}' | grep -qx pmm-client; then
  echo "Subindo pmm-client..."
  docker_compose up -d pmm-client
fi

echo "Aguardando pmm-server:8443..."
i=0
while [[ "$i" -lt 30 ]]; do
  if "$DOCKER_BIN" exec pmm-client curl -k -fsS https://pmm-server:8443/ >/dev/null 2>&1; then
    break
  fi
  sleep 3
  i=$((i + 1))
done

echo "Aguardando pmm-agent (setup automático)..."
if ! "$DOCKER_BIN" exec pmm-client pmm-admin status --wait=120s 2>/dev/null; then
  echo "Setup automático falhou — tentando manual..."
  "$DOCKER_BIN" exec pmm-client pmm-agent setup \
    --config-file=/usr/local/percona/pmm/config/pmm-agent.yaml \
    --server-address=pmm-server:8443 \
    --server-username="$PMM_ADMIN_USER" \
    --server-password="$PMM_ADMIN_PASSWORD" \
    --server-insecure-tls
  "$DOCKER_BIN" exec pmm-client pmm-admin status --wait=90s
fi

echo ""
echo "Registrando MongoDB..."
for spec in "mongo-rs-1:mongo1" "mongo-rs-2:mongo2" "mongo-rs-3:mongo3"; do
  name="${spec%%:*}"
  host="${spec##*:}"
  if "$DOCKER_BIN" exec pmm-client pmm-admin list 2>/dev/null | grep -q "$name"; then
    echo "  $name já registrado"
  else
    "$DOCKER_BIN" exec pmm-client pmm-admin add mongodb \
      --service-name="$name" --host="$host" --port=27017 --query-source=profiler
    echo "  registrado: $name"
  fi
done

echo ""
"$DOCKER_BIN" exec pmm-client pmm-admin list
echo "PMM UI: http://localhost:8080"
