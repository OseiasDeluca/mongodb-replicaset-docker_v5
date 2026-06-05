#!/usr/bin/env bash
set -eu
set -o pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
# shellcheck source=lib/common.sh
. "$SCRIPT_DIR/lib/common.sh"
require_ubuntu_like

echo "=== Check ==="
_common_load_os
echo "Distro: ${WSL_DISTRO_NAME_PRETTY} (${WSL_DISTRO_NAME:-?})"
echo "Pasta:  $(pwd)"

if resolve_docker_cli; then
  echo "Docker: $("$DOCKER_BIN" --version | head -n1)"
  echo "Compose: $("$DOCKER_BIN" compose version 2>/dev/null | head -n1)"
  echo "Cliente: $DOCKER_BIN"
  echo "Daemon:  OK"
  exit 0
fi
exit 1
