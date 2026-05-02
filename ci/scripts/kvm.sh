#!/usr/bin/env bash
set -euo pipefail

ENV_NAME=$1
CFG_DIR="ci/config/$ENV_NAME"

# Create/Update KVMs
create_kvm () {
  local NAME=$1
  local ENC=$2

  apigeecli kvms create -o "$APIGEE_ORG" -e "$ENV_NAME" -n "$NAME" ${ENC:+--encrypted} --token "$APIGEE_TOKEN" || true
}

put_entries () {
  local NAME=$1
  local FILE=$2
  jq -r 'to_entries[] | "\(.key)=\(.value)"' "$FILE" | while IFS='=' read -r k v; do
    apigeecli kvms entries create -o "$APIGEE_ORG" -e "$ENV_NAME" -m "$NAME" -k "$k" -v "$v" --token "$APIGEE_TOKEN" || \
    apigeecli kvms entries update -o "$APIGEE_ORG" -e "$ENV_NAME" -m "$NAME" -k "$k" -v "$v" --token "$APIGEE_TOKEN"
  done
}

create_kvm "sugarcrm-secrets" "1"
create_kvm "sugarcrm-config" ""

put_entries "sugarcrm-secrets" "$CFG_DIR/kvm-secrets.json"
put_entries "sugarcrm-config"  "$CFG_DIR/kvm-config.json"

echo "KVMs applied for $ENV_NAME"