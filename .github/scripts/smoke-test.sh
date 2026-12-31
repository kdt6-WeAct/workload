#!/usr/bin/env bash
#================================================
# .github/scripts/smoke-test.sh
# 이미지를 켜서 응답하는지 확인한다 (쿠버네티스 준비 확인과 같은 경로)
#   사용: bash .github/scripts/smoke-test.sh <web|was> <이미지>
#   was 의 /health 는 DB 를 보지 않으므로 DB 없이 검사할 수 있다
#================================================
set -euo pipefail

app="$1"
image="$2"

case "$app" in
  web) port=8080 path=/ ;;
  was) port=8000 path=/health ;;
  *) echo "모르는 앱: $app"; exit 1 ;;
esac

# 쿠버네티스 securityContext 와 같은 조건으로 켠다
id=$(docker run -d --cap-drop ALL --security-opt no-new-privileges -p "127.0.0.1::$port" "$image")
trap 'docker rm -f "$id" > /dev/null' EXIT
addr=$(docker port "$id" "$port/tcp" 2> /dev/null | head -n 1 || true) # 바로 죽으면 비어 있다

for _ in $(seq 1 20); do
  [[ "$(docker inspect -f '{{.State.Running}}' "$id")" == true ]] || break
  if curl -fsS -m 3 -o /dev/null "http://$addr$path" 2> /dev/null; then
    echo "$app 정상 응답: $path"
    exit 0
  fi
  sleep 1
done

echo "::error::$app 이 $path 에 응답하지 않았다"
docker logs "$id"
exit 1
