#!/bin/bash
# Startskript der Cloudron-App "PB Translation Hub".
set -eu

DATA=/app/data
mkdir -p "$DATA/hub-data" "$DATA/uploads"

# Geheimnisse einmal erzeugen und behalten (Teil des Cloudron-Backups).
if [[ ! -f "$DATA/secrets.env" ]]; then
  echo "==> Erzeuge Geheimnisse"
  umask 077
  {
    echo "JWT_SECRET=$(openssl rand -hex 32)"
    echo "ENCRYPTION_KEY=$(openssl rand -hex 32)"
  } > "$DATA/secrets.env"
fi

# Einstellungen des Betreibers; beim ersten Start mit Vorlage anlegen.
[[ -f "$DATA/config.env" ]] || cp /app/pkg/config.env.example "$DATA/config.env"

set -a
# shellcheck disable=SC1091
source "$DATA/secrets.env"
# shellcheck disable=SC1091
source "$DATA/config.env"
set +a

# Cloudron-Addons -> Variablen des Hubs
export DB_HOST="$CLOUDRON_MYSQL_HOST"
export DB_PORT="$CLOUDRON_MYSQL_PORT"
export DB_USER="$CLOUDRON_MYSQL_USERNAME"
export DB_PASSWORD="$CLOUDRON_MYSQL_PASSWORD"
export DB_NAME="$CLOUDRON_MYSQL_DATABASE"
export PORT=9901
export SERVE_CLIENT_DIR=/app/code/web_client/build
export CORS_ALLOWED_ORIGINS="$CLOUDRON_APP_ORIGIN"
export TRUST_PROXY=1
export NODE_ENV=production

chown -R cloudron:cloudron "$DATA"

cd /app/code/server

echo "==> Datenbank-Migrationen"
gosu cloudron:cloudron node scripts/migrate.js

echo "==> Erster Administrator (falls gewünscht)"
gosu cloudron:cloudron node scripts/create-admin.js

echo "==> Starte PB Translation Hub"
exec gosu cloudron:cloudron node index.js
