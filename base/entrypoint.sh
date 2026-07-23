#!/usr/bin/env bash
# 컨테이너 시작: 러너 등록 후 supervisord (PID 1)
set -euo pipefail

RUNNER_DIR="/opt/actions-runner"

log() { echo -e "\n\033[1;36m[entrypoint $(date +%H:%M:%S)]\033[0m $*"; }

# GitHub Actions 러너 등록 (토큰이 있고 아직 미등록일 때 1회)
# 등록 상태(.runner/.credentials)는 러너 볼륨에 영속 → 재생성해도 재등록 불필요.
# GitHub 쪽에서 러너를 삭제한 경우엔 .runner 가 남아 등록이 계속 스킵됨
#   → runner 볼륨을 지우고 재기동해야 재등록된다.
# 등록 실패 시에도 컨테이너 유지 (서비스는 유지)
if [ -n "${RUNNER_TOKEN:-}" ] && [ ! -f "$RUNNER_DIR/.runner" ]; then
    if [ -z "${RUNNER_URL:-}" ]; then
        log "\033[1;33mRUNNER_URL is required when RUNNER_TOKEN is set — skipping registration\033[0m"
    else
        log "registering GitHub Actions runner: $RUNNER_URL"
        # 일시적 오류로 유효한 토큰(1시간 만료)을 버리지 않게 재시도
        for attempt in 1 2 3; do
            if (cd "$RUNNER_DIR" && RUNNER_ALLOW_RUNASROOT=1 ./config.sh \
                    --url "$RUNNER_URL" \
                    --token "$RUNNER_TOKEN" \
                    --name "${RUNNER_NAME:-$(hostname)}" \
                    --labels "${RUNNER_LABELS:-self-hosted}" \
                    --unattended --replace); then
                break
            elif [ "$attempt" -lt 3 ]; then
                log "\033[1;33mregistration failed (attempt $attempt/3), retrying in 10s\033[0m"
                sleep 10
            else
                log "\033[1;33mregistration failed. reissue RUNNER_TOKEN (expires after 1h) and restart\033[0m"
            fi
        done
    fi
fi

log "starting supervisord"
exec supervisord -c /etc/supervisor/supervisord.conf
