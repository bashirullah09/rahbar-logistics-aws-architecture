#!/usr/bin/env bash
set -euo pipefail

CONTRACTOR_USER="${1:-contractor-i6}"
aws iam delete-user --user-name "$CONTRACTOR_USER" 2>/dev/null || true
echo "TEARDOWN TASK I7 COMPLETE"
