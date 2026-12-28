#!/usr/bin/env bash
# Downloads the published list to $1 and checks its signature.
# Exits 3 when nothing is published yet, which only counts while CATALOG_LIVE is "false".
set -euo pipefail
url=https://catalog.nebla.dev/v1/os.json

get() { curl -sSL --proto '=https' --max-time 30 --retry 3 -o "$2" -w '%{http_code}' "$1" || true; }

code=$(get "$url" "$1")
if [ "$code" != 200 ]; then
  rm -f "$1"
  # 404 is an empty site, 000 is a domain that doesn't exist yet.
  if [ "${CATALOG_LIVE:-}" = false ] && { [ "$code" = 404 ] || [ "$code" = 000 ]; }; then
    echo "Nothing is published yet, so there is nothing to compare with."
    exit 3
  fi
  echo "Could not download the published list (status $code)." >&2
  exit 1
fi

code=$(get "$url.sig" "$1.sig")
if [ "$code" != 200 ]; then
  echo "Could not download the published signature (status $code)." >&2
  exit 1
fi
for key in active.pub spare.pub; do
  if nebla-oscatalog verify -key "$(cat "$key")" "$1" "$1.sig" 2>/dev/null; then exit 0; fi
done
echo "The published list has a bad signature." >&2
exit 1
