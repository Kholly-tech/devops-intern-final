#!/usr/bin/env bash
set -euo pipefail

URL="${1:-http://localhost:8080}"

echo "Checking application health: ${URL}"

if ! HTTP_STATUS=$(curl --silent --show-error \
    --output /dev/null \
    --write-out '%{http_code}' \
    "$URL"); then
    echo "ERROR: Unable to reach ${URL}" >&2
    exit 1
fi

if [[ "$HTTP_STATUS" == "200" ]]; then
    echo "SUCCESS: Application is healthy (HTTP ${HTTP_STATUS})"
    exit 0
fi

echo "ERROR: Application returned HTTP ${HTTP_STATUS}; expected 200" >&2
exit 1
