#!/usr/bin/env bash
# Waits up to 10 minutes until catalog.nebla.dev serves exactly the files in $1.
set -euo pipefail
url=https://catalog.nebla.dev/v1
while [ $SECONDS -lt 600 ]; do
  ok=true
  for f in {os,apps}.json{,.sig}; do
    curl -fsS --proto '=https' --max-time 10 "$url/$f" 2>/dev/null | cmp -s - "$1/v1/$f" || ok=false
  done
  if $ok; then echo "The new lists are online."; exit 0; fi
  sleep 10
done
echo "$url still doesn't serve the lists that were just signed. Check the os-catalog app in Coolify." >&2
exit 1
