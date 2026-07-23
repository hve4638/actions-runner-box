# ──────────────────────────────────────────────────────────────
# arb-base — 범용 서비스 호스트 베이스 이미지 (템플릿 층)
#  - supervisord(PID 1) + GitHub Actions 러너 + svc 배포 CLI
#  - 서비스 런타임은 여기에 넣지 않는다 → 사용처 Dockerfile 에서 추가
#
# 빌드(템플릿 갱신 시에만):
#   docker build -t arb-base:local base/
# ──────────────────────────────────────────────────────────────
FROM debian:bookworm-slim

# 러너 버전은 빌드 인자로 교체 가능(해시도 같이 교체 — 릴리스 노트의 SHA-256 Checksums 참고).
# 러너는 등록 후 자가 업데이트함 — 체크섬은 최초 부트스트랩만 검증.
ARG RUNNER_VERSION=2.321.0
ARG RUNNER_SHA256=ba46ba7ce3a4d7236b16fbe44419fb453bc08f866b24f04d549ec89f1722a29e

# supervisor(프로세스 관리) + git/rsync/curl(러너·배포 도구)
RUN apt-get update && apt-get install -y --no-install-recommends \
      supervisor git rsync curl ca-certificates \
 && rm -rf /var/lib/apt/lists/*

# GitHub Actions 러너 바이너리 (등록은 런타임에 entrypoint 가 수행)
RUN mkdir -p /opt/actions-runner \
 && curl -fsSLo /tmp/runner.tgz "https://github.com/actions/runner/releases/download/v${RUNNER_VERSION}/actions-runner-linux-x64-${RUNNER_VERSION}.tar.gz" \
 && echo "${RUNNER_SHA256}  /tmp/runner.tgz" | sha256sum -c - \
 && tar -xzf /tmp/runner.tgz -C /opt/actions-runner \
 && rm /tmp/runner.tgz \
 && /opt/actions-runner/bin/installdependencies.sh \
 && rm -rf /var/lib/apt/lists/*

# 템플릿 구성: supervisord 설정 + 배포 CLI + entrypoint
COPY supervisord.conf /etc/supervisor/supervisord.conf
COPY svc /usr/local/bin/svc
COPY entrypoint.sh /usr/local/bin/entrypoint.sh
RUN chmod +x /usr/local/bin/svc /usr/local/bin/entrypoint.sh \
 && mkdir -p /srv /etc/supervisor/conf.d

ENTRYPOINT ["/usr/local/bin/entrypoint.sh"]
