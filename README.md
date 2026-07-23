# actions-runner-box

keyword: `docker`, `supervisord`, `github actions`

## Usage

```bash
cp .env.example .env
```

`.env`에 필수 요소 채우기

```bash
./build.sh
docker compose up -d
```

## 서비스 추가

1. 필요한 런타임 의존성을 `Dockerfile`에 추가하고 재빌드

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
- [supervisord configuration](https://supervisord.org/configuration.html#program-x-section-settings) 에 맞게 구성

3. (선택) 노출할 포트를 `docker-compose.yml`의 `ports`에 추가

## GitHub Actions

```yaml
deploy:
  runs-on: self-hosted
  steps:
    - uses: actions/checkout@v4
    - run: svc deploy myapi "${GITHUB_SHA::7}" .
```

`checkout` 후 `svc deploy <service>`로 supervisor에 등록한 서비스 실행