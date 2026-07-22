# ──────────────────────────────────────────────────────────────
# 사용처 층 — svc-base 위에 서비스 런타임만 얹는다
# (베이스 먼저 빌드: docker build -f Dockerfile.base -t svc-base:local .)
# ──────────────────────────────────────────────────────────────
FROM svc-base:local

# 서비스가 필요로 하는 런타임을 여기에 추가. 예:
# RUN apt-get update && apt-get install -y --no-install-recommends \
#       python3 python3-pip \
#  && rm -rf /var/lib/apt/lists/*
