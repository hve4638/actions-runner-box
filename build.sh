#!/usr/bin/env bash
# 베이스 + 사용처 이미지 빌드. 기동은 별도로: docker compose up -d
set -euo pipefail
cd "$(dirname "$0")"
docker build -t arb-base:local base/
docker compose build
