#!/usr/bin/env bash
# Downloads the published list $1 (os.json or apps.json) to $2 and checks its signature.
# Exits 3 when nothing is published yet, which only counts while LIVE is "false".
set -euo pipefail
url=https://catalog.nebla.dev/v1/$1

get() { curl -sSL --proto '=https' --max-time 30 --retry 3 -o "$2" -w '%{http_code}' "$1" || true; }

code=$(get "$url" "$2")
if [ "$code" != 200 ]; then
  rm -f "$2"
  # 404 is an empty site, 000 is a domain that doesn't exist yet.
  if [ "${LIVE:-}" = false ] && { [ "$code" = 404 ] || [ "$code" = 000 ]; }; then
    echo "No $1 is published yet, so there is nothing to compare with."
    exit 3
  fi
  echo "Could not download the published $1 (status $code)." >&2
  exit 1
fi

code=$(get "$url.sig" "$2.sig")
if [ "$code" != 200 ]; then
  echo "Could not download the signature of the published $1 (status $code)." >&2
  exit 1
fi
for key in active.pub spare.pub; do
  if nebla-oscatalog verify -key "$(cat "$key")" "$2" "$2.sig" 2>/dev/null; then exit 0; fi
done
echo "The published $1 has a bad signature." >&2
exit 1
