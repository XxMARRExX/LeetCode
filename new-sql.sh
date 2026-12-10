#!/usr/bin/env bash
# Crea sql/<número>-<slug>/schema.sql desde LeetCode y lo carga en Postgres si está levantado.
# Con -r/--readme guarda también el enunciado en README.md (no se sube a git).
# Uso: ./new-sql.sh [-r] <url-o-slug>
set -euo pipefail

readme=false
input=""
for arg in "$@"; do
  case "$arg" in
    -r|--readme) readme=true ;;
    *) input="$arg" ;;
  esac
done

if [[ -z "$input" ]]; then
  echo "Uso: $0 [-r] <url-o-slug>   (p. ej. https://leetcode.com/problems/find-customer-referee/)" >&2
  exit 1
fi
if $readme && ! command -v pandoc > /dev/null; then
  echo "--readme necesita pandoc (brew install pandoc)." >&2
  exit 1
fi

# Acepta la URL completa o solo el slug
slug=$(sed -E 's#^https?://[^/]+/problems/##; s#/.*$##' <<< "$input")

response=$(curl -sf https://leetcode.com/graphql \
  -H 'Content-Type: application/json' \
  -H 'Referer: https://leetcode.com' \
  -d "{\"query\":\"query q(\$s:String!){question(titleSlug:\$s){questionFrontendId title difficulty content mysqlSchemas}}\",\"variables\":{\"s\":\"$slug\"}}")

id=$(jq -r '.data.question.questionFrontendId // empty' <<< "$response")
if [[ -z "$id" ]]; then
  echo "No se encontró el ejercicio '$slug' en LeetCode." >&2
  exit 1
fi
if [[ $(jq '.data.question.mysqlSchemas | length' <<< "$response") -eq 0 ]]; then
  echo "El ejercicio '$slug' no tiene schema SQL (¿no es de base de datos?)." >&2
  exit 1
fi

dir="$(dirname "$0")/sql/$(printf '%04d' "$id")-$slug"
if [[ -e "$dir" ]]; then
  echo "Ya existe $dir; no se toca." >&2
  exit 1
fi

mkdir -p "$dir"
jq -r '.data.question.mysqlSchemas[] + ";"' <<< "$response" > "$dir/schema.sql"
echo "Creado $dir/schema.sql"

if $readme; then
  {
    jq -r '.data.question | "# \(.questionFrontendId). \(.title)\n\n\(.difficulty) · https://leetcode.com/problems/'"$slug"'/\n"' <<< "$response"
    jq -r '.data.question.content' <<< "$response" | pandoc -f html -t gfm --wrap=none
  } > "$dir/README.md"
  echo "Creado $dir/README.md"
fi

if docker ps --format '{{.Names}}' 2>/dev/null | grep -qx leetcode-postgres; then
  docker exec -i leetcode-postgres psql -q -U leetcode -d leetcode -v ON_ERROR_STOP=1 < "$dir/schema.sql"
  echo "Schema cargado en Postgres."
else
  echo "Postgres no está levantado; carga el schema luego (docker compose up -d)."
fi
