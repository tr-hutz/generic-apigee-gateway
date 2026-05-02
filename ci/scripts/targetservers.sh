#!/usr/bin/env bash
set -euo pipefail

ENV_NAME=$1
FILE="ci/config/$ENV_NAME/targetservers.json"

jq -c '.servers[]' "$FILE" | while read -r srv; do
  NAME=$(echo "$srv" | jq -r '.name')
  HOST=$(echo "$srv" | jq -r '.host')
  PORT=$(echo "$srv" | jq -r '.port')

  apigeecli targetservers create -o "$APIGEE_ORG" -e "$ENV_NAME" -n "$NAME" -H "$HOST" -P "$PORT" --token "$APIGEE_TOKEN" || \
  apigeecli targetservers update -o "$APIGEE_ORG" -e "$ENV_NAME" -n "$NAME" -H "$HOST" -P "$PORT" --token "$APIGEE_TOKEN"
done

echo "TargetServers applied for $ENV_NAME"