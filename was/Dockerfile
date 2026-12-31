FROM python:3.13-slim

ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1

WORKDIR /app

# 1. 패키지: requirements.txt 가 바뀔 때만 다시 설치한다
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

# 2. 소스: 자주 바뀌므로 마지막에 둔다 (제외할 파일은 .dockerignore)
COPY . .

# 3. 기본값: DB 접속 정보 같은 나머지 값은 실행할 때 환경 변수로 넣는다
ENV WAS_HOST=0.0.0.0 \
    WAS_PORT=8000
EXPOSE 8000

# 쿠버네티스 runAsNonRoot 는 숫자 UID 여야 확인할 수 있다
USER 10001

CMD ["python", "start.py"]
