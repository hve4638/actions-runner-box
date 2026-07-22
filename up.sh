#!/usr/bin/env bash
# 베이스 빌드 → 컨테이너 기동. 베이스는 캐시돼서 2회차부터 수 초.
set -euo pipefail
cd "$(dirname "$0")"
docker build -f Dockerfile.base -t svc-base:local .
docker compose up -d --build
