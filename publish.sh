#!/usr/bin/env bash
# Publish one project: commit, create the GitHub repo if missing, push.
# Usage: publish.sh [project-dir]        (default: current directory)
# Env:   DESC="repo description"         (used only when creating the repo)
# Needs a https://user:token@github.com line in ~/.git-credentials.
set -euo pipefail
DIR=$(cd "${1:-.}" && pwd)
NAME=$(basename "$DIR")

CRED=$(grep -m1 'github.com' "$HOME/.git-credentials" 2>/dev/null || true)
REST=${CRED#https://}
USER=${REST%%:*}
TOKEN=${REST#*:}; TOKEN=${TOKEN%%@*}
if [ "$REST" = "$CRED" ] || [ -z "${TOKEN:-}" ] || [ "$TOKEN" = "$REST" ]; then
  echo "publish.sh: no github.com token in ~/.git-credentials" >&2
  exit 1
fi

git -C "$DIR" rev-parse --git-dir >/dev/null 2>&1 || git -C "$DIR" init -q -b main
git -C "$DIR" add -A
if ! git -C "$DIR" diff --cached --quiet; then
  printf 'Commit message: ' >&2
  read -r MSG || MSG=""
  git -C "$DIR" commit -q -m "${MSG:-update}"
fi

if ! git -C "$DIR" config remote.origin.url >/dev/null 2>&1; then
  if ! curl -sf -o /dev/null -H "Authorization: token $TOKEN" "https://api.github.com/repos/$USER/$NAME"; then
    D=${DESC:+,\"description\":\"$DESC\"}
    curl -sf -o /dev/null -H "Authorization: token $TOKEN" -d "{\"name\":\"$NAME\",\"private\":false$D}" \
      https://api.github.com/user/repos || { echo "publish.sh: repo create failed" >&2; exit 1; }
    echo "created https://github.com/$USER/$NAME" >&2
  fi
  git -C "$DIR" remote add origin "https://github.com/$USER/$NAME.git"
fi
git -C "$DIR" push -u origin HEAD
git -C "$DIR" remote get-url origin
