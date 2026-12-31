#!/usr/bin/env bash
#================================================
# .github/scripts/update-tag.sh
# deploy 브랜치의 <앱>.yaml 에 새 태그를 적고 커밋한다 (Argo CD 가 이 파일을 본다)
#   사용: bash .github/scripts/update-tag.sh <태그> <앱>...
#   - 더 새 커밋이 이미 배포됐으면 건너뛴다 (늦게 끝난 옛 빌드가 덮지 않게)
#   - 다른 실행과 겹쳐 push 가 거절되면 최신 상태에서 다시 한다
#================================================
set -euo pipefail

tag="$1"
shift
commit="${tag##*-}"

git config user.name "github-actions[bot]"
git config user.email "41898282+github-actions[bot]@users.noreply.github.com"

dir=$(mktemp -d)
git fetch -q origin deploy
git worktree add -q --detach "$dir" origin/deploy

for _ in 1 2 3 4 5; do
  git fetch -q origin deploy
  git -C "$dir" reset -q --hard origin/deploy

  updated=()
  for app in "$@"; do
    current=$(sed -n 's/^  tag: "\(.*\)"$/\1/p' "$dir/$app.yaml" 2> /dev/null || true)
    if [[ -n "$current" && "$current" != "$tag" ]] && git merge-base --is-ancestor "$commit" "${current##*-}" 2> /dev/null; then
      echo "$app: 더 새 버전이 배포되어 있어 건너뛴다 ($current)"
      continue
    fi
    printf '# GitHub Actions 가 고친다. 롤백할 때만 이전 태그로 되돌린다\nimage:\n  tag: "%s"\n' "$tag" > "$dir/$app.yaml"
    updated+=("$app")
  done

  git -C "$dir" add -A
  if git -C "$dir" diff --cached --quiet; then
    echo "바뀐 태그가 없다"
    exit 0
  fi

  git -C "$dir" commit -q -m "deploy: ${updated[*]} $tag"
  if git -C "$dir" push -q origin HEAD:deploy; then
    echo "배포 태그: ${updated[*]} → $tag"
    exit 0
  fi
  sleep 2
done

echo "::error::deploy 브랜치에 push 하지 못했다"
exit 1
