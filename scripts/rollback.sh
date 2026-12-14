#!/usr/bin/env bash

set -euo pipefail

NAMESPACE="${K8S_NAMESPACE:-starttech}"
DEPLOYMENT="${K8S_DEPLOYMENT:-backend-api}"

echo "Rolling back deployment ${DEPLOYMENT} in namespace ${NAMESPACE}..."

kubectl rollout undo "deployment/${DEPLOYMENT}" \
  --namespace "$NAMESPACE"

echo "Waiting for rollback to complete..."

kubectl rollout status "deployment/${DEPLOYMENT}" \
  --namespace "$NAMESPACE" \
  --timeout=180s

echo "Rollback completed successfully."
