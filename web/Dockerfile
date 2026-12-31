FROM python:3.13-slim

ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1

WORKDIR /app

# 1. 소스: 표준 라이브러리만 써서 설치할 패키지가 없다 (제외할 파일은 .dockerignore)
#    패키지가 생기면 이 줄 위에 requirements.txt 복사 · 설치를 추가한다
COPY . .

# 2. 기본값: WAS_URL 같은 나머지 값은 실행할 때 환경 변수로 넣는다
ENV WEB_HOST=0.0.0.0 \
    WEB_PORT=8080
EXPOSE 8080

# 쿠버네티스 runAsNonRoot 는 숫자 UID 여야 확인할 수 있다
USER 10001

# server.py 는 SIGTERM 을 처리하지 않아서, 바로 종료되도록 SIGINT 를 보낸다
STOPSIGNAL SIGINT

CMD ["python", "server.py"]
