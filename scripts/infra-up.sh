#!/usr/bin/env bash
# Start infra without docker compose plugin (plain docker run)
set -euo pipefail
export PATH="/Applications/Docker.app/Contents/Resources/bin:$PATH"

echo "==> Checking Docker daemon..."
if ! docker info >/dev/null 2>&1; then
  echo "Docker daemon is not running. Start Docker Desktop, then re-run."
  exit 1
fi

network=gamelink-net
docker network inspect "$network" >/dev/null 2>&1 || docker network create "$network"

start_if_missing() {
  local name=$1
  shift
  if docker ps -a --format '{{.Names}}' | grep -qx "$name"; then
    docker start "$name" >/dev/null
    echo "Started existing container: $name"
  else
    docker run -d --name "$name" --network "$network" "$@"
    echo "Created container: $name"
  fi
}

start_if_missing gamelink-postgres \
  -e POSTGRES_USER=gamelink \
  -e POSTGRES_PASSWORD=gamelink \
  -e POSTGRES_DB=gamelink \
  -p 5432:5432 \
  postgres:16-alpine

start_if_missing gamelink-redis \
  -p 6379:6379 \
  redis:7-alpine

start_if_missing gamelink-livekit \
  -p 7880:7880 -p 7881:7881 -p 7882:7882/udp \
  -e "LIVEKIT_KEYS=devkey: secret" \
  livekit/livekit-server:latest \
  --dev --bind 0.0.0.0

echo "==> Waiting for Postgres..."
for i in $(seq 1 30); do
  if docker exec gamelink-postgres pg_isready -U gamelink -d gamelink >/dev/null 2>&1; then
    echo "Postgres ready."
    break
  fi
  sleep 1
done

echo "==> Infra up: Postgres :5432, Redis :6379, LiveKit :7880"
