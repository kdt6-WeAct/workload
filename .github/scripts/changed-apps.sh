#!/usr/bin/env bash
#================================================
# .github/scripts/changed-apps.sh
# 바뀐 앱 목록과 이미지 태그를 출력한다
#   사용: bash .github/scripts/changed-apps.sh <base-sha> <head-sha>
#   출력: apps=["web","was"] / tag=20261230-a1b2c3d (커밋 날짜(한국 시간)-커밋)
#   - .github/ 의 빌드 파일이 바뀌면 두 앱 모두
#================================================
set -euo pipefail

base="$1"
head="$2"

if [[ "$base" =~ ^0*$ ]]; then
  changed=$(git ls-tree -r --name-only "$head")
else
  changed=$(git diff --name-only "$base...$head")
fi

apps=()
for app in web was; do
  if grep -qE "^($app/|\.github/workflows/build\.yml$|\.github/scripts/)" <<< "$changed"; then
    apps+=("$app")
  fi
done

echo "apps=$(jq -cn '$ARGS.positional' --args "${apps[@]}")"
echo "tag=$(TZ=Asia/Seoul git show -s --format=%cd --date=format-local:%Y%m%d "$head")-$(git rev-parse --short=7 "$head")"
