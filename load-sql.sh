#!/usr/bin/env bash
# Carga en Postgres el schema.sql de un ejercicio: borra antes sus tablas y traduce los tipos de MySQL.
# Uso: ./load-sql.sh <número-o-slug>   (p. ej. 1280 o students-and-examinations)
set -euo pipefail
cd "$(dirname "$0")"

if [[ $# -ne 1 ]]; then
  echo "Uso: $0 <número-o-slug>" >&2
  exit 1
fi

if [[ "$1" =~ ^[0-9]+$ ]]; then
  pattern="sql/$(printf '%04d' "$((10#$1))")-*"
else
  pattern="sql/*-$1"
fi
dirs=($pattern)
if [[ ${#dirs[@]} -ne 1 || ! -f "${dirs[0]}/schema.sql" ]]; then
  echo "No se encontró un ejercicio con schema.sql para '$1'." >&2
  exit 1
fi
schema="${dirs[0]}/schema.sql"

if ! docker ps --format '{{.Names}}' 2>/dev/null | grep -qx leetcode-postgres; then
  echo "Postgres no está levantado; ejecuta ./start.sh." >&2
  exit 1
fi

{
  # Borra las tablas del ejercicio: otros ejercicios usan los mismos nombres con otras columnas
  perl -ne 'print "DROP TABLE IF EXISTS $2 CASCADE;\n" if /create table (if not exists )?(\w+)/i' "$schema"
  # Tipos de MySQL que Postgres no tiene
  perl -pe 's/\bdatetime\b/timestamp/gi; s/\bfloat\((\d+),\s*(\d+)\)/numeric($1, $2)/gi; s/\benum\([^)]*\)/varchar(255)/gi' "$schema"
} | docker exec -i leetcode-postgres psql -q -U leetcode -d leetcode -v ON_ERROR_STOP=1

echo "Cargado $schema"
