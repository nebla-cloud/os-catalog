#!/usr/bin/env bash
# Packs apps/ into build/apps.json, then validates both lists and compares them with the published ones.
set -euo pipefail
mkdir -p build
for script in apps/*.sh; do bash -n "$script"; done
nebla-oscatalog pack apps build/apps.json

compare() {
  local status=0
  LIVE=$3 ./live.sh "$1" "build/live-$1" || status=$?
  case $status in
    0) nebla-oscatalog validate -against "build/live-$1" "$2" ;;
    3) nebla-oscatalog validate "$2" ;;
    *) exit "$status" ;;
  esac
}
compare os.json os.json "${CATALOG_LIVE:-}"
compare apps.json build/apps.json "${APPS_LIVE:-}"
