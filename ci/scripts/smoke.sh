#!/usr/bin/env bash
set -euo pipefail

BASE_URL=$1
API_KEY=$2

code=$(curl -s -o /dev/null -w "%{http_code}" \
  -H "x-api-key: $API_KEY" \
  "$BASE_URL/sugar/customers")

if [ "$code" -ge 200 ] && [ "$code" -lt 500 ]; then
  echo "Smoke OK ($code)"
else
  echo "Smoke FAILED ($code)"
  exit 1
fi