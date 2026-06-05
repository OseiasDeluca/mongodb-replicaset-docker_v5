#!/usr/bin/env bash
set -eu
set -o pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
cd "$(cd "$SCRIPT_DIR/.." && pwd)"
# shellcheck source=lib/common.sh
. "$SCRIPT_DIR/lib/common.sh"
require_ubuntu_like

case "${1:-help}" in
  clean)   bash "$SCRIPT_DIR/clean-all.sh" ;;
  install) bash "$SCRIPT_DIR/install.sh" ;;
  pmm)     bash "$SCRIPT_DIR/pmm-setup.sh" ;;
  init)    bash "$SCRIPT_DIR/init-replicaset.sh" ;;
  check)   bash "$SCRIPT_DIR/check-env.sh" ;;
  status)
    resolve_docker_cli
    "$DOCKER_BIN" exec mongo-rs-1 mongosh --quiet --eval "rs.status()"
    ;;
  ps)      docker_compose ps ;;
  down)    docker_compose down ;;
  *)
    echo "Uso: bash scripts/run.sh {clean|install|pmm|init|check|status|ps|down}"
    echo ""
    echo "  clean    Apaga containers e volumes (pede confirmação)"
    echo "  install  Instalação completa do zero"
    echo "  pmm      Só (re)configura PMM + registra MongoDB"
    ;;
esac
