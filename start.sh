#!/usr/bin/env bash
# Arranca el entorno: OrbStack, el contenedor de Postgres, VS Code en el repo y la app de Claude.
# Uso: ./start.sh
set -euo pipefail
cd "$(dirname "$0")"

orb start
docker compose up -d postgres

echo "Esperando a Postgres..."
until docker exec leetcode-postgres pg_isready -q -U leetcode -d leetcode; do
  sleep 1
done
echo "Postgres listo en localhost:5432."

code .
open -a Claude

open -a Dataflare
