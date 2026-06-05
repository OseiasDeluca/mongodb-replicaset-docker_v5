_common_load_os() {
  WSL_DISTRO_ID=""
  WSL_DISTRO_NAME_PRETTY=""
  if [[ -f /etc/os-release ]]; then
    # shellcheck disable=SC1091
    . /etc/os-release
    WSL_DISTRO_ID="${ID:-unknown}"
    WSL_DISTRO_NAME_PRETTY="${PRETTY_NAME:-$ID}"
  fi
}

is_docker_desktop_distro() {
  case "${WSL_DISTRO_NAME:-}" in
    docker-desktop|docker-desktop-data) return 0 ;;
  esac
  return 1
}

print_wrong_distro_help() {
  echo "Use terminal Ubuntu (wsl --set-default Ubuntu), não docker-desktop."
}

resolve_docker_cli() {
  if [[ -n "${DOCKER_BIN:-}" ]]; then return 0; fi
  if command -v docker >/dev/null 2>&1 && docker info >/dev/null 2>&1; then
    DOCKER_BIN=docker
    return 0
  fi
  if command -v docker.exe >/dev/null 2>&1 && docker.exe info >/dev/null 2>&1; then
    DOCKER_BIN=docker.exe
    return 0
  fi
  echo "ERRO: Docker inacessível. Abra Docker Desktop (Engine running)."
  return 1
}

docker_compose() {
  resolve_docker_cli || return 1
  "$DOCKER_BIN" compose -f docker-compose.yml "$@"
}

wait_healthy() {
  resolve_docker_cli || return 1
  local c="${1:-mongo-rs-1}" max="${2:-60}" i=0
  while [[ "$i" -lt "$max" ]]; do
    local h
    h="$("$DOCKER_BIN" inspect --format '{{.State.Health.Status}}' "$c" 2>/dev/null || echo "")"
    [[ "$h" == "healthy" ]] && return 0
    sleep 2
    i=$((i + 1))
  done
  return 1
}

require_ubuntu_like() {
  if is_docker_desktop_distro; then
    print_wrong_distro_help
    exit 2
  fi
}

load_env() {
  if [[ -f .env ]]; then
    # shellcheck disable=SC1091
    set -a; . ./.env; set +a
  fi
  PMM_ADMIN_USER="${PMM_ADMIN_USER:-admin}"
  PMM_ADMIN_PASSWORD="${PMM_ADMIN_PASSWORD:-admin}"
}
