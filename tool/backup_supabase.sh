#!/usr/bin/env bash
# Backup portável do Venstoque (Postgres puro): roles, schema e dados
# (public e app_private; auth em arquivo separado), com SHA256SUMS.
#
# Uso: tool/backup_supabase.sh <arquivo-env-com-SUPABASE_DB_URL> <diretório-destino>
#
# ATENÇÃO: confirme as flags abaixo com `supabase db dump --help` antes do
# primeiro uso (elas seguem a interface documentada do CLI):
#   --db-url, -f, --role-only, --data-only, --use-copy, --schema
#
# O arquivo env deve conter SUPABASE_DB_URL (string de conexão Postgres),
# distinta de SUPABASE_URL do app. A URL nunca é exibida. Não use `set -x`.
set -euo pipefail
umask 077

uso() {
  echo "Uso: $0 <arquivo-env-com-SUPABASE_DB_URL> <diretório-destino>" >&2
  exit 2
}

[ "$#" -eq 2 ] || uso
env_file=$1
destino=$2

[ -f "$env_file" ] || { echo "Arquivo env não encontrado." >&2; exit 2; }

repo=$(git rev-parse --show-toplevel 2>/dev/null) || {
  echo "Execute dentro do repositório Venstoque." >&2
  exit 2
}
repo=$(realpath -m "$repo")
destino=$(realpath -m "$destino")
case "$destino/" in
  "$repo"/*)
    echo "Destino dentro do repositório é proibido: o backup contém dados sensíveis." >&2
    exit 2
    ;;
esac

# Lê SUPABASE_DB_URL sem executar o arquivo e sem exibir o valor.
db_url=$(grep -E '^[[:space:]]*(export[[:space:]]+)?SUPABASE_DB_URL=' "$env_file" | tail -n 1 \
  | sed -E 's/^[[:space:]]*(export[[:space:]]+)?SUPABASE_DB_URL=//' || true)
db_url=${db_url%$'\r'}
case "$db_url" in
  \"*\") db_url=${db_url#\"}; db_url=${db_url%\"} ;;
  \'*\') db_url=${db_url#\'}; db_url=${db_url%\'} ;;
esac
if [ -z "$db_url" ]; then
  echo "SUPABASE_DB_URL ausente ou vazia no arquivo env." >&2
  exit 2
fi

command -v supabase >/dev/null 2>&1 || {
  echo "Supabase CLI não encontrado no PATH. Instale-o antes de executar o backup." >&2
  exit 2
}

pasta="$destino/$(date +%Y-%m-%d_%H%M%S)"
mkdir -p "$pasta"

echo "Gerando roles.sql..."
supabase db dump --db-url "$db_url" -f "$pasta/roles.sql" --role-only
echo "Gerando schema.sql..."
supabase db dump --db-url "$db_url" -f "$pasta/schema.sql" --schema public,app_private
echo "Gerando data.sql..."
supabase db dump --db-url "$db_url" -f "$pasta/data.sql" --data-only --use-copy \
  --schema public,app_private
echo "Gerando auth_data.sql (sensível: auth.users com hashes bcrypt)..."
supabase db dump --db-url "$db_url" -f "$pasta/auth_data.sql" --data-only --use-copy \
  --schema auth

(cd "$pasta" && sha256sum roles.sql schema.sql data.sql auth_data.sql > SHA256SUMS)
echo "Backup concluído em: $pasta"
echo "Verifique com: (cd \"$pasta\" && sha256sum -c SHA256SUMS)"
