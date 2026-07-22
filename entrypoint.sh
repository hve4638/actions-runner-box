#!/usr/bin/env bash
# ──────────────────────────────────────────────────────────────
# 컨테이너 시작: 러너 등록(필요 시 1회) → supervisord (PID 1)
# ──────────────────────────────────────────────────────────────
set -euo pipefail

RUNNER_DIR="/opt/actions-runner"

log() { echo -e "\n\033[1;36m[entrypoint $(date +%H:%M:%S)]\033[0m $*"; }

# ── GitHub Actions 러너 등록 (토큰이 있고 아직 미등록일 때 1회) ──
# 등록 상태(.runner/.credentials)는 러너 볼륨에 영속 → 재생성해도 재등록 불필요.
# 등록 실패(만료 토큰 등)해도 컨테이너는 죽이지 않는다 — 서비스는 계속 떠야 함.
if [ -n "${RUNNER_TOKEN:-}" ] && [ ! -f "$RUNNER_DIR/.runner" ]; then
    log "GitHub Actions 러너 등록: ${RUNNER_URL:-<RUNNER_URL 미설정>}"
    if ! (cd "$RUNNER_DIR" && RUNNER_ALLOW_RUNASROOT=1 ./config.sh \
            --url "${RUNNER_URL:?RUNNER_TOKEN 이 있으면 RUNNER_URL 도 필요}" \
            --token "$RUNNER_TOKEN" \
            --name "${RUNNER_NAME:-$(hostname)}" \
            --labels "${RUNNER_LABELS:-self-hosted}" \
            --unattended --replace); then
        log "러너 등록 실패 — 토큰(1시간 만료) 재발급 후 컨테이너 재시작"
    fi
fi

log "supervisord 시작"
exec supervisord -c /etc/supervisor/supervisord.conf
