#!/usr/bin/env bash

set -euo pipefail
shopt -s inherit_errexit

SCRIPT_DIR="$(cd -P -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
cd "${SCRIPT_DIR}"

docker buildx build \
    -f ./Dockerfile \
    -t 'kikikanri/wordpress:6.9-php8.5-fpm-alpine' \
    --load \
    --no-cache \
    --platform linux/amd64 \
    --pull \
    .
