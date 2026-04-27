#!/usr/bin/env bash
set -euo pipefail

log() {
  printf '[bootstrap-check] %s\n' "$1"
}

assert_command() {
  local command_name="$1"

  if ! command -v "$command_name" >/dev/null 2>&1; then
    log "Missing required command: ${command_name}"
    exit 1
  fi
}

assert_command docker

log "Docker version: $(docker --version)"
log "Docker Compose version: $(docker compose version)"

if [[ ! -f /var/lib/bootstrap-complete ]]; then
  log "Bootstrap marker /var/lib/bootstrap-complete not found"
  exit 1
fi

if ! id -nG | tr ' ' '\n' | grep -Fxq docker; then
  log "Current user is not in the docker group; log out and back in, or use sudo for now"
fi

log "Running containers:"
docker ps --format 'table {{.Names}}\t{{.Status}}\t{{.Ports}}'
