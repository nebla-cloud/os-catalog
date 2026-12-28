#!/usr/bin/env bash
# Validates os.json and compares it with the published list.
set -euo pipefail
status=0
./live.sh live.json || status=$?
case $status in
  0) nebla-oscatalog validate -against live.json os.json ;;
  3) nebla-oscatalog validate os.json ;;
  *) exit "$status" ;;
esac
