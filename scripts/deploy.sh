#!/usr/bin/env bash
# Despliega un tag de la imagen y hace rollback automático si no queda healthy.
set -euo pipefail

DEPLOY_DIR="${DEPLOY_DIR:-/opt/pastillero}"
NEW_TAG="${1:?Uso: deploy.sh <tag>}"

cd "$DEPLOY_DIR"
PREV_TAG="$(cat .current_tag 2>/dev/null || echo latest)"

echo ">> Desplegando $NEW_TAG (anterior: $PREV_TAG)"
export IMAGE_TAG="$NEW_TAG"
docker compose pull
docker compose up -d --remove-orphans

echo ">> Esperando healthcheck..."
for i in $(seq 1 30); do
  STATUS="$(docker inspect -f '{{.State.Health.Status}}' pastillero 2>/dev/null || echo none)"
  echo "   intento $i/30: $STATUS"
  if [ "$STATUS" = "healthy" ]; then
    echo "$NEW_TAG" > .current_tag
    echo ">> OK: $NEW_TAG desplegado"
    exit 0
  fi
  sleep 5
done

echo "!! Falló el healthcheck. Rollback a $PREV_TAG"
export IMAGE_TAG="$PREV_TAG"
docker compose up -d || true
docker compose logs --tail 40 pastillero || true
exit 1
