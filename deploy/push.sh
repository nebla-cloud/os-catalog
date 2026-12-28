#!/usr/bin/env bash
# Puts the signed list in $1 and the server's files on the `published` branch, checked out in $2.
set -euo pipefail
deploy=$(cd "$(dirname "$0")" && pwd)
mkdir -p "$2/v1"
cp "$1/v1/os.json" "$1/v1/os.json.sig" "$2/v1/"
cp "$deploy/Dockerfile" "$deploy/nginx.conf" "$2/"
cd "$2"
git add -A
if git diff --cached --quiet; then
  echo "This list is already on the branch."
  exit 0
fi
git -c user.name="github-actions[bot]" -c user.email="41898282+github-actions[bot]@users.noreply.github.com" \
  commit -qm "Publish list $(jq .serial v1/os.json)"
git push origin HEAD:published
