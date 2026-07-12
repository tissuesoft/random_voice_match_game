#!/usr/bin/env bash
# Local demo: infra + backend
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
export PATH="/Applications/Docker.app/Contents/Resources/bin:$PATH"

bash "$ROOT/scripts/infra-up.sh"

if [[ ! -f "$ROOT/apps/backend/.env" ]]; then
  cp "$ROOT/.env.example" "$ROOT/apps/backend/.env"
fi

cd "$ROOT/apps/backend"
npm install
echo "==> Starting NestJS (Ctrl+C to stop)..."
npm run start:dev
