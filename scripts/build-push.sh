#!/usr/bin/env bash
# Usage: DOCKERHUB_USER=you ./scripts/build-push.sh [--push]
set -euo pipefail
: "${DOCKERHUB_USER:?set DOCKERHUB_USER}"
cd "$(dirname "$0")/.."
for pair in user-service:backend/user-service product-service:backend/product-service \
            cart-service:backend/cart-service order-service:backend/order-service \
            frontend:frontend; do
  n=${pair%%:*}; dir=${pair#*:}
  docker build --platform linux/amd64 -t "$DOCKERHUB_USER/ecommerce-$n:latest" "$dir"
  if [ "${1:-}" = "--push" ]; then docker push "$DOCKERHUB_USER/ecommerce-$n:latest"; fi
done
