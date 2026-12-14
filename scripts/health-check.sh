#!/usr/bin/env bash

set -euo pipefail

HEALTH_URL="${HEALTH_URL:?HEALTH_URL is required}"

echo "Checking backend health at ${HEALTH_URL}..."

if curl --fail --silent --show-error "$HEALTH_URL"; then
  echo
  echo "Backend health check passed."
else
  echo
  echo "Backend health check failed."
  exit 1
fi
