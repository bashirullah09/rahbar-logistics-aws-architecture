#!/usr/bin/env bash
set -euo pipefail

ACCOUNT_ID="$(aws sts get-caller-identity --query Account --output text)"
GUARDRAIL_NAME="bootcamp-n6-prevent-public-exposure"
POL_ARN="arn:aws:iam::${ACCOUNT_ID}:policy/${GUARDRAIL_NAME}"
TEST_USER="n6-guardrail-test"

aws iam detach-user-policy --user-name "$TEST_USER" --policy-arn "$POL_ARN" 2>/dev/null || true
aws iam delete-user --user-name "$TEST_USER" 2>/dev/null || true
aws iam delete-policy --policy-arn "$POL_ARN" 2>/dev/null || true

echo "TEARDOWN TASK N6 COMPLETE (S3 ACCOUNT BPA REMAINS ENABLED)"
