#!/usr/bin/env bash
set - euo pipefail

ZIP_NAME = "sugarcrm-gateway.zip"
rm - f "$ZIP_NAME"
zip - r "$ZIP_NAME" apiproxy > /dev/null
echo "Bundle created: $ZIP_NAME"