#!/usr/bin/env bash
set -euo pipefail

API_NAME=${API_NAME:-sugarcrm-gateway}
ENV_NAME=$1
REVISION=${2:-}

# Import (returns new revision)
IMPORT_JSON=$(apigeecli apis import -n "$API_NAME" -f sugarcrm-gateway.zip -o "$APIGEE_ORG" --token "$APIGEE_TOKEN")
NEW_REV=$(echo "$IMPORT_JSON" | jq -r '.revision')

REV=${REVISION:-$NEW_REV}

# Deploy
apigeecli apis deploy -n "$API_NAME" -e "$ENV_NAME" -o "$APIGEE_ORG" -r "$REV" --ovr --wait --token "$APIGEE_TOKEN"

echo "Deployed $API_NAME rev $REV to $ENV_NAME"