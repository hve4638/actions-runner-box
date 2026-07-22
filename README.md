# svc-host

supervisord와 GitHub Actions self-hosted 러너를 갖춘 범용 서비스 호스트 템플릿.
CI가 `svc` CLI로 서비스를 특정 버전으로 배포/재시작한다.

## 구성

```
Dockerfile.base    템플릿 층. supervisor + 러너 + svc CLI. 템플릿 갱신 시에만 재빌드
Dockerfile         사용처 층. FROM svc-base:local 에 서비스 런타임만 추가
bin/svc            배포 CLI
entrypoint.sh      러너 자동 등록 후 supervisord 실행
supervisord.conf   러너 + services/ 드롭인 include
services/          서비스별 supervisor conf (<이름>.conf)
srv/               서비스별 releases/<버전>/ + current 심링크 (svc가 관리, git 미추적)
```

## 시작

```bash
cp .env.example .env    # RUNNER_URL/TOKEN 채우기. 러너 안 쓰면 비워둔다
docker build -f Dockerfile.base -t svc-base:local .
docker compose up -d --build
```

러너 토큰은 repo Settings → Actions → Runners에서 발급한다(1시간 만료).
최초 기동 때 entrypoint가 자동 등록하고, 등록 상태는 named volume에 남아 컨테이너를 재생성해도 유지된다.
러너 버전을 올릴 때는 `Dockerfile.base`의 `RUNNER_VERSION`과 `RUNNER_SHA256`(릴리스 노트의 SHA-256 Checksums)을 같이 교체한다.

### 러너 여러 대 (환경별 라우팅)

컨테이너(환경)마다 `.env`의 `RUNNER_NAME`(repo 내 유일)과 `RUNNER_LABELS`를 다르게 주고,
워크플로 잡에서 `runs-on: [self-hosted, <라벨>]`로 대상 러너를 고른다.

```
운영:  RUNNER_NAME=svc-prod  RUNNER_LABELS=prod     → runs-on: [self-hosted, prod]
개발:  RUNNER_NAME=svc-dev   RUNNER_LABELS=staging  → runs-on: [self-hosted, staging]
```

라벨은 등록 시점에 기록되므로 나중에 바꾸려면 재등록(또는 GitHub UI에서 수정)이 필요하다.

## 서비스 추가

1. 런타임이 필요하면 `Dockerfile`에 추가하고 재빌드

```dockerfile
RUN apt-get update && apt-get install -y --no-install-recommends python3 python3-pip \
 && rm -rf /var/lib/apt/lists/*
```

2. `services/<이름>.conf` 작성

```ini
[program:myapi]
command=python3 -m uvicorn app.main:app --host 0.0.0.0 --port 8000
directory=/srv/myapi/current
autorestart=true
stdout_logfile=/dev/fd/1
stdout_logfile_maxbytes=0
redirect_stderr=true
```

3. 노출할 포트를 `docker-compose.yml`의 `ports`에 추가
4. 배포: `svc deploy myapi v1 <소스경로>`

## svc CLI

컨테이너 안(SSH, CI 잡 공통)에서 사용한다.

```bash
svc deploy <서비스> <버전> <소스경로>   # 릴리스 배치 + current 전환 + 재시작
svc use    <서비스> <버전>              # 기존 릴리스로 전환 + 재시작 (롤백)
svc ls     <서비스>                     # 릴리스 목록 (* = 현재)
svc status                              # 전체 프로세스 상태
```

버전은 릴리스 폴더 이름일 뿐이다. CI에서는 커밋 해시를 쓰면 된다.
서비스명과 버전은 영숫자로 시작하는 영숫자/`._-` 문자열만 허용된다(경로 조작 방지 — 슬래시 든 브랜치명은 버전으로 못 쓴다).
오래된 릴리스는 자동으로 지워지지 않으므로 `srv/<서비스>/releases/`에서 수동 정리한다.

## CI 배포 잡 예시

```yaml
deploy:
  runs-on: self-hosted
  steps:
    - uses: actions/checkout@v4
    - run: svc deploy myapi "${GITHUB_SHA::7}" .
```

## 보안

이 repo에 워크플로를 실행할 수 있는 사람은 컨테이너 root와 같다.
private repo와 신뢰된 협업자를 전제하고, fork PR의 워크플로 자동 실행은 승인 필수로 둔다.
