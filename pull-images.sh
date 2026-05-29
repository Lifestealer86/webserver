#!/bin/sh
set -eu

SCRIPT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
cd "$SCRIPT_DIR"

if [ -f .env ]; then
  . ./.env
fi

REGISTRY="${WEBSRV_REGISTRY:-lifestealer86}"
VERSION="${WEBSRV_VERSION:-$(cat VERSION 2>/dev/null || echo 1.0.0)}"
IMAGE_PREFIX="${WEBSRV_IMAGE_PREFIX:-$REGISTRY/websrv}"
IMAGE_PREFIX="${IMAGE_PREFIX%/}"

remote_ref_from_local () {
  ref="$1"
  rest="${ref#websrv/}"
  name="${rest%%:*}"
  tag="${rest##*:}"
  printf '%s-%s:%s' "$IMAGE_PREFIX" "$name" "$tag"
}

echo "[pull-images] registry=$REGISTRY version=$VERSION"
echo "[pull-images] WEBSRV_IMAGE_PREFIX=$IMAGE_PREFIX"

echo "[pull-images] server..."
docker pull "${IMAGE_PREFIX}-server:${VERSION}"

echo "[pull-images] participant images..."
while IFS= read -r line || [ -n "$line" ]; do
  line=$(printf '%s' "$line" | tr -d '\r')
  case "$line" in
    ''|'#'*) continue ;;
  esac
  remote=$(remote_ref_from_local "$line")
  echo "  $remote -> $line"
  docker pull "$remote"
  docker tag "$remote" "$line"
done < images.manifest

echo "[pull-images] done. Запуск: docker-compose up -d"
