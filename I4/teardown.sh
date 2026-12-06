#!/usr/bin/env bash
set -euo pipefail

ROLE_NAME="bootcamp-i4-monitoring-vendor-role"
aws iam delete-role-policy --role-name "$ROLE_NAME" --policy-name "bootcamp-i4-monitoring-read" 2>/dev/null || true
aws iam delete-role --role-name "$ROLE_NAME" 2>/dev/null || true
echo "TEARDOWN TASK I4 COMPLETE"
