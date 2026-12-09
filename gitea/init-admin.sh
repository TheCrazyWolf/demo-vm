#!/bin/sh
set -u

: "${GITEA_ADMIN_USERNAME:?Переменная GITEA_ADMIN_USERNAME не задана}"
: "${GITEA_ADMIN_PASSWORD:?Переменная GITEA_ADMIN_PASSWORD не задана}"
: "${GITEA_ADMIN_EMAIL:?Переменная GITEA_ADMIN_EMAIL не задана}"

CONFIG=/data/gitea/conf/app.ini

echo "Waiting for the Gitea database and schema..."

while true; do
  if su-exec git gitea --config "$CONFIG" admin user change-password \
      --username "$GITEA_ADMIN_USERNAME" \
      --password "$GITEA_ADMIN_PASSWORD" \
      --must-change-password=false >/dev/null 2>&1; then
    echo "Gitea admin password updated for $GITEA_ADMIN_USERNAME."
    exit 0
  fi

  if su-exec git gitea --config "$CONFIG" admin user create \
      --username "$GITEA_ADMIN_USERNAME" \
      --password "$GITEA_ADMIN_PASSWORD" \
      --email "$GITEA_ADMIN_EMAIL" \
      --admin \
      --must-change-password=false; then
    echo "Gitea admin created: $GITEA_ADMIN_USERNAME."
    exit 0
  fi

  echo "Gitea is not ready yet; retrying in 5 seconds."
  sleep 5
done
