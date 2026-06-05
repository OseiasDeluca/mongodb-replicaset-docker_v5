#!/usr/bin/env bash
# Apaga TUDO do lab: containers, volumes, redes órfãs
set -eu
set -o pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
cd "$(cd "$SCRIPT_DIR/.." && pwd)"

# shellcheck source=lib/common.sh
. "$SCRIPT_DIR/lib/common.sh"
resolve_docker_cli || exit 1

echo "=============================================="
echo " LIMPEZA TOTAL — MongoDB + PMM"
echo " Pasta: $(pwd)"
echo "=============================================="
echo ""
echo "Remove: mongo-rs-1/2/3, pmm-server, pmm-client"
echo "        volumes de dados e config do PMM"
echo ""

if [[ "${FORCE:-}" != "1" ]]; then
  printf "Confirma apagar TUDO? Digite SIM: "
  read -r ans
  if [[ "$ans" != "SIM" ]]; then
    echo "Cancelado."
    exit 0
  fi
fi

echo ""
echo ">>> Parando e removendo containers nomeados..."
for c in mongo-rs-1 mongo-rs-2 mongo-rs-3 pmm-server pmm-client; do
  "$DOCKER_BIN" rm -f "$c" 2>/dev/null && echo "  removido: $c" || true
done

echo ""
echo ">>> docker compose down -v --remove-orphans..."
docker_compose down -v --remove-orphans 2>/dev/null || true

echo ""
echo ">>> Removendo volumes do projeto (se existirem)..."
for v in \
  mongodb-replicaset-wsl-pmm-v5_mongo1-data \
  mongodb-replicaset-wsl-pmm-v5_mongo2-data \
  mongodb-replicaset-wsl-pmm-v5_mongo3-data \
  mongodb-replicaset-wsl-pmm-v5_pmm-server-data \
  mongodb-replicaset-wsl-pmm-v5_pmm-client-data \
  mongodb-replicaset-wsl-pmm-new_mongo1-data \
  mongodb-replicaset-wsl-pmm-new_mongo2-data \
  mongodb-replicaset-wsl-pmm-new_mongo3-data \
  mongodb-replicaset-wsl-pmm-new_pmm-server-data \
  mongodb-replicaset-wsl-pmm-new_pmm-client-data \
  mongodb-replicaset-wsl-pmm-v2_mongo1-data \
  mongodb-replicaset-wsl-pmm-v2_mongo2-data \
  mongodb-replicaset-wsl-pmm-v2_mongo3-data \
  mongodb-replicaset-wsl-pmm-v2_pmm-server-data \
  mongodb-replicaset-wsl-pmm-v2_pmm-client-data \
  mongodb-replicaset-wsl-pmm_mongo1-data \
  mongodb-replicaset-wsl-pmm_mongo2-data \
  mongodb-replicaset-wsl-pmm_mongo3-data \
  mongodb-replicaset-wsl-pmm_pmm-data \
  mongodb-replicaset-wsl-pmm_pmm-server-data \
  mongodb-replicaset-wsl-pmm_pmm-client-data; do
  "$DOCKER_BIN" volume rm "$v" 2>/dev/null && echo "  volume: $v" || true
done

echo ""
echo ">>> Containers restantes (mongo/pmm):"
"$DOCKER_BIN" ps -a --format "table {{.Names}}\t{{.Status}}" 2>/dev/null | grep -E 'mongo|pmm|NAMES' || echo "  (nenhum)"

echo ""
echo "Limpeza concluída. Próximo: bash scripts/install.sh"
